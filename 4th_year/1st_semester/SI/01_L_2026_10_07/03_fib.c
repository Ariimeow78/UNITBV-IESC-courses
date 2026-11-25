#include <stdint.h>
#include <inttypes.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char *argv[]) {
    if (argc != 2) {
        fprintf(stderr, "Usage: %s n\n", argv[0]);
        return 1;
    }

    uint_fast64_t n = atoi(argv[1]);
    uint_fast64_t a = 0, b = 1;

    for (uint_fast64_t i = 0; i < n; i++) {
        printf("%" PRIuFAST64 " ", a);

        uint_fast64_t next = a + b;
        a = b;
        b = next;
    }

    printf("\n");
    return 0;
}
