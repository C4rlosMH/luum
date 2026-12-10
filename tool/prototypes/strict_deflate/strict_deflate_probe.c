/* Prototype only. Not linked to Lúum. Reads raw DEFLATE from a file. */
#include <errno.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <zlib.h>

#define INPUT_MAX (256UL * 1024 * 1024)
#define OUTPUT_MAX (64UL * 1024 * 1024)

static int number(const char *s, unsigned long max, unsigned long *value) {
    char *end;
    if (!s || *s < '0' || *s > '9') return 0;
    errno = 0;
    *value = strtoul(s, &end, 10);
    return !errno && *end == '\0' && *value <= max;
}

int main(int argc, char **argv) {
    unsigned long compressed, expected, expected_crc;
    if (argc != 5 || !number(argv[2], INPUT_MAX, &compressed) ||
        !number(argv[3], OUTPUT_MAX, &expected) ||
        !number(argv[4], 0xffffffffUL, &expected_crc) || !compressed || !expected) {
        fputs("usage: probe raw-file compressed-bytes output-bytes crc32-decimal\n", stderr);
        return 2;
    }
    FILE *file = fopen(argv[1], "rb");
    if (!file) return 2;
    z_stream stream = {0};
    if (inflateInit2(&stream, -MAX_WBITS) != Z_OK) {
        fclose(file);
        return 2;
    }
    unsigned char input[4096], output[8192];
    unsigned long remaining = compressed;
    unsigned long produced = 0;
    uLong crc = crc32(0L, Z_NULL, 0);
    const char *reason = "no-final-block";
    int result = 1;
    for (;;) {
        if (!stream.avail_in && remaining) {
            size_t count = remaining < sizeof input ? (size_t)remaining : sizeof input;
            if (fread(input, 1, count, file) != count) {
                reason = "short-input";
                if (ferror(file)) result = 2;
                break;
            }
            remaining -= (unsigned long)count;
            stream.next_in = input;
            stream.avail_in = (uInt)count;
        }
        /* At most one byte past declared output can be materialized. */
        unsigned long budget = expected - produced + 1;
        uInt capacity = budget < sizeof output ? (uInt)budget : (uInt)sizeof output;
        stream.next_out = output;
        stream.avail_out = capacity;
        uInt before = stream.avail_in;
        int status = inflate(&stream, Z_NO_FLUSH);
        uInt count = capacity - stream.avail_out;
        if (count > expected - produced) { reason = "output-limit"; break; }
        produced += count;
        crc = crc32(crc, output, count);
        if (status == Z_STREAM_END) {
            if (remaining || stream.avail_in || stream.total_in != compressed) {
                reason = "trailing-input";
            } else if (produced != expected) {
                reason = "output-length";
            } else if (crc != expected_crc) {
                reason = "crc-mismatch";
            } else if (fgetc(file) != EOF) {
                reason = "trailing-file";
            } else if (ferror(file)) {
                reason = "input-error";
                result = 2;
            } else {
                reason = "accepted";
                result = 0;
            }
            break;
        }
        if (status != Z_OK && status != Z_BUF_ERROR) {
            reason = "invalid-deflate";
            if (status == Z_MEM_ERROR || status == Z_STREAM_ERROR) result = 2;
            break;
        }
        if (before == stream.avail_in && count == 0) {
            /* No progress: only retry if another input chunk is available. */
            if (!stream.avail_in && remaining) continue;
            reason = "no-final-block";
            break;
        }
    }
    unsigned long consumed = stream.total_in;
    inflateEnd(&stream);
    fclose(file);
    printf("%s consumed=%lu output=%lu zlib=%s\n", reason, consumed, produced, zlibVersion());
    return result;
}
