{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "gh-infra";
  version = "0.26.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "babarot";
    repo = "gh-infra";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6jm1a+F0c3rQvL9GJyqTmEJb8itJ8S8UqPZQmxaTl/Y=";
  };

  vendorHash = "sha256-M/YD9D4kRcoio8Dn3eGKtzknhhkvnwmgvEqOHrRSxRU=";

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
