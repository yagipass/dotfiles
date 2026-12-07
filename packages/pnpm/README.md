# pnpm package

Wraps the official [pnpm](https://github.com/pnpm/pnpm) release binaries: `darwin-arm64` on macOS and the static `linux-x64-musl` build on NixOS-WSL. `programs.pnpm.package` uses it instead of `pkgs.pnpm`, which is stuck at an old version while [NixOS/nixpkgs#569968](https://github.com/NixOS/nixpkgs/pull/569968) is open. nixpkgs already has `pkgs.pnpm`, so this package is not listed in `.github/workflows/watch-nixpkgs.yml`. Once `pkgs.pnpm` catches up, delete this directory and drop the `package` override.

## Updating the version

```sh
bun run update.ts
bun run update.ts --force
```

`update.ts` takes the latest GitHub release of pnpm/pnpm, prefetches `pnpm-<asset>.tar.gz` for every asset in the `hashes` block of `package.nix`, and rewrites `version` and those hashes. `--force` re-fetches even when the version is unchanged or older.

The script does not format or build. Run `just update-pnpm` from the repository root, or `nix fmt` and `nix flake check` afterwards.

### Constraints of update.ts

`update.ts` parses `package.nix` with regular expressions instead of evaluating it. It breaks if any of the following no longer hold.

- `package.nix` is nixfmt-formatted. `version` is a single-line string literal that appears exactly once.
- `hashes` is a block indented by 2 spaces whose entries are indented by 4 spaces, one `<asset> = "<hash>";` per line. Each asset name appears exactly once in the file as an attribute.
- Every asset in `hashes` is published as `pnpm-<asset>.tar.gz` in the release.
