#define _GNU_SOURCE

#include <errno.h>
#include <inttypes.h>
#include <math.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/prctl.h>
#include <time.h>

#define MAT_N 768

static double mat_a[MAT_N][MAT_N];
static double mat_b[MAT_N][MAT_N];
static double mat_c[MAT_N][MAT_N];

typedef struct {
    float x, y, z;
} PointAoS;

typedef struct {
    float *x, *y, *z;
} PointsSoA;

struct StructChar {
    char c;
};

struct StructPad {
    char c;
    double d;
};

struct StructMixed {
    char a;
    short b;
    int c;
    double d;
};

struct StructReorder {
    char a;
    double b;
    int c;
};

struct StructCacheLine {
    _Alignas(64) float v[16];
};

_Static_assert(sizeof(PointAoS) == 12, "PointAoS size");
_Static_assert(_Alignof(PointAoS) == 4, "PointAoS alignment");

static void *alloc_aligned(size_t align, size_t bytes)
{
    size_t rounded = (bytes + align - 1) / align * align;
    if (rounded == 0)
        rounded = align;
    void *p = aligned_alloc(align, rounded);
    if (p == NULL) {
        fprintf(stderr, "aligned_alloc(%zu, %zu): %s\n",
                align, rounded, strerror(errno));
        exit(2);
    }
    return p;
}

static uint64_t now_ns(void)
{
    struct timespec ts;
    if (clock_gettime(CLOCK_MONOTONIC_RAW, &ts) != 0) {
        perror("clock_gettime");
        exit(2);
    }
    return (uint64_t)ts.tv_sec * 1000000000ULL + (uint64_t)ts.tv_nsec;
}

static void perf_events(int enable)
{
    int option = enable ? PR_TASK_PERF_EVENTS_ENABLE : PR_TASK_PERF_EVENTS_DISABLE;
    if (prctl(option, 0UL, 0UL, 0UL, 0UL) != 0) {
        fprintf(stderr, "prctl(PR_TASK_PERF_EVENTS_%s): %s\n",
                enable ? "ENABLE" : "DISABLE", strerror(errno));
        exit(2);
    }
}

static uint64_t hash_f32(const float *p, size_t n)
{
    uint64_t h = 1469598103934665603ULL;
    for (size_t i = 0; i < n; ++i) {
        uint32_t u;
        memcpy(&u, &p[i], sizeof(u));
        h ^= (uint64_t)u;
        h *= 1099511628211ULL;
    }
    return h;
}

static int parse_int(const char *s, int *out)
{
    char *end = NULL;
    errno = 0;
    long v = strtol(s, &end, 10);
    if (errno != 0 || end == s || *end != '\0' || v < 0 || v > 1000000000L)
        return 0;
    *out = (int)v;
    return 1;
}

static int parse_size(const char *s, size_t *out)
{
    char *end = NULL;
    errno = 0;
    unsigned long long v = strtoull(s, &end, 10);
    if (errno != 0 || end == s || *end != '\0' || v == 0)
        return 0;
    *out = (size_t)v;
    return 1;
}

/* ---------- 1. Transpose ---------- */

void transpose_naive(float *dst, const float *src, int n)
{
    const size_t nn = (size_t)n;
    for (int i = 0; i < n; ++i) {
        const float *row = src + (size_t)i * nn;
        for (int j = 0; j < n; ++j)
            dst[(size_t)j * nn + (size_t)i] = row[j];
    }
}

void transpose_block(float *dst, const float *src, int n, int b)
{
    const size_t nn = (size_t)n;
    for (int ii = 0; ii < n; ii += b) {
        int iend = (b > n - ii) ? n : ii + b;
        for (int jj = 0; jj < n; jj += b) {
            int jend = (b > n - jj) ? n : jj + b;
            for (int i = ii; i < iend; ++i) {
                const float *row = src + (size_t)i * nn;
                for (int j = jj; j < jend; ++j)
                    dst[(size_t)j * nn + (size_t)i] = row[j];
            }
        }
    }
}

