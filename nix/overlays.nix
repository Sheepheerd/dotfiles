{ inputs, ... }:

{
  flake =
    { ... }:
    let
      inherit (inputs.nixpkgs-stable.lib) composeManyExtensions;

      nixpkgs-stable = final: _: {
        stable = import inputs.nixpkgs-stable {
          inherit (final) system;
          config.allowUnfree = true;
        };
      };
    in
    {
      overlays.default = composeManyExtensions [
        nixpkgs-stable
        inputs.nixgl.overlay
        inputs.artcraft.overlays.default
      ];
    };
}
