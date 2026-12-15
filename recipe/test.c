#include <stdio.h>
#include <string.h>
/* Common MSVC idiom (e.g. Wireshark's ws_posix_compat.h); must not clash with gcrypt.h. */
#include <BaseTsd.h>
typedef SSIZE_T ssize_t;

#include <gcrypt.h>

int main(void)
{
    static const unsigned char expected[32] = {
        0xba, 0x78, 0x16, 0xbf, 0x8f, 0x01, 0xcf, 0xea,
        0x41, 0x41, 0x40, 0xde, 0x5d, 0xae, 0x22, 0x23,
        0xb0, 0x03, 0x61, 0xa3, 0x96, 0x17, 0x7a, 0x9c,
        0xb4, 0x10, 0xff, 0x61, 0xf2, 0x00, 0x15, 0xad
    };
    unsigned char digest[32];
    const char *version = gcry_check_version(GCRYPT_VERSION);

    if (!version)
        return 1;
    gcry_control(GCRYCTL_INITIALIZATION_FINISHED, 0);
    printf("libgcrypt %s\n", version);

    gcry_md_hash_buffer(GCRY_MD_SHA256, digest, "abc", 3);
    if (memcmp(digest, expected, sizeof digest) != 0) {
        fprintf(stderr, "SHA-256 mismatch\n");
        return 1;
    }
    printf("SHA-256(\"abc\") OK\n");
    return 0;
}