static void transpose_rec_rect(float *dst, const float *src, int n,
                               int r0, int c0, int h, int w)
{
    const size_t nn = (size_t)n;
    if (h <= 32 && w <= 32) {
        for (int i = 0; i < h; ++i) {
            const float *row = src + (size_t)(r0 + i) * nn + (size_t)c0;
            for (int j = 0; j < w; ++j)
                dst[(size_t)(c0 + j) * nn + (size_t)(r0 + i)] = row[j];
        }
        return;
    }
    if (h > w) {
        int h1 = h / 2;
        transpose_rec_rect(dst, src, n, r0, c0, h1, w);
        transpose_rec_rect(dst, src, n, r0 + h1, c0, h - h1, w);
    } else {
        int w1 = w / 2;
        transpose_rec_rect(dst, src, n, r0, c0, h, w1);
        transpose_rec_rect(dst, src, n, r0, c0 + w1, h, w - w1);
    }
}

void transpose_rec(float *dst, const float *src, int n)
{
    if (n <= 0)
        return;
    transpose_rec_rect(dst, src, n, 0, 0, n, n);
}

static void fill_transpose_input(float *src, int n)
{
    size_t count = (size_t)n * (size_t)n;
    for (size_t i = 0; i < count; ++i)
        src[i] = (float)(((i * 37ULL + (size_t)n * 11ULL) % 1009ULL)) * 0.125f;
}

static int check_transpose_case(int n, const char *name, int b, int b_is_used)
{
    size_t count = (size_t)n * (size_t)n;
    float *src = malloc(count * sizeof(*src));
    float *dst = malloc(count * sizeof(*dst));
    if (src == NULL || dst == NULL) {
        fprintf(stderr, "transpose check: malloc failed\n");
        free(src);
        free(dst);
        return 0;
    }
    fill_transpose_input(src, n);

    if (strcmp(name, "naive") == 0)
        transpose_naive(dst, src, n);
    else if (strcmp(name, "rec") == 0)
        transpose_rec(dst, src, n);
    else
        transpose_block(dst, src, n, b);

    int ok = 1;
    for (int i = 0; i < n && ok; ++i) {
        for (int j = 0; j < n; ++j) {
            float want = src[(size_t)i * (size_t)n + (size_t)j];
            float got = dst[(size_t)j * (size_t)n + (size_t)i];
            if (memcmp(&want, &got, sizeof(float)) != 0) {
                fprintf(stderr, "transpose mismatch: n=%d %s b=%d at (%d,%d)\n",
                        n, name, b_is_used ? b : 0, i, j);
                ok = 0;
                break;
            }
        }
    }
    free(src);
    free(dst);
    return ok;
}

static int check_transpose(void)
{
    static const int sizes[] = {
        1, 2, 3, 5, 7, 15, 16, 17, 31, 32, 33, 63, 64, 65, 93, 127, 129, 257
    };
    static const int blocks[] = {1, 7, 16, 32, 64, 78, 93, 330, 404, 511};
    const int small_count = (int)(sizeof(sizes) / sizeof(sizes[0]));
    const int block_count = (int)(sizeof(blocks) / sizeof(blocks[0]));

    for (int s = 0; s < small_count; ++s) {
        int n = sizes[s];
        if (!check_transpose_case(n, "naive", 0, 0) ||
            !check_transpose_case(n, "rec", 0, 0))
            return 0;
        for (int k = 0; k < block_count; ++k) {
            if (!check_transpose_case(n, "block", blocks[k], 1))
                return 0;
        }
    }

    /* Target size as an additional end-to-end check before measurements. */
    if (!check_transpose_case(4096, "naive", 0, 0) ||
        !check_transpose_case(4096, "rec", 0, 0))
        return 0;
    for (int k = 0; k < block_count; ++k) {
        if (!check_transpose_case(4096, "block", blocks[k], 1))
            return 0;
    }

    printf("transpose_check=OK small_sizes=1,2,3,5,7,15,16,17,31,32,33,63,64,65,93,127,129,257 "
           "target_n=4096 blocks=1,7,16,32,64,78,93,330,404,511 algorithms=naive,block,rec\n");
    return 1;
}

