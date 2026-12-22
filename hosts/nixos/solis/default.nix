{
  lib,
  pkgs,
  inputs,
  ...
}:
let
  mainUser = "sheep";
  # Set on both the NixOS and the home-manager side
  sharedOptions = {
    inherit mainUser;
    isLaptop = false;
    isNixos = true;
    isLinux = true;
  };
in
{
  imports = [
    ./hardware-configuration.nix
    ../../../profiles/nixos/server
  ];

  # Never bump this: it is the release this host's stateful data follows, not
  # the NixOS version it runs. Per host, so one host's change can't move another.
  system.stateVersion = "26.05";

  environment.systemPackages = [
    inputs.claude-code.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  # Data disks must not hold up boot: with a dead disk solis should still come
  # up with SSH. Services that keep data on them set RequiresMountsFor, so
  # they stay down instead of writing into the empty mountpoint on /.
  fileSystems."/mnt/one-t-ssd".options = [ "nofail" ];
  fileSystems."/mnt/two-t-hdd".options = [ "nofail" ];

  networking = {
    hostName = "solis";
    # Static address below; without this dhcpcd would run on every other
    # interface (docker bridges), since hardware-configuration defaults it on
    useDHCP = false;
    # no public IPv6 exposure; the tailnet works over its 100.64.0.0/10 addresses
    enableIPv6 = false;
    defaultGateway = "192.168.0.1";
    # blocky on :53 (plain resolv.conf has no port syntax)
    nameservers = [ "127.0.0.1" ];
    interfaces.enp4s0 = {
      useDHCP = false;
      ipv4.addresses = [
        {
          address = "192.168.0.10";
          prefixLength = 24;
        }
      ];
    };
  };

  solarsystem = lib.mkMerge [
    sharedOptions
    {
      hasBluetooth = false;

      server = {
        domain = "heerd.dev";
        # headscale gives solis this address; tailnet-only names resolve to it
        tailnetIp = "100.64.0.5";
        lan = {
          interface = "enp4s0";
          subnet = "192.168.0.0/24";
        };
      };
    }
  ];

  home-manager.users.${mainUser} = {
    imports = [
      ../../../profiles/home/server
      ../../../profiles/home/nixvim
    ];
    home.stateVersion = "25.11";
    solarsystem = sharedOptions;
  };
}
