{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  aws-lc,
  bashInteractive,
  gitMinimal,
  nodejs,
  shellcheck,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "arbitre";
  version = "3.0.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "jdx";
    repo = "arbitre";
    tag = "v${finalAttrs.version}";
    hash = "sha256-TpCi0Od2W4hgYvJKS5Bbh4nOI8b4VYq8vy1EiKxNJUg=";
  };

  cargoHash = "sha256-8mOakZUp2DjlsTi8DaR+UqZZ3EousQkz2fCl4WtQ3Sg=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ aws-lc ];

  cargoBuildFlags = [
    "--package"
    "arbitre"
  ];
  cargoTestFlags = finalAttrs.cargoBuildFlags;

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    bashInteractive
    gitMinimal
    nodejs
    shellcheck
  ];

  preCheck = ''
    export NO_COLOR=1
  '';

  checkFlags = [
    "--skip=golden_transcripts"
    "--skip=own_workflows_plan_and_dry_run"
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    "--skip=failing_shellcheck_is_an_error"
    "--skip=the_temporary_file_is_private_and_the_mode_is_kept"
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Static checker for GitHub Actions workflow files";
    homepage = "https://github.com/jdx/arbitre";
    changelog = "https://github.com/jdx/arbitre/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "arbitre";
  };
})