static int run_transpose(int n, const char *algo, int b)
{
    if (n <= 0) {
        fprintf(stderr, "transpose: n must be positive\n");
        return 2;
    }
    if (strcmp(algo, "block") == 0 && b <= 0) {
        fprintf(stderr, "transpose: block size must be positive\n");
        return 2;
    }
    size_t count = (size_t)n * (size_t)n;
    float *src = alloc_aligned(64, count * sizeof(*src));
    float *dst = alloc_aligned(64, count * sizeof(*dst));
    fill_transpose_input(src, n);
    memset(dst, 0, count * sizeof(*dst));

    perf_events(1);
    uint64_t t0 = now_ns();
    if (strcmp(algo, "naive") == 0)
        transpose_naive(dst, src, n);
    else if (strcmp(algo, "rec") == 0)
        transpose_rec(dst, src, n);
    else if (strcmp(algo, "block") == 0)
        transpose_block(dst, src, n, b);
    else {
        perf_events(0);
        fprintf(stderr, "transpose: unknown algorithm %s\n", algo);
        free(src);
        free(dst);
        return 2;
    }
    uint64_t t1 = now_ns();
    perf_events(0);

    uint64_t checksum = hash_f32(dst, count);
    printf("experiment=transpose algo=%s n=%d b=%d time_ns=%" PRIu64
           " checksum=%016" PRIx64 "\n",
           algo, n, strcmp(algo, "block") == 0 ? b : 0,
           t1 - t0, checksum);
    free(src);
    free(dst);
    return 0;
}

/* ---------- 2. Matrix multiplication ---------- */

static __attribute__((noinline)) void matmul_ijk(void)
{
    for (int i = 0; i < MAT_N; ++i)
        for (int j = 0; j < MAT_N; ++j)
            for (int k = 0; k < MAT_N; ++k)
                mat_c[i][j] += mat_a[i][k] * mat_b[k][j];
}

static __attribute__((noinline)) void matmul_ikj(void)
{
    for (int i = 0; i < MAT_N; ++i) {
        for (int k = 0; k < MAT_N; ++k) {
            const double aik = mat_a[i][k];
            for (int j = 0; j < MAT_N; ++j)
                mat_c[i][j] += aik * mat_b[k][j];
        }
    }
}

static double matrix_value_a(int i, int k)
{
    return (double)((i * 7 + k * 13) % 17 - 8);
}

static double matrix_value_b(int k, int j)
{
    return (double)((k * 11 + j * 5) % 19 - 9);
}

static void init_matrices(void)
{
    for (int i = 0; i < MAT_N; ++i) {
        for (int j = 0; j < MAT_N; ++j) {
            mat_a[i][j] = matrix_value_a(i, j);
            mat_b[i][j] = matrix_value_b(i, j);
            mat_c[i][j] = 0.0;
        }
    }
}

static int validate_full_matmul(int64_t *checksum_out)
{
    int64_t sum = 0;
    for (int i = 0; i < MAT_N; ++i) {
        for (int j = 0; j < MAT_N; ++j) {
            double v = mat_c[i][j];
            if (!isfinite(v) || trunc(v) != v || fabs(v) > 1.0e12)
                return 0;
            sum += (int64_t)v;
        }
    }

    int64_t expected = 0;
    for (int k = 0; k < MAT_N; ++k) {
        int64_t col_a = 0;
        int64_t row_b = 0;
        for (int i = 0; i < MAT_N; ++i)
            col_a += (int64_t)mat_a[i][k];
        for (int j = 0; j < MAT_N; ++j)
            row_b += (int64_t)mat_b[k][j];
        expected += col_a * row_b;
    }
    if (sum != expected)
        return 0;

    static const int samples[][2] = {
        {0, 0}, {0, MAT_N - 1}, {123, 456}, {MAT_N / 2, MAT_N / 3},
        {MAT_N - 1, 0}, {MAT_N - 1, MAT_N - 1}
    };
    const int sample_count = (int)(sizeof(samples) / sizeof(samples[0]));
    for (int s = 0; s < sample_count; ++s) {
        int i = samples[s][0];
        int j = samples[s][1];
        int64_t value = 0;
        for (int k = 0; k < MAT_N; ++k)
            value += (int64_t)mat_a[i][k] * (int64_t)mat_b[k][j];
        if (mat_c[i][j] != (double)value)
            return 0;
    }
    *checksum_out = sum;
    return 1;
}

