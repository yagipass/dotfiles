set shell := ["bash", "-eu", "-o", "pipefail", "-c"]

home_config := env("HOME_CONFIG", "default")
darwin_config := env("DARWIN_CONFIG", "macos")
nixos_config := env("NIXOS_CONFIG", if os() != "linux" {
  ""
} else if `uname -r` =~ '(?i)microsoft|wsl' {
  "wsl"
} else if `uname -n` == "i7920" {
  "i7920"
} else {
  ""
})

host := if os() == "macos" {
  "macos"
} else if nixos_config != "" {
  "nixos"
} else {
  "unsupported"
}

# List available recipes.
default:
  @just --list

# Update platform-specific inputs and run validation.
update:
  @just update-{{host}}

# Update every input regardless of host (used by CI).
update-all: update-flake _update-node-packages _update-jmc _update-pnpm _update-gh-infra _update-jactionlint _update-redmine-cli _update-zabrze _update-ite8291r3-ctl _update-cccc _update-caddy fmt

# Update flake.lock only.
update-flake:
  nix flake update

# Update Nix-wrapped node packages.
update-node-packages: _update-node-packages fmt lint

# Update Nix-wrapped JDK Mission Control.
update-jmc: _update-jmc fmt lint

# Update Nix-wrapped pnpm.
update-pnpm: _update-pnpm fmt lint

# Update Nix-wrapped gh-infra.
update-gh-infra: _update-gh-infra fmt lint

# Update Nix-wrapped jactionlint.
update-jactionlint: _update-jactionlint fmt lint

# Update Nix-wrapped redmine-cli.
update-redmine-cli: _update-redmine-cli fmt lint

# Update Nix-wrapped zabrze.
update-zabrze: _update-zabrze fmt lint

# Update Nix-wrapped ite8291r3-ctl.
update-ite8291r3-ctl: _update-ite8291r3-ctl fmt lint

# Update Nix-wrapped cccc.
update-cccc: _update-cccc fmt lint

# Update the hash of Caddy with plugins for the locked nixpkgs.
update-caddy: _update-caddy fmt lint

[private]
update-macos: _update-node-packages update-flake _update-caddy fmt lint

[private]
update-nixos: update-flake fmt lint

[private]
update-unsupported: _unsupported

[private]
_unsupported:
  @echo "unsupported host: $(uname -n) ({{os()}}); set NIXOS_CONFIG to select a NixOS configuration by name" >&2
  @exit 1

[private]
[working-directory("packages/node")]
_update-node-packages:
  bun run update.ts

[private]
[working-directory("packages/jdk-mission-control")]
_update-jmc:
  bun run update.ts

[private]
[working-directory("packages/pnpm")]
_update-pnpm:
  bun run update.ts

[private]
_update-gh-infra:
  nix-update --flake gh-infra --use-github-releases --version-regex '^v([0-9.]+)$'

[private]
_update-jactionlint:
  nix-update --flake jactionlint --use-github-releases --version-regex '^v([0-9.]+)$'

[private]
_update-redmine-cli:
  nix-update --flake redmine-cli --use-github-releases --version-regex '^v([0-9.]+)$'

[private]
_update-zabrze:
  nix-update --flake zabrze --use-github-releases --version-regex '^v([0-9.]+)$'

[private]
_update-ite8291r3-ctl:
  nix-update --flake ite8291r3-ctl --version-regex '^v([0-9.]+)$'

[private]
_update-cccc:
  nix-update --flake cccc --use-github-releases --version-regex '^v([0-9.]+)$'

[private]
_update-caddy:
  nix-update --flake caddy --version skip --override-filename packages/caddy/package.nix

# Format the repository.
fmt:
  nix fmt

# Run flake checks.
lint:
  nix flake check

# Build platform-specific outputs.
build:
  @just build-{{host}}

[private]
build-macos: build-node-packages build-home build-darwin

[private]
build-nixos:
  nh os build . -H {{nixos_config}}

[private]
build-unsupported: _unsupported

# Build Home Manager activation package.
build-home:
  nh home build . -c {{home_config}}

# Build nix-darwin system.
build-darwin:
  nh darwin build . -H {{darwin_config}}

# Build Nix-wrapped node packages.
build-node-packages:
  nix build .#chrome-devtools-mcp

# Apply platform-specific system configuration.
switch:
  @just switch-{{host}}

[private]
switch-macos: switch-darwin switch-home

[private]
switch-nixos:
  nh os switch . -H {{nixos_config}}

[private]
switch-unsupported: _unsupported

# Apply Home Manager configuration.
switch-home:
  nh home switch . -c {{home_config}}

# Apply nix-darwin system configuration.
switch-darwin:
  nh darwin switch . -H {{darwin_config}}

# Render config files from 1Password and, on macOS, store the Caddy token in the System keychain.
secrets:
  #!/usr/bin/env bash
  set -euo pipefail
  umask 077
  config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
  tmp=""
  trap '[[ -n "$tmp" ]] && rm -f "$tmp"' EXIT
  render() {
    local template="templates/$1" target="$2"
    mkdir -p "$(dirname "$target")"
    tmp="$(mktemp "$target.XXXXXX")"
    op inject --in-file "$template" > "$tmp"
    chmod 0600 "$tmp"
    mv "$tmp" "$target"
    tmp=""
    echo "rendered $target"
  }
  render git-profiles.inc.tpl "$config_home/git/profiles.inc"
  render git-work.inc.tpl "$config_home/git/work.inc"
  render git-work-github.inc.tpl "$config_home/git/work-github.inc"
  render git-personal.inc.tpl "$config_home/git/personal.inc"
  render git-allowed-signers.tpl "$config_home/git/allowed_signers"
  render work.zsh.tpl "$config_home/zsh/work.zsh"
  render personal.zsh.tpl "$config_home/zsh/personal.zsh"
  render nix-access-tokens.conf.tpl "$config_home/nix/access-tokens.conf"
  render maven-settings.xml.tpl "$HOME/.m2/work-settings.xml"
  render mavenrc.tpl "$HOME/.mavenrc"
  render work.gradle.tpl "$HOME/.gradle/init.d/work.gradle"
  render oci-config.tpl "$HOME/.oci/config"
  render oci-readonly.pem.tpl "$HOME/.oci/oci-readonly.pem"
  if [[ "{{os()}}" == macos ]]; then
    op inject --in-file templates/caddy-keychain.tpl | sudo security -i
    echo "stored caddy-cloudflare in the System keychain"
  fi

# Delete old Nix generations and unused store paths.
gc:
  nh clean all --keep-one
