{
  lib,
  config,
  pkgs,
  ...
}:

let
  cfg = config.solarsystem.modules;
in
{
  options.solarsystem.modules = {
    programs = lib.mkEnableOption "Enable small program modules config";
  };

  config = lib.mkIf cfg.programs {
    services.gvfs.enable = true; # Mount, trash, and other functionalities
    # Home Manager's dconf step starts gvfs before login, when there is no
    # XDG_RUNTIME_DIR. It then mounts on ~/.gvfs and crashes, leaving a dead mount
    # ("Transport endpoint is not connected") in the home directory.
    systemd.services."home-manager-${config.solarsystem.mainUser}" =
      lib.mkIf (config.solarsystem.modules.home-manager && config.solarsystem.withHomeManager)
        {
          environment.GVFS_DISABLE_FUSE = "1";
        };
    services.tumbler.enable = true; # Thumbnail support for images

    environment.systemPackages = with pkgs; [
      thunar-archive-plugin
      thunar-volman
    ];
    programs = {
      thunar.enable = true;
      dconf.enable = true;
      nix-ld.enable = true;
    };

  };
}
