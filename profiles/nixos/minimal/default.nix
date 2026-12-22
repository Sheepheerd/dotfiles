{ lib, ... }:
{
  solarsystem = {

    fonts.enable = lib.mkDefault true;
    modules = {
      home-manager = lib.mkDefault true;
      bootloader = lib.mkDefault true;
      packages = lib.mkDefault true;
      general = lib.mkDefault true;
      firewall = lib.mkDefault true;
      users = lib.mkDefault true;
      hardware = lib.mkDefault true;
      pipewire = lib.mkDefault true;
      udev = lib.mkDefault true;
      network = lib.mkDefault true;
      time = lib.mkDefault true;
      zsh = lib.mkDefault true;
      blueman = lib.mkDefault true;
      tailscale = lib.mkDefault true;
      gnome = lib.mkDefault true;
    };

  };
}
