#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

static void emitOp(int64_t *code, int idx, int64_t op, int64_t a, int64_t b, int64_t c) {
    int off = idx * 4;
    code[off] = op; code[off + 1] = a; code[off + 2] = b; code[off + 3] = c;
}

int main(int argc, char **argv) {
    int64_t iters = argc > 1 ? strtoll(argv[1], NULL, 10) : 10000000;
    if (iters < 1) { printf("invalid iters\n"); return 1; }
    int64_t code[32 * 4] = {0};
    int64_t regs[16] = {0};

    emitOp(code, 0, 1, 0, iters, 0);
    emitOp(code, 1, 1, 1, 1, 0);
    emitOp(code, 2, 1, 2, 1234567, 0);
    emitOp(code, 3, 1, 3, 2654435761LL, 0);
    emitOp(code, 4, 3, 2, 2, 0);
    emitOp(code, 5, 6, 2, 2, 3);
    emitOp(code, 6, 9, 4, 2, 1);
    emitOp(code, 7, 10, 5, 2, 3);
    emitOp(code, 8, 3, 2, 4, 5);
    emitOp(code, 9, 11, 2, 2, 2147483647LL);
    emitOp(code, 10, 4, 0, 0, 1);
    emitOp(code, 11, 15, 0, 4, 0);
    emitOp(code, 12, 0, 0, 0, 0);

    int64_t pc = 0;
    int running = 1;
    while (running) {
        int64_t off = pc * 4;
        int64_t op = code[off], a = code[off + 1], b = code[off + 2], c = code[off + 3];
        pc++;
        switch (op) {
            case 0: running = 0; break;
            case 1: regs[a] = b; break;
            case 2: regs[a] = regs[b]; break;
            case 3: regs[a] = regs[b] + regs[c]; break;
            case 4: regs[a] = regs[b] - regs[c]; break;
            case 5: regs[a] = regs[b] * regs[c]; break;
            case 6: regs[a] = regs[b] ^ regs[c]; break;
            case 7: regs[a] = regs[b] & regs[c]; break;
            case 8: regs[a] = regs[b] | regs[c]; break;
            case 9: regs[a] = regs[b] << c; break;
            case 10: regs[a] = (int64_t)((uint64_t)regs[b] >> c); break;
            case 11: regs[a] = regs[b] & c; break;
            case 12: regs[a] = regs[a] + 1; break;
            case 13: regs[a] = regs[a] - 1; break;
            case 14: if (regs[a] == 0) pc = b; break;
            case 15: if (regs[a] != 0) pc = b; break;
            default: running = 0; break;
        }
    }
    printf("%lld\n", (long long)regs[2]);
    return 0;
}
