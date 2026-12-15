{
  lib,
  ...
}:
let
  mainUser = "jude";
  sharedOptions = {
    inherit mainUser;
    isLaptop = false;
    isNixos = true;
    isLinux = true;
    isDedicatedGaming = false;
    profiles = {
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
    hostName = "nostalgia";
  };

  virtualisation.vmVariant = {
    boot.loader.grub.enable = false;
    fileSystems."/".device = lib.mkForce "/dev/vda";
  };

  solarsystem = lib.mkMerge [
    {
      hasBluetooth = true;
      modules.kodi = true;
      profiles = {
        minimal = true;
      };
    }
    sharedOptions
  ];
}
