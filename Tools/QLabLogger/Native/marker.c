// One nonblocking local datagram. No interpreter or database access.
#include <errno.h>
#include <stdio.h>
#include <fcntl.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <unistd.h>

static int unavailable(void) {
    if (errno != ENOENT && errno != ECONNREFUSED) return 1;
    puts("OFF");
    return 0;
}

int main(int argc, char **argv) {
    if (argc != 3) return 2;
    if (chdir(argv[1]) < 0) return unavailable();
    int fd = socket(AF_UNIX, SOCK_DGRAM, 0);
    if (fd < 0 || fcntl(fd, F_SETFL, O_NONBLOCK) < 0) return 1;
    struct sockaddr_un address = {.sun_family = AF_UNIX, .sun_path = "in"};
    if (sendto(fd, argv[2], strlen(argv[2]), 0,
               (struct sockaddr *)&address, sizeof address) >= 0) return 0;
    // Stop raced the cue, or a previous recorder crashed.
    return unavailable();
}
