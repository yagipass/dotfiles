{
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "zabrze";
  version = "0.7.4";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Ryooooooga";
    repo = "zabrze";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Kf+erEMQvne3FfN00rWEp/CbSx+skyT3oCAr+JzGbZ8=";
  };

  cargoHash = "sha256-8R8tNmLZ0J/27W8DivFyPhDg0ZUguAFgtCtOszj1NOs=";

  cargoTestFlags = [ "--bins" ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Zsh abbreviation expansion plugin";
    homepage = "https://github.com/Ryooooooga/zabrze";
    changelog = "https://github.com/Ryooooooga/zabrze/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    mainProgram = "zabrze";
  };
})
