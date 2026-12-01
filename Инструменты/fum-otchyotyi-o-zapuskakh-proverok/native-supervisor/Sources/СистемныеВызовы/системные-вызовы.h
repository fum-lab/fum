#include <sys/stat.h>
#include <sys/wait.h>
#include <unistd.h>
#include <signal.h>
#include <pthread.h>
#include <time.h>
#include <errno.h>
#include <fcntl.h>
#include <poll.h>
#include <spawn.h>
#include <stdlib.h>
#include <string.h>

// C-адаптер: прямой вызов системного flock без неоднозначности имени структуры.
static inline int fum_flock(int fd, int operation) { return flock(fd, operation); }

static inline int fum_fcntl_getfd(int fd) {
    return fcntl(fd, F_GETFD);
}

static inline int fum_fcntl_setfd(int fd, int flags) {
    return fcntl(fd, F_SETFD, flags);
}

static inline int fum_fcntl_getfl(int fd) {
    return fcntl(fd, F_GETFL);
}

static inline int fum_fcntl_setfl(int fd, int flags) {
    return fcntl(fd, F_SETFL, flags);
}

#ifdef F_GETPATH
static inline int fum_fcntl_getpath(int fd, void *buffer) {
    return fcntl(fd, F_GETPATH, buffer);
}
#endif

// Доступ к макросам SDK, которые недоступны непосредственно из Swift.
static inline int fum_errno(void) {
    return errno;
}

typedef void (*fum_sig_handler_t)(int);

static inline fum_sig_handler_t fum_sig_dfl(void) {
    return SIG_DFL;
}

static inline fum_sig_handler_t fum_sig_ign(void) {
    return SIG_IGN;
}

static inline clockid_t fum_clock_monotonic(void) {
    return CLOCK_MONOTONIC;
}

static inline clockid_t fum_clock_uptime_raw(void) {
    return CLOCK_UPTIME_RAW;
}
