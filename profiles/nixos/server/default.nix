{ lib, pkgs, ... }:
{
  # LTS kernel: the server should take kernel changes only with a point
  # release, not every mainline bump (desktops use linuxPackages_latest)
  boot.kernelPackages = pkgs.linuxPackages;

  # Prebuilt binaries (editor remote servers and the like) still run
  programs.nix-ld.enable = true;

  # No desktop modules here (network = NetworkManager, gnome-keyring,
  # networkDevices = CUPS/SANE/avahi, programs = thunar/gvfs): the host sets
  # a static address with networking.interfaces instead.
  solarsystem.modules = {
    bootloader = lib.mkDefault true;
    packages = lib.mkDefault true;
    general = lib.mkDefault true;
    home-manager = lib.mkDefault true;
    users = lib.mkDefault true;
    hardware = lib.mkDefault true;
    time = lib.mkDefault true;
    zsh = lib.mkDefault true;
    tailscaleServer = lib.mkDefault true;
    headscaleServer = lib.mkDefault true;
    server = {
      ssh = lib.mkDefault true;
      nginx = lib.mkDefault true;
      blocky = lib.mkDefault true;
      firefly-iii = lib.mkDefault true;
      sure = lib.mkDefault true;
      bank-bridge = lib.mkDefault true;
      lubelogger = lib.mkDefault true;
      traccar = lib.mkDefault true;
      homepage = lib.mkDefault true;
      immich = lib.mkDefault true;
      paperless = lib.mkDefault true;
      jellyfin = lib.mkDefault true;
      radicale = lib.mkDefault true;
      nextcloud = lib.mkDefault true;
      calibre = lib.mkDefault true;
      navidrome = lib.mkDefault true;
      koel = lib.mkDefault true;
      futo-notes = lib.mkDefault true;
      romm = lib.mkDefault true;
      vaultwarden = lib.mkDefault true;
      headplane = lib.mkDefault true;
    };
    filesystems = lib.mkDefault true;
    ageServer = lib.mkDefault true;
  };
}
