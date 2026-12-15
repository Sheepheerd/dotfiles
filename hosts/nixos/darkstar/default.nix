{
  lib,
  ...
}:
let
  mainUser = "sheep";
  # primaryUser = config.solarsystem.mainUser;
  sharedOptions = {
    inherit mainUser;
    isLaptop = true;
    isNixos = true;
    isLinux = true;
    # sharescreen = "eDP-1";
    profiles = {
      minimal = true;
    };
  };
in
{

  imports = [
    ./hardware-configuration.nix
  ];
  boot.supportedFilesystems = [ "ntfs" ];
  # Never bump this: it is the release this host's stateful data follows, not
  # the NixOS version it runs. Per host, so one host's change can't move another.
  system.stateVersion = "26.05";

  networking = {
    hostName = "darkstar";
  };

  solarsystem = lib.mkMerge [
    {
      hasBluetooth = true;
      modules.youtube = true;
      modules.dolphin = true;
    }
    sharedOptions
  ];

  home-manager.users."${mainUser}" = {
    home.stateVersion = "26.05";
    solarsystem = lib.mkMerge [
      {
        # lowResolution = "1280x800";
        # highResolution = "1920x1080";
      }
      sharedOptions
    ];
  };
}
