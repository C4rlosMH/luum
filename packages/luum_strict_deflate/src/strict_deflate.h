#ifndef LUUM_STRICT_DEFLATE_H
#define LUUM_STRICT_DEFLATE_H
#include <stdint.h>
#if defined(_WIN32)
#define LUUM_EXPORT __declspec(dllexport)
#else
#define LUUM_EXPORT __attribute__((visibility("default")))
#endif
#ifdef __cplusplus
extern "C" {
#endif
/* ABI v1. A handle belongs to one caller, never concurrent. */
typedef struct luum_deflate luum_deflate;
enum {
  LUUM_PROGRESS = 0, LUUM_DONE = 1, LUUM_NEED_INPUT = 2,
  LUUM_ARGUMENT = -1, LUUM_STATE = -2, LUUM_INVALID = -3,
  LUUM_LENGTH = -4, LUUM_TRAILING = -5, LUUM_TRUNCATED = -6,
  LUUM_MEMORY = -7
};
LUUM_EXPORT uint32_t luum_deflate_abi(void);
LUUM_EXPORT const char *luum_deflate_version(void);
/* Input: 1..256 MiB bytes, output: 0..64 MiB bytes. NULL on failure. */
LUUM_EXPORT luum_deflate *luum_deflate_create(uint32_t input_bytes, uint32_t output_bytes);
/* Each call: input <=4096, output capacity 1..8192. Buffers disjoint.
   No pointer retained. Caller resubmits unconsumed input. At end of input
   call with length zero as needed until DONE/error. Negative result is
   terminal; discard all previously emitted bytes. Output counts are zero
   on errors. NEED_INPUT requires more declared input. */
LUUM_EXPORT int32_t luum_deflate_step(luum_deflate *ctx, const uint8_t *input,
    uint32_t input_len, uint8_t *output, uint32_t output_cap,
    uint32_t *consumed, uint32_t *produced);
/* Destroy once (NULL safe); never use freed handles. */
LUUM_EXPORT void luum_deflate_destroy(luum_deflate *ctx);
#ifdef __cplusplus
}
#endif
#endif
