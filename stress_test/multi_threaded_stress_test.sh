// mt_stress_test.c
#include<pthread.h>
#include<stdlib.h>
#include<stdio.h>
#include<time.h>

#define MAX_THREADS 32
#define ITERATIONS 1000000
#define ALLOC_SIZE 128

void* worker(void* arg) {
    long tid = (long)arg;
    void* ptrs[10];

    for (int i = 0; i < ITERATIONS; i++) {
        // Allocate
        for (int j = 0; j < 10; j++) {
            ptrs[j] = malloc(ALLOC_SIZE);
            if (!ptrs[j]) {
                fprintf(stderr, "Thread%ld: malloc failed at iteration%d\n", tid, i);
                return NULL;
            }
            // Touch memory
            *(char*)ptrs[j] = tid;
        }

        // Free in random order
        for (int j = 0; j < 10; j++) {
            free(ptrs[j]);
        }
    }

    return NULL;
}

int main(int argc, char *argv[]) {
    if (argc != 2) {
        fprintf(stderr, "Usage:%s <num_threads>\n", argv[0]);
        return 1;
    }

    int num_threads = atoi(argv[1]);
    if (num_threads > MAX_THREADS) {
        fprintf(stderr, "Max threads:%d\n", MAX_THREADS);
        return 1;
    }

    printf("Running stress test with%d threads\n", num_threads);

    pthread_t threads[MAX_THREADS];
    struct timespec start, end;

    clock_gettime(CLOCK_MONOTONIC, &start);

    // Create threads
    for (long i = 0; i < num_threads; i++) {
        if (pthread_create(&threads[i], NULL, worker, (void*)i) != 0) {
            fprintf(stderr, "Failed to create thread%ld\n", i);
            return 1;
        }
    }

    // Join threads
    for (int i = 0; i < num_threads; i++) {
        pthread_join(threads[i], NULL);
    }

    clock_gettime(CLOCK_MONOTONIC, &end);

    double elapsed = (end.tv_sec - start.tv_sec) +
                     (end.tv_nsec - start.tv_nsec) / 1e9;

    printf("Completed in%.2f seconds\n", elapsed);
    printf("Throughput:%.0f ops/sec\n",
           (num_threads * ITERATIONS * 10 * 2) / elapsed);  // *2 for malloc+free

    return 0;
}
