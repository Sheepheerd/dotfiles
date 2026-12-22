# Every NixOS host imports this. Modules here declare `solarsystem.*` options
# and do nothing until a profile or host turns them on.
#
# A module that imports a flake input's NixOS module (stylix, jovian,
# apple-silicon) is not listed here: it would add that input's options and
# defaults to every host. The profile or host that needs it imports it instead
# (profiles/nixos/{gaming,reduced}, hosts/nixos/novastar -> ./m1).
{
  imports = [
    ./client
    ./common
    ./gaming
    ./media
    ./server
  ];
}
