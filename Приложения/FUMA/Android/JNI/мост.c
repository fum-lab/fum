#define _GNU_SOURCE
#include <dlfcn.h>
#include <errno.h>
#include <fcntl.h>
#include <jni.h>
#include <limits.h>
#include <signal.h>
#include <spawn.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/syscall.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

extern char **environ;

enum { max_input = 65536, max_output = 262144, wait_seconds = 15 };

static bool write_all(int fd, const unsigned char *bytes, size_t count) {
    while (count != 0) {
        ssize_t n = write(fd, bytes, count);
        if (n < 0 && errno == EINTR) continue;
        if (n <= 0) return false;
        bytes += n;
        count -= (size_t)n;
    }
    return true;
}

static bool wait_success(pid_t pid) {
    struct timespec start, now, pause = { .tv_nsec = 10000000 };
    int status;
    if (clock_gettime(CLOCK_MONOTONIC, &start) == 0) {
        for (;;) {
            pid_t result = waitpid(pid, &status, WNOHANG);
            if (result == pid) return WIFEXITED(status) && WEXITSTATUS(status) == 0;
            if (result < 0 && errno != EINTR) return false;
            if (clock_gettime(CLOCK_MONOTONIC, &now) != 0 ||
                now.tv_sec - start.tv_sec >= wait_seconds) break;
            nanosleep(&pause, NULL);
        }
    }
    kill(pid, SIGKILL);
    while (waitpid(pid, &status, 0) < 0 && errno == EINTR) {}
    return false;
}

static bool run_worker(const char *binary, char *flag, int input, int output) {
    Dl_info info;
    char path[PATH_MAX];
    if (dladdr((const void *)&run_worker, &info) == 0 || info.dli_fname == NULL) return false;
    const char *separator = strrchr(info.dli_fname, '/');
    if (separator == NULL) return false;
    int length = snprintf(path, sizeof(path), "%.*s/%s",
                          (int)(separator - info.dli_fname), info.dli_fname, binary);
    if (length < 0 || (size_t)length >= sizeof(path)) return false;

    posix_spawn_file_actions_t actions;
    if (posix_spawn_file_actions_init(&actions) != 0) return false;
    int error = posix_spawn_file_actions_adddup2(&actions, input, STDIN_FILENO);
    if (error == 0) error = posix_spawn_file_actions_adddup2(&actions, output, STDOUT_FILENO);
    char *args[] = { path, flag, NULL };
    pid_t pid;
    if (error == 0) error = posix_spawn(&pid, path, &actions, NULL, args, environ);
    posix_spawn_file_actions_destroy(&actions);
    return error == 0 && wait_success(pid);
}

static void failure(JNIEnv *env, const char *type, const char *message) {
    jclass exception = (*env)->FindClass(env, type);
    if (exception != NULL) {
        (*env)->ThrowNew(env, exception, message);
        (*env)->DeleteLocalRef(env, exception);
    }
}

static jbyteArray execute(JNIEnv *env, jbyteArray input, const char *binary, char *flag) {
    if (input == NULL) {
        failure(env, "java/lang/IllegalArgumentException", "null input");
        return NULL;
    }
    jsize count = (*env)->GetArrayLength(env, input);
    if (count < 1 || count > max_input) {
        failure(env, "java/lang/IllegalArgumentException", "input length");
        return NULL;
    }
    int in = -1, out = -1;
    unsigned char *bytes = malloc((size_t)count);
    jbyteArray result = NULL;
    if (bytes == NULL) {
        failure(env, "java/lang/OutOfMemoryError", "input buffer");
        return NULL;
    }
    (*env)->GetByteArrayRegion(env, input, 0, count, (jbyte *)bytes);
    if ((*env)->ExceptionCheck(env)) goto done;

    // MFD_CLOEXEC. The child receives these descriptors through stdin and stdout.
    in = (int)syscall(SYS_memfd_create, "fuma-request", 1U);
    out = (int)syscall(SYS_memfd_create, "fuma-response", 1U);
    if (in < 0 || out < 0 || !write_all(in, bytes, (size_t)count) ||
        lseek(in, 0, SEEK_SET) < 0 || !run_worker(binary, flag, in, out)) goto io_error;

    struct stat status;
    if (fstat(out, &status) != 0 || status.st_size <= 0 || status.st_size > max_output ||
        lseek(out, 0, SEEK_SET) < 0) goto io_error;
    unsigned char *response = realloc(bytes, (size_t)status.st_size);
    if (response == NULL) {
        failure(env, "java/lang/OutOfMemoryError", "response buffer");
        goto done;
    }
    bytes = response;
    for (size_t read_count = 0; read_count < (size_t)status.st_size;) {
        ssize_t n = read(out, bytes + read_count, (size_t)status.st_size - read_count);
        if (n < 0 && errno == EINTR) continue;
        if (n <= 0) goto io_error;
        read_count += (size_t)n;
    }
    result = (*env)->NewByteArray(env, (jsize)status.st_size);
    if (result != NULL) (*env)->SetByteArrayRegion(env, result, 0, (jsize)status.st_size, (jbyte *)bytes);
    goto done;

io_error:
    failure(env, "java/lang/IllegalStateException", "FUMA worker failed");
done:
    if (in >= 0) close(in);
    if (out >= 0) close(out);
    free(bytes);
    return result;
}

JNIEXPORT jbyteArray JNICALL Java_org_fum_fuma_NativeBridge_execute(
    JNIEnv *env, jclass owner, jbyteArray input
) {
    (void)owner;
    return execute(env, input, "libfuma_runtime.so", "--поток-нативных-вызовов");
}

JNIEXPORT jbyteArray JNICALL Java_org_fum_fuma_Probe_executeTranslated(
    JNIEnv *env, jclass owner, jbyteArray input
) {
    (void)owner;
    return execute(env, input, "libfuma_translated.so", NULL);
}
