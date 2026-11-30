/* [CTX] frame = "MARSHAL"  format = ".c"  encoding = u8[]  state = BITMASK */
#include <stdio.h>
#include <stdlib.h>

/* format detection by magic -> one-hot bitmask (ZIP=001 ELF=010 PACK=100) */
static int fmt_bit(const unsigned char *h, long n) {
    if (n < 4) return 0;
    if (h[0]==0x50 && h[1]==0x4B && h[2]==0x03 && h[3]==0x04) return 0b001; /* ZIP  */
    if (h[0]==0x7f && h[1]=='E'  && h[2]=='L'  && h[3]=='F')  return 0b010; /* ELF  */
    if (h[0]=='P'  && h[1]=='A'  && h[2]=='C'  && h[3]=='K')  return 0b100; /* PACK */
    return 0b000;
}

int main(int argc, char **argv) {
    if (argc < 2) { fprintf(stderr, "usage: marshal <file> [window]\n"); return 2; }
    long win = (argc > 2) ? atol(argv[2]) : 64;

    FILE *f = fopen(argv[1], "rb");
    if (!f) { perror("open"); return 1; }
    fseek(f, 0, SEEK_END); long sz = ftell(f); fseek(f, 0, SEEK_SET);
    unsigned char *buf = malloc(sz ? sz : 1);
    if (fread(buf, 1, sz, f) != (size_t)sz) { perror("read"); return 1; }
    fclose(f);

    int bit = fmt_bit(buf, sz);
    const char *name = bit==1?"ZIP":bit==2?"ELF":bit==4?"PACK":"UNKNOWN";
    printf("FRAME=MARSHAL  FILE=%s  BYTES=%ld  FORMAT=%s  MASK=%d%d%d\n",
           argv[1], sz, name, (bit>>2)&1, (bit>>1)&1, bit&1);

    /* remainder = bytes after the 4 magic bytes, shown as a continuous bitmask window */
    long start = (sz >= 4) ? 4 : 0;
    long end = start + win; if (end > sz) end = sz;
    for (long i = start; i < end; i++) {
        if ((i - start) % 6 == 0) printf("\n%08lx  ", i);
        unsigned char b = buf[i];
        for (int k = 7; k >= 0; k--) putchar(((b>>k)&1) ? '1' : '0');
        putchar(' ');
    }
    putchar('\n');
    free(buf);
    return 0;
}
