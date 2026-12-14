#include <errno.h>
#include <stdio.h>
#include <sys/resource.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

int main(int argc, char **argv) {
    if (argc < 2) return 2;
    struct timespec start, end;
    if (clock_gettime(CLOCK_MONOTONIC, &start) < 0) return 2;
    pid_t child = fork();
    if (child < 0) return 2;
    if (child == 0) {
        execvp(argv[1], argv + 1);
        perror(argv[1]);
        _exit(127);
    }
    int status;
    struct rusage usage;
    pid_t result;
    do {
        result = wait4(child, &status, 0, &usage);
    } while (result == -1 && errno == EINTR);
    if (result == -1 || clock_gettime(CLOCK_MONOTONIC, &end) < 0) return 2;
    long long rss = usage.ru_maxrss;
#ifndef __APPLE__
    rss *= 1024;
#endif
    int exit_status = WIFEXITED(status) ? WEXITSTATUS(status) : 128 + WTERMSIG(status);
    fprintf(stderr, "wall_s=%.6f user_s=%.6f sys_s=%.6f peak_rss_bytes=%lld exit=%d\n",
            (end.tv_sec - start.tv_sec) + (end.tv_nsec - start.tv_nsec) / 1e9,
            usage.ru_utime.tv_sec + usage.ru_utime.tv_usec / 1e6,
            usage.ru_stime.tv_sec + usage.ru_stime.tv_usec / 1e6, rss, exit_status);
    return exit_status;
}
