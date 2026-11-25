#include "merge.h"

int *merge(
    const int *a,
    int n1,
    const int *b,
    int n2,
    int *result)
{
    if (result == 0 || n1 < 0 || n2 < 0 ||
        (n1 > 0 && a == 0) || (n2 > 0 && b == 0)) {
        return 0;
    }

    int i = 0;
    int j = 0;
    int k = 0;

    while (i < n1 && j < n2) {
        if (a[i] <= b[j]) {
            result[k++] = a[i++];
        } else {
            result[k++] = b[j++];
        }
    }

    while (i < n1)
        result[k++] = a[i++];

    while (j < n2)
        result[k++] = b[j++];

    return result;
}
