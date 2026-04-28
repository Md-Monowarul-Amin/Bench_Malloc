// malloc_benchmark_paper.c
// SIGMOD / EuroSys-style allocator evaluation suite (FIXED VERSION)

#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <string.h>
#include <pthread.h>
#include <math.h>

#define RUNS 5
#define OPS_PER_RUN 2000000   // reduced for stability
#define THREADS 4

// ---------------- TIME ----------------
static inline double now() {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

// prevent compiler optimization
volatile char sink = 0;

// ---------------- STATS ----------------
typedef struct {
    double total;
    double sq;
} stats_t;

void update_stats(stats_t *s, double x) {
    s->total += x;
    s->sq += x * x;
}

void print_stats(const char *name, stats_t s, int n) {
    double mean = s.total / n;
    double var = (s.sq / n) - (mean * mean);
    double std = (var > 0) ? sqrt(var) : 0.0;

    printf("%-30s mean=%.6f s  std=%.6f s\n", name, mean, std);
}

// ---------------- WORKLOAD 1 ----------------
double workload_uniform() {
    double start = now();
    double elapsed = 0;

    volatile char sink = 0;

    while ((elapsed = now() - start) < 1.0) {
        void *p = malloc(64);
        sink ^= ((char*)p)[0];
        free(p);
    }

    return elapsed;
}

// ---------------- WORKLOAD 2 ----------------
double workload_batch() {
    void *arr[256];

    double start = now();
    double elapsed = 0;

    while ((elapsed = now() - start) < 1.0) {

        for (int j = 0; j < 256; j++)
            arr[j] = malloc(64);

        for (int j = 0; j < 256; j++)
            free(arr[j]);
    }

    return elapsed;
}

// ---------------- WORKLOAD 3 ----------------
double workload_mixed() {
    int sizes[] = {16, 32, 64, 128, 256, 512};

    double start = now();
    double elapsed = 0;

    volatile char sink = 0;

    int i = 0;

    while ((elapsed = now() - start) < 1.0) {
        void *p = malloc(sizes[i++ % 6]);
        sink ^= ((char*)p)[0];
        free(p);
    }

    return elapsed;
}

// ---------------- THREADING ----------------
typedef struct {
    int n;
    double time;
} arg_t;

void* thread_fn(void *arg) {
    double start = now();
    volatile char sink = 0;

    while (now() - start < 1.0) {
        void *p = malloc(64);
        sink ^= ((char*)p)[0];
        free(p);
    }

    return NULL;
}

double workload_threaded() {
    pthread_t th[THREADS];

    double start = now();

    for (int i = 0; i < THREADS; i++) {
        pthread_create(&th[i], NULL, thread_fn, NULL);
    }

    for (int i = 0; i < THREADS; i++) {
        pthread_join(th[i], NULL);
    }

    return now() - start;
}

// ---------------- MAIN ----------------
int main() {
    stats_t s1 = {0}, s2 = {0}, s3 = {0}, s4 = {0};

    for (int r = 0; r < RUNS; r++) {
        printf("\nRun %d\n", r + 1);

        update_stats(&s1, workload_uniform(OPS_PER_RUN));
        update_stats(&s2, workload_batch(OPS_PER_RUN));
        update_stats(&s3, workload_mixed(OPS_PER_RUN));
        update_stats(&s4, workload_threaded(OPS_PER_RUN));
    }

    printf("\n==== FINAL RESULTS ====\n");
    print_stats("Uniform alloc/free", s1, RUNS);
    print_stats("Batch workload", s2, RUNS);
    print_stats("Mixed sizes", s3, RUNS);
    print_stats("Threaded", s4, RUNS);

    return 0;
}
