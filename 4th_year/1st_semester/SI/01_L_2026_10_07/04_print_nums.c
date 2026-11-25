#include <stdio.h>

int main(int argc, char *argv[]) {
    if (argc != 2) {
        fprintf(stderr, "Usage: %s number\n", argv[0]);
        return 1;
    }

    char *n = argv[1];

    printf("[");

    for (int i = 0; n[i] != '\0'; i++) {
        if (i > 0)
            printf(",");

        printf("%c", n[i]);
    }

    printf("]\n");
    return 0;
}
