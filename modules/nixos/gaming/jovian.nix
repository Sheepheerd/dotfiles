#
# jovian.nix -- Gaming
#
{
  lib,
  inputs,
  ...
}:
let
  gameuser = "sheep";
in
{
  # Imported only by the gaming profile, so the jovian options exist only there
  imports = [ inputs.jovian.nixosModules.default ];

  config = {

    # These are all the unfree dependencies required by `jovian.steam.enable`
    nixpkgs.config.allowUnfreePredicate =
      pkg:
      builtins.elem (lib.getName pkg) [
        "steamdeck-hw-theme"
        "steam-jupiter-unwrapped"
        "steam"
      ];

    jovian = {
      steam = {
        user = gameuser;
        enable = true;
        autoStart = true;
        desktopSession = "hyprland";
      };
      hardware.has.amd.gpu = true;
    };

    services.xserver.enable = true;
  };
}
