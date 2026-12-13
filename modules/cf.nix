{
  flake.modules.homeManager.base =
    { pkgs, ... }:

    {
      home.packages = [ pkgs.cf ];

      home.sessionVariables.CF_SEND_TELEMETRY = "false";
    };
}
