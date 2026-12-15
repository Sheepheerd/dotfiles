{
  lib,
  config,
  ...
}:

let
  baseDomain = config.solarsystem.server.domain;
  serviceName = "traccar";
  domain = "track.${baseDomain}";
  servicePort = 8082;
in
{
  options.solarsystem.modules.server.${serviceName} =
    lib.mkEnableOption "Enable Traccar GPS tracking";

  config = lib.mkIf config.solarsystem.modules.server.${serviceName} {
    services.traccar = {
      enable = true;
      settings = {
        web.port = toString servicePort;
        # Only the Traccar Client phone app (OsmAnd protocol, port 5055).
        # Add a protocol here when adding a hardware/OBD tracker.
        protocols.enable = "osmand";
      };
    };

    # The phone app reports straight to the OsmAnd port, not through nginx.
    # Tailnet only: tailscale0 isn't a trusted interface.
    networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 5055 ];

    # Nginx virtual host w/ ACME DNS
    services.nginx.virtualHosts.${domain} = {
      useACMEHost = baseDomain;
      forceSSL = true;
      locations."/" = {
        proxyPass = "http://127.0.0.1:${toString servicePort}";
        proxyWebsockets = true;
      };
    };
  };
}