static void small_matmul(double *c, const double *a, const double *b, int n, int ikj)
{
    size_t nn = (size_t)n;
    if (!ikj) {
        for (int i = 0; i < n; ++i)
            for (int j = 0; j < n; ++j)
                for (int k = 0; k < n; ++k)
                    c[(size_t)i * nn + (size_t)j] +=
                        a[(size_t)i * nn + (size_t)k] * b[(size_t)k * nn + (size_t)j];
    } else {
        for (int i = 0; i < n; ++i)
            for (int k = 0; k < n; ++k) {
                double aik = a[(size_t)i * nn + (size_t)k];
                for (int j = 0; j < n; ++j)
                    c[(size_t)i * nn + (size_t)j] +=
                        aik * b[(size_t)k * nn + (size_t)j];
            }
    }
}

static int check_matmul(void)
{
    static const int sizes[] = {1, 2, 3, 5, 7, 15, 16, 17, 31, 33, 63, 65};
    const int size_count = (int)(sizeof(sizes) / sizeof(sizes[0]));
    for (int s = 0; s < size_count; ++s) {
        int n = sizes[s];
        size_t nn = (size_t)n * (size_t)n;
        double *a = calloc(nn, sizeof(*a));
        double *b = calloc(nn, sizeof(*b));
        double *cijk = calloc(nn, sizeof(*cijk));
        double *cikj = calloc(nn, sizeof(*cikj));
        if (a == NULL || b == NULL || cijk == NULL || cikj == NULL) {
            fprintf(stderr, "matmul check: calloc failed\n");
            free(a); free(b); free(cijk); free(cikj);
            return 0;
        }
        for (int i = 0; i < n; ++i) {
            for (int j = 0; j < n; ++j) {
                a[(size_t)i * (size_t)n + (size_t)j] = (double)((i * 7 + j * 13) % 17 - 8);
                b[(size_t)i * (size_t)n + (size_t)j] = (double)((i * 11 + j * 5) % 19 - 9);
            }
        }
        small_matmul(cijk, a, b, n, 0);
        small_matmul(cikj, a, b, n, 1);
        for (int i = 0; i < n; ++i) {
            for (int j = 0; j < n; ++j) {
                long double ref = 0.0L;
                for (int k = 0; k < n; ++k)
                    ref += (long double)a[(size_t)i * (size_t)n + (size_t)k] *
                           (long double)b[(size_t)k * (size_t)n + (size_t)j];
                double want = (double)ref;
                double g1 = cijk[(size_t)i * (size_t)n + (size_t)j];
                double g2 = cikj[(size_t)i * (size_t)n + (size_t)j];
                if (g1 != want || g2 != want) {
                    fprintf(stderr, "matmul check mismatch: n=%d at (%d,%d)\n", n, i, j);
                    free(a); free(b); free(cijk); free(cikj);
                    return 0;
                }
            }
        }
        free(a); free(b); free(cijk); free(cikj);
    }
    printf("matmul_check=OK small_sizes=1,2,3,5,7,15,16,17,31,33,63,65 orders=ijk,ikj\n");
    return 1;
}

