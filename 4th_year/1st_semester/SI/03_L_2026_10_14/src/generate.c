#include <stdlib.h>
#include "generate.h"

int *generate(int *array, int n) {
    if (array == NULL || n <= 0)
        return NULL;

    for (int i = 0; i < n; ++i)
        array[i] = rand();

    return array;
}
