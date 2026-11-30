{
  config,
  lib,
  globals,
  ...
}:
let
  inherit (config.solarsystem) mainUser;
in
{
  options.solarsystem = {
    isLaptop = lib.mkEnableOption "laptop host";
    noSleep = lib.mkEnableOption "host never suspends or hibernates";
    noAutoLock = lib.mkEnableOption "host never locks on idle, only when locked manually";
    noScreenOff = lib.mkEnableOption "host never dims or blanks its screens on idle";
    isNixos = lib.mkEnableOption "nixos host";
    isPublic = lib.mkEnableOption "is a public machine (no secrets)";
    isDarwin = lib.mkEnableOption "darwin host";
    isLinux = lib.mkEnableOption "whether this is a linux machine";
    isDedicatedGaming = lib.mkEnableOption "whether this is a pure gaming machine";
    isBtrfs = lib.mkEnableOption "use btrfs filesystem";
    mainUser = lib.mkOption {
      type = lib.types.str;
      default = if (!config.solarsystem.minimal) then globals.user.name else "sheep";
    };
    homeDir = lib.mkOption {
      type = lib.types.str;
      default = "/home/sheep";
    };
    xdgDir = lib.mkOption {
      type = lib.types.str;
      default = "/run/user/1000";
    };
    sopsFile = lib.mkOption {
      type = lib.types.str;
      default = "${config.solarsystem.flakePath}/secrets/nixos/secrets.yaml";
    };

    flakePath = lib.mkOption {
      type = lib.types.str;
      default = "/home/${mainUser}/.dotfiles/";
    };
    # wallpaper = lib.mkOption {
    #   type = lib.types.path;
    #   default = "${self}/files/wallpaper/lenovowp.png";
    # };
    sharescreen = lib.mkOption {
      type = lib.types.str;
      default = "";
    };
    lowResolution = lib.mkOption {
      type = lib.types.str;
      default = "";
    };
    highResolution = lib.mkOption {
      type = lib.types.str;
      default = "";
    };

  };
}
