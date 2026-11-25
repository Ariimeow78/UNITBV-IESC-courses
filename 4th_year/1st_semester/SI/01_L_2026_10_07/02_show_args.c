#include <stdio.h>
#include <stdlib.h>

int main(int argc, char *argv[]) {
    if (argc == 1) {
        fprintf(stderr, "Usage: %s arg1 [arg2] [...]\n", argv[0]);
        exit(1);
    }
    
    for(int i = 1; i < argc; i++)
        fprintf(stdout, "Arg %d: %s\n", i, argv[i]);

    return 0;
}
