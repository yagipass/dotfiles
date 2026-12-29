{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "gh-infra";
  version = "0.26.1";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "babarot";
    repo = "gh-infra";
    tag = "v${finalAttrs.version}";
    hash = "sha256-LvnWFgrkxVNZWIyadyVuBYx8r4M9Lj1N1r754JfEBpc=";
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
