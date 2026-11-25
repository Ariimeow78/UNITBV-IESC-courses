#include <stdio.h>
#include "print.h"

void print(const int *array, int n) {
    if (array == 0 || n <= 0) {
        puts("(empty array)");
        return;
    }

    for (int i = 0; i < n; ++i) {
        printf("%d", array[i]);
        if (i + 1 < n)
            putchar(' ');
    }
    putchar('\n');
}
