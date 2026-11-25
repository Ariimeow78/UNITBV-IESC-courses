#include <stdio.h>
#include <string.h>

int main(void) {
    char s[1000];
    char words[100][100];
    int n = 0, max = 0;

    printf("Enter text: ");
    if (fgets(s, sizeof(s), stdin) == NULL)
        return 1;

    char *word = strtok(s, " \t\n");

    while (word != NULL) {
        strcpy(words[n], word);

        int len = strlen(word);
        if (len > max)
            max = len;

        n++;
        word = strtok(NULL, " \t\n");
    }

    for (int i = 0; i < max + 4; i++)
        printf("*");
    printf("\n");

    for (int i = 0; i < n; i++) {
        printf("* %-*s *\n", max, words[i]);
    }

    for (int i = 0; i < max + 4; i++)
        printf("*");
    printf("\n");

    return 0;
}
