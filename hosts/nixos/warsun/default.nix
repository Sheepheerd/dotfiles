{
  lib,
  ...
}:
let
  mainUser = "sheep";
  sharedOptions = {
    inherit mainUser;
    isLaptop = false;
    isNixos = true;
    isLinux = true;
    isDedicatedGaming = true;
    profiles = {
      gaming = true;
    };
  };
in
{

  imports = [
    ./hardware-configuration.nix
  ];

  # Never bump this: it is the release this host's stateful data follows, not
  # the NixOS version it runs. Per host, so one host's change can't move another.
  system.stateVersion = "26.05";

  networking = {
    hostName = "warsun";
    interfaces.eno1.wakeOnLan.enable = true;
  };

  solarsystem = lib.mkMerge [
    {
      hasBluetooth = true;
      # FIX
      profiles = {
        # btrfs = true;
      };
    }
    sharedOptions
  ];

  home-manager.users."${mainUser}" = {
    home.stateVersion = "25.11";
    solarsystem = lib.mkMerge [
      {
        profiles = {
          nixvim = true;
        };
      }
      sharedOptions
    ];
  };
}
