#include "sort.h"

int *bubbleSort(int *array, int n) {
    if (array == 0 || n < 2)
        return array;

    for (int end = n - 1; end > 0; --end) {
        int swapped = 0;

        for (int i = 0; i < end; ++i) {
            if (array[i] > array[i + 1]) {
                int temp = array[i];
                array[i] = array[i + 1];
                array[i + 1] = temp;
                swapped = 1;
            }
        }

        if (!swapped) {
            break;
        }
    }

    return array;
}

static void quickSortRange(int *array, int low, int high) {
    int i = low;
    int j = high;
    int pivot = array[low + (high - low) / 2];

    while (i <= j) {
        while (array[i] < pivot) {
            ++i;
        }
        while (array[j] > pivot) {
            --j;
        }

        if (i <= j) {
            int temp = array[i];
            array[i] = array[j];
            array[j] = temp;
            ++i;
            --j;
        }
    }

    if (low < j) {
        quickSortRange(array, low, j);
    }
    if (i < high) {
        quickSortRange(array, i, high);
    }
}

int *quickSort(int *array, int n) {
    if (array != 0 && n > 1) {
        quickSortRange(array, 0, n - 1);
    }

    return array;
}
