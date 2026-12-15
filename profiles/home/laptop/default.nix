{ lib, ... }:
{

  # . /home/sheep/.nix-profile/etc/profile.d/nix.sh
  solarsystem.modules = {
    vesktop = lib.mkDefault true;
  };
}
