# docview for Nix

This flake packages [docview](https://github.com/ahaan-shah/docview) for
`x86_64-linux` and `aarch64-linux`.

- `docview` installs the latest stable release and is the default package.
- `docview-unstable` builds from the pinned commit on upstream's `main` branch.

Both packages provide the `docview` command and the same desktop entry. Choose
one per profile.

```sh
nix run github:JakeHPark/nix-docview -- path/to/document.pdf
nix run github:JakeHPark/nix-docview#docview-unstable
```

## Nixpkgs overlay

Add this input to your flake:

```nix
inputs.nix-docview = {
  url = "github:JakeHPark/nix-docview";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

In a NixOS module with `inputs` and `pkgs` in scope:

```nix
{
  nixpkgs.overlays = [ inputs.nix-docview.overlays.default ];
  environment.systemPackages = [ pkgs.docview ];
}
```

Use `pkgs.docview-unstable` to track upstream `main`.

## Updates

GitHub Actions checks for a new release and a new commit on `main` every
30 minutes. It updates `release.json` and `flake.lock` as either channel
changes. The workflow also supports manual dispatch.

## License

The flake and update tooling are licensed under the [MIT License](LICENSE).
docview and its dependencies are covered by their upstream licenses.
