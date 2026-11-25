#include <stdio.h>
#include <stdlib.h>
#include <time.h>

#include "constants.h"
#include "generate.h"
#include "merge.h"
#include "print.h"
#include "sort.h"

static int array1[N];
static int array2[N];
static int merged[2 * N];

int main(void) {
    srand((unsigned int)time(NULL));

    printf("N = %d elements per input array\n", N);

    if (generate(array1, N) == NULL || generate(array2, N) == NULL) {
        fprintf(stderr, "Error: invalid array configuration.\n");
        return EXIT_FAILURE;
    }

    bubbleSort(array1, N);
    quickSort(array2, N);

    if (merge(array1, N, array2, N, merged) == NULL) {
        fprintf(stderr, "Error: merge failed.\n");
        return EXIT_FAILURE;
    }

#ifdef PRINT_ARRAYS
    puts("Sorted array 1:");
    print(array1, N);
    puts("Sorted array 2:");
    print(array2, N);
    puts("Merged array:");
    print(merged, 2 * N);
#else
    printf("Sorting and merging completed (%d output elements).\n", 2 * N);
#endif

    return EXIT_SUCCESS;
}
