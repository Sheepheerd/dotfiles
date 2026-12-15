{ lib, ... }:
{

  # . /home/sheep/.nix-profile/etc/profile.d/nix.sh
  solarsystem.modules = {
    packages = lib.mkDefault true;
    ssh = lib.mkDefault true;
    direnv = lib.mkDefault true;
    eza = lib.mkDefault true;
    programs = lib.mkDefault true;
    git = lib.mkDefault true;
    zsh = lib.mkDefault true;
    firefox = lib.mkDefault true;
    ghostty = lib.mkDefault true;
    tmux = lib.mkDefault true;
    # nixvim = lib.mkDefault true;
  };
}
