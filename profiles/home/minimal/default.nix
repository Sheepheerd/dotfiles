{ lib, ... }:
{
  config = {
    solarsystem.modules = {
      general = lib.mkDefault true;
      # ssh = lib.mkDefault true;
      # desktop = lib.mkDefault true;
      # env = lib.mkDefault true;
      eza = lib.mkDefault true;
      # git = lib.mkDefault true;
      programs = lib.mkDefault true;
      firefox = lib.mkDefault true;
      gnome-keyring = lib.mkDefault true;
      ghostty = lib.mkDefault true;

      zsh = lib.mkDefault true;
      tmux = lib.mkDefault true;
      # nixvim = lib.mkDefault true;
    };
  };

}
