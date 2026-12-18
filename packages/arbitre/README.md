# arbitre package

Builds [arbitre](https://github.com/jdx/arbitre), the renamed v3 of jactionlint, from source. Once nixpkgs ships it, delete this directory and use `pkgs.arbitre`.

The package uses only the linter, so these upstream tests do not run:

- `golden_transcripts` and the other tests of `arbitre run` that execute workflow steps. They need a writable home directory and a sandbox of their own, which cannot start inside a Nix build on macOS. All but `golden_transcripts` skip themselves.
- `own_workflows_plan_and_dry_run` downloads a reusable workflow from GitHub.
- `failing_shellcheck_is_an_error` needs `false` in `/bin` or `/usr/bin`, which the Nix sandbox on Linux lacks. It still runs on macOS.
- `the_temporary_file_is_private_and_the_mode_is_kept` sets a setuid bit, which Nix forbids in Linux builds. It still runs on macOS.

## Updating the version

```sh
just update-arbitre
```

This runs `nix-update` on the `arbitre` flake package, which rewrites `version`, `hash`, and `cargoHash` in `package.nix` to the latest stable GitHub release, then formats and runs `nix flake check`.