static int run_matmul(const char *order)
{
    int ikj;
    if (strcmp(order, "ijk") == 0)
        ikj = 0;
    else if (strcmp(order, "ikj") == 0)
        ikj = 1;
    else {
        fprintf(stderr, "matmul: unknown order %s\n", order);
        return 2;
    }

    init_matrices();
    perf_events(1);
    uint64_t t0 = now_ns();
    if (!ikj)
        matmul_ijk();
    else
        matmul_ikj();
    uint64_t t1 = now_ns();
    perf_events(0);

    int64_t checksum = 0;
    int valid = validate_full_matmul(&checksum);
    printf("experiment=matmul order=%s n=%d time_ns=%" PRIu64
           " checksum=%" PRId64 " valid=%d\n",
           order, MAT_N, t1 - t0, checksum, valid);
    return valid ? 0 : 1;
}

/* ---------- 3. AoS / SoA ---------- */

__attribute__((noinline)) float sum_x_aos(const PointAoS *p, size_t n)
{
    float sum = 0.0f;
    for (size_t i = 0; i < n; ++i)
        sum += p[i].x;
    return sum;
}

__attribute__((noinline)) float sum_x_soa(const PointsSoA *p, size_t n)
{
    float sum = 0.0f;
    for (size_t i = 0; i < n; ++i)
        sum += p->x[i];
    return sum;
}

static __attribute__((noinline)) float sum_all_aos(const PointAoS *p, size_t n)
{
    float sum = 0.0f;
    for (size_t i = 0; i < n; ++i)
        sum += p[i].x + p[i].y + p[i].z;
    return sum;
}

static __attribute__((noinline)) float sum_all_soa(const PointsSoA *p, size_t n)
{
    float sum = 0.0f;
    for (size_t i = 0; i < n; ++i)
        sum += p->x[i] + p->y[i] + p->z[i];
    return sum;
}

/* Binary values keep the 10^7-point sums exact in float (below 2^24). */
static float point_x(size_t i) { return (i % 3ULL == 0) ? 1.0f : 0.0f; }
static float point_y(size_t i) { return (i % 5ULL == 0) ? 1.0f : 0.0f; }
static float point_z(size_t i) { return (i % 7ULL == 0) ? 1.0f : 0.0f; }

static double ref_points_x(size_t n)
{
    double sum = 0.0;
    for (size_t i = 0; i < n; ++i)
        sum += point_x(i);
    return sum;
}

static double ref_points_all(size_t n)
{
    double sum = 0.0;
    for (size_t i = 0; i < n; ++i)
        sum += point_x(i) + point_y(i) + point_z(i);
    return sum;
}

static int close_float(float got, double want)
{
    double tolerance = 1.0e-5 * fmax(1.0, fabs(want));
    return fabs((double)got - want) <= tolerance;
}

static int check_points(void)
{
    static const size_t sizes[] = {0, 1, 2, 3, 7, 17, 33, 257, 1025};
    const size_t size_count = sizeof(sizes) / sizeof(sizes[0]);
    for (size_t s = 0; s < size_count; ++s) {
        size_t n = sizes[s];
        PointAoS *aos = calloc(n ? n : 1, sizeof(*aos));
        PointsSoA soa = {0};
        soa.x = calloc(n ? n : 1, sizeof(*soa.x));
        soa.y = calloc(n ? n : 1, sizeof(*soa.y));
        soa.z = calloc(n ? n : 1, sizeof(*soa.z));
        if (aos == NULL || soa.x == NULL || soa.y == NULL || soa.z == NULL) {
            fprintf(stderr, "points check: calloc failed\n");
            free(aos); free(soa.x); free(soa.y); free(soa.z);
            return 0;
        }
        for (size_t i = 0; i < n; ++i) {
            aos[i].x = soa.x[i] = point_x(i);
            aos[i].y = soa.y[i] = point_y(i);
            aos[i].z = soa.z[i] = point_z(i);
        }
        double rx = ref_points_x(n);
        double rall = ref_points_all(n);
        int ok = close_float(sum_x_aos(aos, n), rx) &&
                 close_float(sum_x_soa(&soa, n), rx) &&
                 close_float(sum_all_aos(aos, n), rall) &&
                 close_float(sum_all_soa(&soa, n), rall);
        free(aos); free(soa.x); free(soa.y); free(soa.z);
        if (!ok) {
            fprintf(stderr, "points check mismatch: n=%zu\n", n);
            return 0;
        }
    }
    printf("points_check=OK sizes=0,1,2,3,7,17,33,257,1025 variants=aos_x,soa_x,aos_all,soa_all\n");
    return 1;
}

