#ifndef HUB_GITLIB_H
#define HUB_GITLIB_H
#include <stddef.h>
#include <stdint.h>
/* Output: 32+32+20+20+32 bytes, big endian digests. */
void hub_hash(const uint8_t *data, size_t len, uint8_t out[136]);
void hub_frame_roundtrip(const uint8_t input[32], uint8_t output[32]);
#endif
