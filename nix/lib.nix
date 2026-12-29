{ self, inputs, ... }:
let
  solarsystem =
    let
      inherit (inputs) systems;
      inherit (inputs.nixpkgs) lib;
    in
    {
      pkgsFor = lib.genAttrs (import systems) (
        system:
        import inputs.nixpkgs {
          inherit system;
          overlays = [ self.overlays.default ];
          config.allowUnfree = true;
        }
      );

      mkTrueOption = lib.mkOption {
        type = lib.types.bool;
        default = true;
      };

      mkStrong = lib.mkOverride 60;

      readHosts = type: lib.attrNames (builtins.readDir "${self}/hosts/${type}");
    };

  # Our lib on top of a given nixpkgs. nixosSystem builds a host from the
  # nixpkgs its lib came from.
  mkLib =
    nixpkgs:
    nixpkgs.lib.extend (
      _: _: {
        solarsystem = solarsystem // {
          inherit mkLib;
        };
        hm = inputs.home-manager.lib.hm;
      }
    );
in
{
  flake = _: {
    lib = mkLib inputs.nixpkgs;
  };
}
