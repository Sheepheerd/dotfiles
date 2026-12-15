{
  pkgs,
  lib,
  config,
  ...
}:
let
  baseDomain = config.solarsystem.server.domain;
  inherit (config.solarsystem.server) lan;
in
{
  options.solarsystem.modules.server.nginx = lib.mkEnableOption "nginx with a wildcard certificate";

  # Every vhost only answers LAN + tailnet clients unless it sets `tailnetOnly = false`
  options.services.nginx.virtualHosts = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule (
        { config, ... }:
        {
          options.tailnetOnly = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Only allow LAN and tailnet clients to reach this vhost.";
          };
          config.extraConfig = lib.mkIf config.tailnetOnly ''
            allow 127.0.0.1;
            allow ::1;
            allow ${lan.subnet};
            allow 100.64.0.0/10;
            allow fd7a:115c:a1e0::/48;
            deny all;
          '';
        }
      )
    );
  };

  config = lib.mkIf config.solarsystem.modules.server.nginx {
    environment.systemPackages = [ pkgs.lego ];
    networking.firewall.allowedTCPPorts = [
      80
      443
    ];

    # Cloudflare token. lego reads it through systemd's EnvironmentFile, so
    # nothing else needs to see it.
    age.secrets.acme-api = {
      file = ../../../secrets/server/acme.age;
      owner = "acme";
      group = "acme";
      mode = "0400";
    };

    security.acme = {
      acceptTerms = true;
      defaults = {
        email = "shepard@${baseDomain}";
        dnsProvider = "cloudflare";
        # Check propagation against public DNS; the system resolver is tailscale's
        # 100.100.100.100, which never sees the _acme-challenge TXT records
        dnsResolver = "1.1.1.1:53";
        environmentFile = config.age.secrets.acme-api.path;
      };
      # one wildcard cert for every vhost (useACMEHost), so new subdomains don't show up in CT logs
      certs.${baseDomain} = {
        domain = "*.${baseDomain}";
        extraDomainNames = [ baseDomain ];
      };
    };
    users.users.nginx.extraGroups = [ "acme" ];

    services.nginx = {
      enable = true;
      statusPage = true;
      recommendedProxySettings = true;
      recommendedTlsSettings = true;
      recommendedOptimisation = true;
      recommendedGzipSettings = true;

      # drop requests for unknown hostnames instead of serving whichever vhost sorts first
      virtualHosts."_" = {
        default = true;
        rejectSSL = true;
        locations."/".return = "444";
      };
    };
  };
}
