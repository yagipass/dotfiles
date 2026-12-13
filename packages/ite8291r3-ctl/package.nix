{
  lib,
  python3Packages,
  fetchFromGitHub,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "ite8291r3-ctl";
  version = "0.4";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pobrn";
    repo = "ite8291r3-ctl";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/MVDzl6aANYink3+UZMf0v92u7r9YAlhklgzCAchPdI=";
  };

  build-system = [ python3Packages.setuptools ];

  dependencies = [ python3Packages.pyusb ];

  pythonImportsCheck = [ "ite8291r3_ctl.ite8291r3" ];

  meta = {
    description = "Driver and control utility for ITE 8291 (rev 0.03) keyboard backlight controllers";
    homepage = "https://github.com/pobrn/ite8291r3-ctl";
    license = lib.licenses.gpl2Only;
    mainProgram = "ite8291r3-ctl";
  };
})