static int run_points(const char *variant, size_t n)
{
    int is_aos = (strncmp(variant, "aos_", 4) == 0);
    int all_fields = (strcmp(variant, "aos_all") == 0 || strcmp(variant, "soa_all") == 0);
    if (!is_aos && strncmp(variant, "soa_", 4) != 0) {
        fprintf(stderr, "points: unknown variant %s\n", variant);
        return 2;
    }
    if (!(strcmp(variant, "aos_x") == 0 || strcmp(variant, "aos_all") == 0 ||
          strcmp(variant, "soa_x") == 0 || strcmp(variant, "soa_all") == 0)) {
        fprintf(stderr, "points: unknown variant %s\n", variant);
        return 2;
    }

    PointAoS *aos = NULL;
    PointsSoA soa = {0};
    if (is_aos) {
        aos = alloc_aligned(64, n * sizeof(*aos));
        for (size_t i = 0; i < n; ++i) {
            aos[i].x = point_x(i);
            aos[i].y = point_y(i);
            aos[i].z = point_z(i);
        }
    } else {
        soa.x = alloc_aligned(64, n * sizeof(*soa.x));
        soa.y = alloc_aligned(64, n * sizeof(*soa.y));
        soa.z = alloc_aligned(64, n * sizeof(*soa.z));
        for (size_t i = 0; i < n; ++i) {
            soa.x[i] = point_x(i);
            soa.y[i] = point_y(i);
            soa.z[i] = point_z(i);
        }
    }

    float result;
    perf_events(1);
    uint64_t t0 = now_ns();
    if (strcmp(variant, "aos_x") == 0)
        result = sum_x_aos(aos, n);
    else if (strcmp(variant, "aos_all") == 0)
        result = sum_all_aos(aos, n);
    else if (strcmp(variant, "soa_x") == 0)
        result = sum_x_soa(&soa, n);
    else
        result = sum_all_soa(&soa, n);
    uint64_t t1 = now_ns();
    perf_events(0);

    double reference = all_fields ? ref_points_all(n) : ref_points_x(n);
    int valid = close_float(result, reference);
    int logical_b = all_fields ? 12 : 4;
    int line_b = (is_aos && !all_fields) ? 12 : logical_b;

    printf("experiment=points variant=%s n=%zu time_ns=%" PRIu64
           " result=%.6f logical_B_per_point=%d line_bytes_per_point=%d valid=%d\n",
           variant, n, t1 - t0, (double)result, logical_b, line_b, valid);

    free(aos);
    free(soa.x);
    free(soa.y);
    free(soa.z);
    return valid ? 0 : 1;
}

/* ---------- 4. Structures and alignment ---------- */

static void print_structs(void)
{
    printf("struct=StructChar sizeof=%zu alignof=%zu\n",
           sizeof(struct StructChar), _Alignof(struct StructChar));
    printf("struct=StructPad sizeof=%zu alignof=%zu offset_d=%zu\n",
           sizeof(struct StructPad), _Alignof(struct StructPad),
           offsetof(struct StructPad, d));
    printf("struct=StructMixed sizeof=%zu alignof=%zu offset_d=%zu\n",
           sizeof(struct StructMixed), _Alignof(struct StructMixed),
           offsetof(struct StructMixed, d));
    printf("struct=StructReorder sizeof=%zu alignof=%zu offset_b=%zu offset_c=%zu\n",
           sizeof(struct StructReorder), _Alignof(struct StructReorder),
           offsetof(struct StructReorder, b), offsetof(struct StructReorder, c));
    printf("struct=PointAoS sizeof=%zu alignof=%zu\n",
           sizeof(PointAoS), _Alignof(PointAoS));
    printf("struct=StructCacheLine sizeof=%zu alignof=%zu\n",
           sizeof(struct StructCacheLine), _Alignof(struct StructCacheLine));
}

