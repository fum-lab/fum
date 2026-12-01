#include <fcntl.h>

#ifdef F_GETPATH
static inline int fum_fcntl_getpath(int fd, void *buffer) {
    return fcntl(fd, F_GETPATH, buffer);
}
#endif
