{ lib, config, ... }:
let
  cfg = config.solarsystem.server;

  # Every tailnet-only vhost resolves to this server's tailnet IP, so adding a
  # service needs no DNS edit here. Public vhosts (headscale) keep public DNS.
  tailnetHosts = lib.attrNames (
    lib.filterAttrs (
      name: vhost: vhost.tailnetOnly && lib.hasSuffix ".${cfg.domain}" name
    ) config.services.nginx.virtualHosts
  );
in
{
  options.solarsystem.modules.server.blocky = lib.mkEnableOption "blocky DNS for the LAN and tailnet";

  config = lib.mkIf config.solarsystem.modules.server.blocky {
    # LAN clients, and tailnet clients (headscale hands out this server as
    # their nameserver)
    networking.firewall.interfaces =
      lib.genAttrs
        [
          cfg.lan.interface
          "tailscale0"
        ]
        (_: {
          allowedTCPPorts = [ 53 ];
          allowedUDPPorts = [ 53 ];
        });

    # The host resolves through blocky too (networking.nameservers on the host)
    networking.networkmanager.dns = "none";

    age.secrets.blocky = {
      file = ../../../secrets/server/blocky.age;
      mode = "0400";
    };
    # blocky runs as a DynamicUser that can't read root's file; systemd hands
    # it a private copy instead of the file being world-readable
    systemd.services.blocky.serviceConfig.LoadCredential = "sites:${config.age.secrets.blocky.path}";

    services.blocky = {
      enable = true;
      settings = {
        ports.dns = 53;
        upstreams.groups.default = [ "https://dns.quad9.net/dns-query" ];
        bootstrapDns = {
          upstream = "https://dns.quad9.net/dns-query";
          ips = [ "9.9.9.9" ];
        };
        blocking = {
          denylists = {
            ads = [ "https://blocklistproject.github.io/Lists/ads.txt" ];
            sites = [ "/run/credentials/blocky.service/sites" ];
            adult = [ "https://blocklistproject.github.io/Lists/porn.txt" ];
          };
          clientGroupsBlock.default = [
            "ads"
            "adult"
            "sites"
          ];
        };
        customDNS.mapping = lib.genAttrs tailnetHosts (_: cfg.tailnetIp);
      };
    };
  };
}