static __attribute__((noinline)) void axpy_kernel(float *restrict y,
                                                  const float *restrict x,
                                                  size_t n)
{
    for (size_t i = 0; i < n; ++i)
        y[i] = x[i] + 0.5f * y[i];
}

static void init_axpy(float *x, float *y, size_t n)
{
    for (size_t i = 0; i < n; ++i) {
        x[i] = (float)(i % 17ULL);
        y[i] = (float)(i % 19ULL);
    }
}

static int check_align(void)
{
    static const size_t sizes[] = {1, 3, 7, 17, 33, 255, 1024};
    static const int reps_list[] = {1, 3, 7};
    for (size_t s = 0; s < sizeof(sizes) / sizeof(sizes[0]); ++s) {
        for (size_t r = 0; r < sizeof(reps_list) / sizeof(reps_list[0]); ++r) {
            size_t n = sizes[s];
            int reps = reps_list[r];
            size_t bytes = n * sizeof(float) + 64;
            for (int shifted = 0; shifted <= 1; ++shifted) {
                float *xb = alloc_aligned(64, bytes);
                float *yb = alloc_aligned(64, bytes);
                float *x = shifted ? xb + 1 : xb;
                float *y = shifted ? yb + 1 : yb;
                init_axpy(x, y, n);
                for (int k = 0; k < reps; ++k)
                    axpy_kernel(y, x, n);
                for (size_t i = 0; i < n; ++i) {
                    double want = (double)(i % 19ULL);
                    double xv = (double)(i % 17ULL);
                    for (int k = 0; k < reps; ++k)
                        want = xv + 0.5 * want;
                    if (fabs((double)y[i] - want) > 1.0e-6) {
                        fprintf(stderr, "align check mismatch: n=%zu reps=%d shifted=%d i=%zu\n",
                                n, reps, shifted, i);
                        free(xb); free(yb);
                        return 0;
                    }
                }
                if ((((uintptr_t)x) & 63U) != (shifted ? 4U : 0U)) {
                    fprintf(stderr, "align check: unexpected pointer alignment\n");
                    free(xb); free(yb);
                    return 0;
                }
                free(xb); free(yb);
            }
        }
    }
    printf("align_check=OK sizes=1,3,7,17,33,255,1024 reps=1,3,7 modes=aligned_64,shift_4\n");
    return 1;
}

static int run_align(size_t n, int reps, const char *mode)
{
    int shifted;
    if (strcmp(mode, "aligned") == 0)
        shifted = 0;
    else if (strcmp(mode, "shift4") == 0)
        shifted = 1;
    else {
        fprintf(stderr, "align: unknown mode %s\n", mode);
        return 2;
    }
    if (n == 0 || reps <= 0) {
        fprintf(stderr, "align: n and reps must be positive\n");
        return 2;
    }

    size_t bytes = n * sizeof(float) + 64;
    float *xb = alloc_aligned(64, bytes);
    float *yb = alloc_aligned(64, bytes);
    float *x = shifted ? xb + 1 : xb;
    float *y = shifted ? yb + 1 : yb;
    init_axpy(x, y, n);

    perf_events(1);
    uint64_t t0 = now_ns();
    for (int r = 0; r < reps; ++r)
        axpy_kernel(y, x, n);
    uint64_t t1 = now_ns();
    perf_events(0);

    uint64_t checksum = hash_f32(y, n);
    unsigned ptr_mod64 = (unsigned)((uintptr_t)x & 63U);
    printf("experiment=align n=%zu reps=%d mode=%s ptr_mod64=%u time_ns=%" PRIu64
           " checksum=%016" PRIx64 "\n",
           n, reps, mode, ptr_mod64, t1 - t0, checksum);
    free(xb);
    free(yb);
    return 0;
}

/* ---------- Perf calibration ---------- */

