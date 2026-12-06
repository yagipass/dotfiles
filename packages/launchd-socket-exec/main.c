// Check in with launchd for the named sockets of the calling job, place the
// descriptors of the Nth name at fd 3 + N, and exec the given command.
//
// Usage: launchd-socket-exec NAME... -- COMMAND [ARG...]

#include <errno.h>
#include <fcntl.h>
#include <launch.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#define FIRST_FD 3
#define SCRATCH_FD 64

__attribute__((noreturn)) static void die(const char *what, int err) {
  fprintf(stderr, "launchd-socket-exec: %s: %s\n", what, strerror(err));
  exit(1);
}

int main(int argc, char **argv) {
  int sep = 1;
  while (sep < argc && strcmp(argv[sep], "--") != 0) {
    sep++;
  }
  int count = sep - 1;
  if (count < 1 || sep + 1 >= argc || count > SCRATCH_FD - FIRST_FD) {
    fprintf(stderr, "usage: launchd-socket-exec NAME... -- COMMAND [ARG...]\n");
    return 2;
  }

  int scratch[SCRATCH_FD - FIRST_FD];
  for (int i = 0; i < count; i++) {
    const char *name = argv[1 + i];
    int *fds = NULL;
    size_t cnt = 0;
    int err = launch_activate_socket(name, &fds, &cnt);
    if (err != 0) {
      die(name, err);
    }
    if (cnt != 1) {
      fprintf(stderr, "launchd-socket-exec: %s: expected 1 descriptor, got %zu\n", name, cnt);
      return 1;
    }
    // Move every descriptor out of the target range first, so that placing
    // one cannot overwrite another that launchd handed out at a target fd.
    scratch[i] = fcntl(fds[0], F_DUPFD_CLOEXEC, SCRATCH_FD);
    if (scratch[i] < 0) {
      die("fcntl", errno);
    }
    close(fds[0]);
    free(fds);
  }

  for (int i = 0; i < count; i++) {
    int target = FIRST_FD + i;
    // dup2 clears FD_CLOEXEC on the new descriptor, so it survives exec.
    if (dup2(scratch[i], target) < 0) {
      die("dup2", errno);
    }
    close(scratch[i]);
  }

  execvp(argv[sep + 1], &argv[sep + 1]);
  die(argv[sep + 1], errno);
}
