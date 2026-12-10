#include "strict_deflate.h"
#include <stdlib.h>
#include <stddef.h>
#include <zlib.h>

struct luum_deflate {
    z_stream stream;
    uint32_t input_expected, output_expected, input_total, output_total;
    int terminal;
};
static voidpf allocate(voidpf opaque, uInt items, uInt size) {
    (void)opaque;
    if (size != 0 && (size_t)items > SIZE_MAX / (size_t)size) return Z_NULL;
    return calloc((size_t)items, (size_t)size);
}
static void release(voidpf opaque, voidpf pointer) {
    (void)opaque;
    free(pointer);
}
uint32_t luum_deflate_abi(void) { return 1; }
const char *luum_deflate_version(void) { return zlibVersion(); }
luum_deflate *luum_deflate_create(uint32_t input_bytes, uint32_t output_bytes) {
    if (!input_bytes || input_bytes > 268435456u || output_bytes > 67108864u) return NULL;
    luum_deflate *ctx = calloc(1, sizeof(*ctx));
    if (!ctx) return NULL;
    ctx->stream.zalloc = allocate;
    ctx->stream.zfree = release;
    if (inflateInit2(&ctx->stream, -15) != Z_OK) { free(ctx); return NULL; }
    ctx->input_expected = input_bytes;
    ctx->output_expected = output_bytes;
    return ctx;
}
static int32_t fail(luum_deflate *ctx, int32_t status) {
    if (ctx) ctx->terminal = 1;
    return status;
}
int32_t luum_deflate_step(luum_deflate *ctx, const uint8_t *input,
    uint32_t input_len, uint8_t *output, uint32_t output_cap,
    uint32_t *consumed, uint32_t *produced) {
    if (consumed) *consumed = 0;
    if (produced) *produced = 0;
    if (!ctx) return LUUM_ARGUMENT;
    if (ctx->terminal) return LUUM_STATE;
    if (!consumed || !produced || consumed == produced ||
        (!input && input_len) || !output || input_len > 4096u ||
        !output_cap || output_cap > 8192u) return fail(ctx, LUUM_ARGUMENT);
    if (input_len > ctx->input_expected - ctx->input_total) return fail(ctx, LUUM_TRAILING);
    uint32_t budget = ctx->output_expected - ctx->output_total;
    uint32_t capacity = output_cap < budget + 1u ? output_cap : budget + 1u;
    z_stream *s = &ctx->stream;
    s->next_in = (Bytef *)input;
    s->avail_in = (uInt)input_len;
    s->next_out = output;
    s->avail_out = (uInt)capacity;
    int result = inflate(s, Z_NO_FLUSH);
    uint32_t used = input_len - s->avail_in;
    uint32_t made = capacity - s->avail_out;
    s->next_in = Z_NULL; s->avail_in = 0;
    s->next_out = Z_NULL; s->avail_out = 0;
    ctx->input_total += used;
    if (made > budget) return fail(ctx, LUUM_LENGTH);
    ctx->output_total += made;
    if (result == Z_MEM_ERROR) return fail(ctx, LUUM_MEMORY);
    if (result == Z_STREAM_END) {
        if (ctx->input_total != ctx->input_expected || used != input_len)
            return fail(ctx, LUUM_TRAILING);
        if (ctx->output_total != ctx->output_expected) return fail(ctx, LUUM_LENGTH);
        ctx->terminal = 1;
        *consumed = used; *produced = made;
        return LUUM_DONE;
    }
    if (result != Z_OK && result != Z_BUF_ERROR) return fail(ctx, LUUM_INVALID);
    if (used == 0 && made == 0) {
        if (input_len == 0 && ctx->input_total < ctx->input_expected) return LUUM_NEED_INPUT;
        return fail(ctx, ctx->input_total == ctx->input_expected ? LUUM_TRUNCATED : LUUM_INVALID);
    }
    *consumed = used; *produced = made;
    return LUUM_PROGRESS;
}
void luum_deflate_destroy(luum_deflate *ctx) {
    if (!ctx) return;
    inflateEnd(&ctx->stream);
    free(ctx);
}
