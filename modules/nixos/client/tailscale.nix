{ config, lib, ... }:
let
  cfg = config.solarsystem;
in
{
  options.solarsystem = {
    modules.tailscale = lib.mkEnableOption "Tailscale";
    tailscale.trustInterface = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Treat tailscale0 as trusted, opening every port to every tailnet
        device. Fine on a desktop; a server should open ports explicitly.
      '';
    };
  };

  config = lib.mkIf cfg.modules.tailscale {
    services.tailscale.enable = true;

    networking = {
      nftables.enable = true;
      firewall = {
        enable = true;
        trustedInterfaces = lib.mkIf cfg.tailscale.trustInterface [ "tailscale0" ];
        allowedUDPPorts = [ config.services.tailscale.port ];
        # Strict reverse path filtering breaks Tailscale exit node use and some subnet routing setups.
        checkReversePath = "loose";
      };
    };
    systemd.services.tailscaled.serviceConfig.Environment = [
      "TS_DEBUG_FIREWALL_MODE=nftables"
    ];
    systemd.network.wait-online.enable = false;
    boot.initrd.systemd.network.wait-online.enable = false;
  };
}
