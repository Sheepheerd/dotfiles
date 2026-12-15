{
  lib,
  pkgs,
  minimal,
  ...
}:
let
  mainUser = "sheep";
  # primaryUser = config.solarsystem.mainUser;
  sharedOptions = {
    inherit mainUser;
    isLaptop = false;
    noSleep = true;
    noAutoLock = true;
    noScreenOff = true;
    isNixos = true;
    isLinux = true;
    modules.kdeconnect = true;
    # sharescreen = "eDP-1";
    profiles = {
      reduced = lib.mkIf (!minimal) true;
      minimal = lib.mkIf minimal true;
    };
  };
in
{

  imports = [
    ./hardware-configuration.nix

  ];
  boot.supportedFilesystems = [ "ntfs" ];
  # The clocksource watchdog misfires during early boot on this board and drops
  # to hpet on some boots, which tanks game performance. The 5700G's TSC is fine.
  boot.kernelParams = [ "tsc=reliable" ];
  # The default dirty_ratio lets ~6G of writes queue up in RAM, which then stalls
  # everything while it flushes to the games HDD. Cap it so writeback starts early.
  boot.kernel.sysctl = {
    "vm.dirty_bytes" = 268435456; # 256M
    "vm.dirty_background_bytes" = 67108864; # 64M
  };
  # Never bump this: it is the release this host's stateful data follows, not
  # the NixOS version it runs. Per host, so one host's change can't move another.
  system.stateVersion = "26.05";

  networking = {
    hostName = "deathstar";
    interfaces.eno1.wakeOnLan.enable = true;
  };
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
    dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
    localNetworkGameTransfers.openFirewall = true; # Open ports in the firewall for Steam Local Network Game Transfers
    extraCompatPackages = [
      # Pinned ahead of nixpkgs' proton-ge-bin
      (pkgs.proton-ge-bin.overrideAttrs (_: rec {
        version = "GE-Proton11-11";
        steamDisplayName = version;
        toolName = "${version}-x86_64";
        src = pkgs.fetchzip {
          url = "https://github.com/GloriousEggroll/proton-ge-custom/releases/download/${version}/${toolName}.tar.gz";
          hash = "sha256-3tVgf83IkteFtVo/bHd4yG1xCtPeuW8FXaTrHOLjvKQ=";
        };
      }))
    ];
  };
  programs.gamemode.enable = true;

  # Gaming mouse configuration: ratbagd (libratbag) daemon + Piper GUI
  services.ratbagd.enable = true;
  environment.systemPackages = [ pkgs.piper ];

  solarsystem = lib.mkMerge [
    {
      # firewall = lib.mkForce true;
      # wallpaper = self + /files/wallpaper/lenovowp.png;
      hasBluetooth = true;
      # rootDisk = "/dev/nvme0n1";
      modules.youtube = true;
      modules.minecraft = true;
      modules.dolphin = true;
      modules.zram = true;
      # modules.winboat = true;
      # FIX
      profiles = {
        # btrfs = true;
      };
    }
    sharedOptions
  ];

  home-manager.users."${mainUser}" = {
    home.stateVersion = "26.05";
    solarsystem = lib.mkMerge [
      {
        # lowResolution = "1280x800";
        # highResolution = "1920x1080";
        profiles = {
          nixvim = true;
        };
      }
      sharedOptions
    ];
  };
}
