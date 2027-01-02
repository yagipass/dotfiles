{
  lib,
  rustPlatform,
  fetchFromGitHub,
  gitMinimal,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cccc";
  version = "1.13.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "moznion";
    repo = "cccc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-WtW5rV+rV7N6svDj4zD+tFHPL8xBHsK6sRYB7AMP+M0=";
  };

  cargoHash = "sha256-7uNYNuEXISprcLh6YieXpEwk6feFRdq0XkA8zTXFZzI=";

  nativeBuildInputs = [ rustPlatform.bindgenHook ];

  cargoBuildFlags = [
    "--package"
    "cccc-cli"
    "--ignore-rust-version"
  ];
  cargoTestFlags = finalAttrs.cargoBuildFlags;

  nativeCheckInputs = [ gitMinimal ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Cognitive and cyclomatic complexity measurement tool";
    homepage = "https://github.com/moznion/cccc";
    changelog = "https://github.com/moznion/cccc/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "cccc";
  };
})
