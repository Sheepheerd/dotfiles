{ lib, ... }:
{
  solarsystem.modules = {
    general = lib.mkDefault true;
    packages = lib.mkDefault true;
    programs = lib.mkDefault true;
    direnv = lib.mkDefault true;
    eza = lib.mkDefault true;
    git = lib.mkDefault true;
    zsh = lib.mkDefault true;
    tmux = lib.mkDefault true;
  };
}
