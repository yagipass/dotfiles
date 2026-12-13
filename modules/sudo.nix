{
  flake.modules.darwin.macos.security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };
}
