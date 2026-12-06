{ lib, stdenv }:

stdenv.mkDerivation {
  pname = "launchd-socket-exec";
  version = "0.1.0";
  __structuredAttrs = true;

  src = ./main.c;
  dontUnpack = true;

  buildPhase = ''
    runHook preBuild
    $CC -O2 -Wall -Wextra -o launchd-socket-exec $src
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 launchd-socket-exec $out/bin/launchd-socket-exec
    runHook postInstall
  '';

  meta = {
    description = "Pass launchd sockets to a program as fixed file descriptors";
    mainProgram = "launchd-socket-exec";
    platforms = lib.platforms.darwin;
  };
}
