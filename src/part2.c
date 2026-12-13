#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>

void fill_symmetric(uint32_t *data, size_t count);

#ifdef LOG_ENABLED
#define LOG(...) printf(__VA_ARGS__)
#else
#define LOG(...)
#endif

int main(int argc, char **argv)
{
    int rows, cols;

#ifdef INPUT_CONSOLE
    printf("rows and cols: ");
    if (scanf("%d %d", &rows, &cols) != 2) {
        printf("Bad input.\n");
        return 1;
    }
#else
    if (argc != 3) {
        printf("Usage: %s ROWS COLS\n", argv[0]);
        return 1;
    }
    rows = atoi(argv[1]);
    cols = atoi(argv[2]);
#endif

    if (rows <= 0 || cols <= 0) {
        printf("ROWS and COLS must be positive integers.\n");
        return 1;
    }

    size_t count = (size_t)rows * (size_t)cols;

    uint32_t *matrix = malloc(count * sizeof(uint32_t));
    if (matrix == NULL) {
        printf("Cannot allocate the matrix.\n");
        return 1;
    }
    LOG("count = %zu\n", count);

    fill_symmetric(matrix, count);

    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++)
            printf("%u ", matrix[i * cols + j]);
        printf("\n");
    }

    free(matrix);
    return 0;
}
