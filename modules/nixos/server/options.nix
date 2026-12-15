{ lib, ... }:
let
  inherit (lib) mkOption types;
in
{
  # Host-specific facts the server modules share. Set them in the host
  # (hosts/nixos/<host>/default.nix), not in the modules.
  options.solarsystem.server = {
    domain = mkOption {
      type = types.str;
      example = "example.com";
      description = "Domain every service vhost lives under; one wildcard certificate covers it.";
    };
    tailnetIp = mkOption {
      type = types.str;
      example = "100.64.0.5";
      description = "This server's tailnet IPv4. Tailnet-only names resolve to it.";
    };
    lan = {
      interface = mkOption {
        type = types.str;
        example = "enp4s0";
        description = "Interface facing the home LAN.";
      };
      subnet = mkOption {
        type = types.str;
        example = "192.168.0.0/24";
        description = "Home LAN subnet, admitted to tailnet-only vhosts.";
      };
    };
  };
}
