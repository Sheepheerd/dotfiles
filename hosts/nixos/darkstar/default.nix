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
  };
in
{

  imports = [
    ./hardware-configuration.nix
    ../../../profiles/nixos/minimal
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
    imports = [ ../../../profiles/home/minimal ];
    home.stateVersion = "26.05";
    solarsystem = sharedOptions;
  };
}
