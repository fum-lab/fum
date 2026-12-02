#include <git2.h>
#if defined(GIT_EXPERIMENTAL_SHA256)
#error "FUMA requires the SHA-1 ABI"
#endif
_Static_assert(sizeof(git_oid) == 20, "Unexpected git_oid size");