static __attribute__((noinline)) float scan_lines(const float *p, size_t n)
{
    float sum = 0.0f;
    for (size_t i = 0; i < n; i += 16)
        sum += p[i];
    return sum;
}

static int run_perf_check(size_t bytes)
{
    size_t n = (bytes + sizeof(float) - 1) / sizeof(float);
    float *p = alloc_aligned(64, n * sizeof(*p));
    for (size_t i = 0; i < n; ++i)
        p[i] = (float)(i % 29ULL);

    perf_events(1);
    uint64_t t0 = now_ns();
    float sum = scan_lines(p, n);
    uint64_t t1 = now_ns();
    perf_events(0);

    printf("experiment=perf_check bytes=%zu loaded_floats=%zu sum=%.1f time_ns=%" PRIu64 "\n",
           bytes, (n + 15) / 16, (double)sum, t1 - t0);
    free(p);
    return 0;
}

static void usage(const char *prog)
{
    fprintf(stderr,
            "usage:\n"
            "  %s structs\n"
            "  %s transpose check\n"
            "  %s transpose naive <n>\n"
            "  %s transpose block <n> <b>\n"
            "  %s transpose rec <n>\n"
            "  %s matmul check\n"
            "  %s matmul <ijk|ikj>\n"
            "  %s points check\n"
            "  %s points <aos_x|soa_x|aos_all|soa_all> <n>\n"
            "  %s align check\n"
            "  %s align <n_floats> <reps> <aligned|shift4>\n"
            "  %s perf-check <bytes>\n",
            prog, prog, prog, prog, prog, prog, prog, prog, prog, prog, prog, prog);
}

int main(int argc, char **argv)
{
    /* Start with counters disabled; kernels in this mode enable them only
       around the measured kernel via PR_TASK_PERF_EVENTS_ENABLE. */
    perf_events(0);

    if (argc < 2) {
        usage(argv[0]);
        return 2;
    }

    if (strcmp(argv[1], "structs") == 0 && argc == 2) {
        print_structs();
        return 0;
    }

    if (strcmp(argv[1], "transpose") == 0) {
        if (argc == 3 && strcmp(argv[2], "check") == 0)
            return check_transpose() ? 0 : 1;
        int n, b = 0;
        if (argc == 4 && strcmp(argv[2], "naive") == 0 && parse_int(argv[3], &n))
            return run_transpose(n, "naive", 0);
        if (argc == 4 && strcmp(argv[2], "rec") == 0 && parse_int(argv[3], &n))
            return run_transpose(n, "rec", 0);
        if (argc == 5 && strcmp(argv[2], "block") == 0 &&
            parse_int(argv[3], &n) && parse_int(argv[4], &b))
            return run_transpose(n, "block", b);
        usage(argv[0]);
        return 2;
    }

    if (strcmp(argv[1], "matmul") == 0) {
        if (argc == 3 && strcmp(argv[2], "check") == 0)
            return check_matmul() ? 0 : 1;
        if (argc == 3)
            return run_matmul(argv[2]);
        usage(argv[0]);
        return 2;
    }

    if (strcmp(argv[1], "points") == 0) {
        if (argc == 3 && strcmp(argv[2], "check") == 0)
            return check_points() ? 0 : 1;
        size_t n;
        if (argc == 4 && parse_size(argv[3], &n))
            return run_points(argv[2], n);
        usage(argv[0]);
        return 2;
    }

    if (strcmp(argv[1], "align") == 0) {
        if (argc == 3 && strcmp(argv[2], "check") == 0)
            return check_align() ? 0 : 1;
        size_t n;
        int reps;
        if (argc == 5 && parse_size(argv[2], &n) && parse_int(argv[3], &reps))
            return run_align(n, reps, argv[4]);
        usage(argv[0]);
        return 2;
    }

    if (strcmp(argv[1], "perf-check") == 0) {
        size_t bytes;
        if (argc == 3 && parse_size(argv[2], &bytes))
            return run_perf_check(bytes);
        usage(argv[0]);
        return 2;
    }

    usage(argv[0]);
    return 2;
}
