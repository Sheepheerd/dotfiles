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
in
{
  flake = _: {
    lib = inputs.nixpkgs.lib.extend (
      _: _: {
        solarsystem = solarsystem;
        hm = inputs.home-manager.lib.hm;
      }
    );
  };
}
