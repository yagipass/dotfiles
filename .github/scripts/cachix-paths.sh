#!/usr/bin/env bash
set -euo pipefail

cache=$1
shift
system=$(nix eval --raw --impure --expr builtins.currentSystem)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

for configs in darwinConfigurations homeConfigurations nixosConfigurations; do
  nix eval --json ".#$configs" --apply 'configs: builtins.concatMap (c: c.config.nixpkgs.config.allowUnfreePackages or [ ]) (builtins.attrValues configs)'
done | jq -rs 'add | unique | .[]' >"$tmp/unfree"
if [ ! -s "$tmp/unfree" ]; then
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

awk '
  NR == FNR { unfree[$0] = 1; next }
  {
    name = substr($0, 45)
    for (u in unfree) {
      if (index(name "-", u "-") == 1) {
        print
        break
      }
    }
  }
' "$tmp/unfree" "$tmp/candidates" >"$tmp/unfree-paths"

cp "$tmp/unfree-paths" "$tmp/blocked"
substituters=$(nix config show substituters)
for store in $substituters; do
  case $store in
  https://cache.nixos.org* | "https://$cache.cachix.org"*) continue ;;
  esac
  served_by "$store" "$tmp/candidates" "$tmp/served"
  cat "$tmp/served" >>"$tmp/blocked"
done
sort -u "$tmp/blocked" -o "$tmp/blocked"

xargs -r nix-store --query --referrers-closure <"$tmp/blocked" | sort -u >"$tmp/excluded"
comm -23 "$tmp/candidates" "$tmp/excluded" >"$tmp/selected"

xargs -r nix path-info --recursive <"$tmp/selected" | sort -u >"$tmp/selected-closure"
comm -12 "$tmp/selected-closure" "$tmp/blocked" >"$tmp/leaked"
if [ -s "$tmp/leaked" ]; then
  echo "cachix-paths: the closure of the selected paths contains blocked paths:" >&2
  cat "$tmp/leaked" >&2
  exit 1
fi

echo "cachix-paths: $(wc -l <"$tmp/unfree-paths") unfree, $(wc -l <"$tmp/selected") selected of $(wc -l <"$tmp/candidates") candidates" >&2
cat "$tmp/selected"
