{
  description = "Stable and unstable docview packages for Nix";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    docview-src = {
      url = "github:ahaan-shah/docview/main";
      flake = false;
    };
  };

  outputs =
    { nixpkgs, docview-src, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      overlay =
        final: _:
        import ./packages.nix {
          pkgs = final;
          inherit docview-src systems;
        };
    in
    {
      overlays.default = overlay;

      packages = nixpkgs.lib.genAttrs systems (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [ overlay ];
          };
        in
        {
          inherit (pkgs) docview docview-unstable;
          default = pkgs.docview;
        }
      );
    };
}
