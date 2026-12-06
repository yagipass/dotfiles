# launchd-socket-exec

Lets `modules/darwin/caddy` run Caddy as an unprivileged user. macOS only lets root bind a port below 1024 on a specific address such as `127.0.0.1`, so launchd opens the sockets listed in the job's `Sockets` and this program hands them to Caddy.

```sh
launchd-socket-exec https h3 -- caddy run ...
```

It checks in with `launch_activate_socket(3)` for each name, places the descriptor of the Nth name at fd `3 + N`, and execs the command. Caddy then listens on them with `bind fd/3` and `bind fdgram/4`. Each name must have exactly one descriptor.

Only macOS can build it, and only `checks.aarch64-darwin` builds it.
