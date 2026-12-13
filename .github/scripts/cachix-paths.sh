#!/usr/bin/env bash
set -euo pipefail

cache=$1
shift
system=$(nix eval --raw --impure --expr builtins.currentSystem)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

unfree=$(
  for configs in darwinConfigurations homeConfigurations nixosConfigurations; do
    nix eval --json ".#$configs" --apply 'configs: builtins.concatMap (c: c.config.nixpkgs.config.allowUnfreePackages or [ ]) (builtins.attrValues configs)' || exit 1
  done | jq -rs 'add | unique | join("|")'
)
if [ -z "$unfree" ]; then
  echo "cachix-paths: no unfree names found; refusing to push without the unfree filter" >&2
  exit 1
fi

if [ "$#" -gt 0 ]; then
  printf '%s\n' "$@" >"$tmp/installables"
else
  nix eval --json ".#checks.$system" --apply builtins.attrNames |
    jq -r --arg system "$system" '.[] | ".#checks.\($system).\(.)"' >"$tmp/installables"
fi

xargs nix build --no-link --print-out-paths <"$tmp/installables" |
  xargs nix path-info --recursive | sort -u >"$tmp/closure"

served_by() {
  xargs -r nix-store --store "$1" --check-validity --print-invalid <"$2" |
    sort -u >"$tmp/invalid"
  comm -23 "$2" "$tmp/invalid" >"$3"
}

served_by https://cache.nixos.org "$tmp/closure" "$tmp/upstream"
comm -23 "$tmp/closure" "$tmp/upstream" >"$tmp/candidates"

grep -E "^/nix/store/[a-z0-9]{32}-($unfree)-" "$tmp/candidates" >"$tmp/blocked" || true
for store in $(nix config show substituters); do
  case $store in
  https://cache.nixos.org* | "https://$cache.cachix.org"*) continue ;;
  esac
  served_by "$store" "$tmp/candidates" "$tmp/served"
  cat "$tmp/served" >>"$tmp/blocked"
done

xargs -r nix-store --query --referrers-closure <"$tmp/blocked" | sort -u >"$tmp/excluded"
comm -23 "$tmp/candidates" "$tmp/excluded"
