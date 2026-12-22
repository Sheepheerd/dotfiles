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
  };
in
{

  imports = [
    ./hardware-configuration.nix
    ../../../profiles/nixos/gaming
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
    }
    sharedOptions
  ];

  home-manager.users."${mainUser}" = {
    imports = [
      ../../../profiles/home/gaming
      ../../../profiles/home/nixvim
    ];
    home.stateVersion = "25.11";
    solarsystem = sharedOptions;
  };
}
