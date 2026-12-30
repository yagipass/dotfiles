{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "gh-infra";
  version = "0.27.1";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "babarot";
    repo = "gh-infra";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kbIX/Obo69zRQ4X42opOT7N/u2E1V5pne7PVYHMBGNc=";
  };

  vendorHash = "sha256-A1hMHgnm37IVq1oCJZsf1/mvJLCSe43qFiWMcWN1+Ps=";

  ldflags = [
    "-s"
    "-w"
    "-X=main.version=v${finalAttrs.version}"
    "-X=main.revision=${finalAttrs.src.rev}"
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Declarative GitHub infrastructure management via YAML";
    homepage = "https://github.com/babarot/gh-infra";
    changelog = "https://github.com/babarot/gh-infra/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "gh-infra";
  };
})
