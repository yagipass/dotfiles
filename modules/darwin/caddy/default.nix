{
  config,
  lib,
  pkgs,
  ...
}:

let
  caddy = pkgs.callPackage ../../../packages/caddy/package.nix { };
  socketExec = pkgs.callPackage ../../../packages/launchd-socket-exec/package.nix { };
  label = config.launchd.daemons.caddy.serviceConfig.Label;
  user = "_caddy";
  inherit (config.users.users.${user}) home;
  tokenFile = "${home}/cloudflare-token";
in
{
  users = {
    users.${user} = {
      uid = 536;
      gid = config.users.groups.${user}.gid;
      home = "/var/lib/caddy";
      createHome = true;
      shell = "/usr/bin/false";
      description = "System user for Caddy";
    };
    groups.${user} = {
      gid = 536;
      description = "System group for Caddy";
    };
    knownUsers = [ user ];
    knownGroups = [ user ];
  };

  # Only root may bind a port below 1024 on 127.0.0.1, so launchd opens the
  # sockets and Caddy, running as _caddy, receives them as fd 3 and fd 4.
  launchd.daemons.caddy = {
    script = ''
      set -eu
      if ! CF_API_TOKEN=$(/bin/cat ${tokenFile}); then
        echo "${tokenFile} is missing (run just secrets); not starting Caddy" >&2
        exit 0
      fi
      export CF_API_TOKEN
      exec ${lib.getExe socketExec} https h3 -- ${lib.getExe caddy} run --adapter caddyfile --config ${./Caddyfile}
    '';
    environment.HOME = home;
    serviceConfig = {
      UserName = user;
      GroupName = user;
      RunAtLoad = true;
      KeepAlive.SuccessfulExit = false;
      Sockets = {
        https = {
          SockNodeName = "127.0.0.1";
          SockServiceName = "443";
        };
        h3 = {
          SockNodeName = "127.0.0.1";
          SockServiceName = "443";
          SockType = "dgram";
        };
      };
    };
  };

  system.activationScripts.postActivation.text = ''
    /bin/launchctl kickstart -k system/${label} || echo "warning: failed to kickstart ${label}" >&2
  '';
}
