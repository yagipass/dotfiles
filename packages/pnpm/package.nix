{
  lib,
  stdenvNoCC,
  fetchurl,
  installShellFiles,
  makeWrapper,
  versionCheckHook,
}:

let
  assets = {
    aarch64-darwin = "darwin-arm64";
    x86_64-linux = "linux-x64-musl";
  };
  hashes = {
    darwin-arm64 = "sha256-Il6hPTCthR+ac+9xr7W5niNRbW7FO6U/F2bTcO8PPhw=";
    linux-x64-musl = "sha256-v/lF0FGx5++E/AdTRHd8u60cBWb5F0uOzrWd0qY7RjA=";
  };
  inherit (stdenvNoCC.hostPlatform) system;
  asset = assets.${system} or (throw "pnpm: unsupported system ${system}");
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "pnpm";
  version = "12.28.0";
  __structuredAttrs = true;

  src = fetchurl {
    url = "https://github.com/pnpm/pnpm/releases/download/v${finalAttrs.version}/pnpm-${asset}.tar.gz";
    hash = hashes.${asset};
  };

  sourceRoot = ".";

  nativeBuildInputs = [
    installShellFiles
    makeWrapper
  ];

  dontConfigure = true;
  dontBuild = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/libexec/pnpm" "$out/bin"
    cp -R pnpm dist "$out/libexec/pnpm/"
    ln -s "$out/libexec/pnpm/pnpm" "$out/bin/pnpm"
    makeWrapper "$out/bin/pnpm" "$out/bin/pnpx" --add-flag dlx
    ln -s pnpm "$out/bin/pn"
    ln -s pnpx "$out/bin/pnx"

    export HOME="$TMPDIR"
    for shell in bash fish zsh; do
      "$out/bin/pnpm" completion "$shell" > "pnpm.$shell"
    done
    installShellCompletion pnpm.{bash,fish,zsh}

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Fast, disk space efficient package manager for JavaScript";
    homepage = "https://pnpm.io/";
    changelog = "https://github.com/pnpm/pnpm/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = lib.attrNames assets;
    mainProgram = "pnpm";
  };
})
