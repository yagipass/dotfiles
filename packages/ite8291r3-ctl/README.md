# ite8291r3-ctl package

Builds [ite8291r3-ctl](https://github.com/pobrn/ite8291r3-ctl) from source. It turns off the keyboard backlight of the i7920 host. Once nixpkgs ships it, delete this directory and use `pkgs.ite8291r3-ctl`.

## Updating the version

```sh
just update-ite8291r3-ctl
```

This runs `nix-update` on the `ite8291r3-ctl` flake package, which rewrites `version` and `hash` in `package.nix` to the latest tag, then formats and runs `nix flake check`. Upstream publishes tags without GitHub releases, so the update follows tags.
