{
  lib,
  config,
  pkgs,
  ...
}:

# Headplane: web UI for Headscale (served under /admin)
let
  baseDomain = config.solarsystem.server.domain;
  serviceName = "headplane";
  domain = "hp.${baseDomain}";
  servicePort = 3030;
  # Generated on first start, stays on the host (never in the store / repo)
  cookieSecret = "/var/lib/headplane/cookie_secret";
in
{
  options.solarsystem.modules.server.${serviceName} =
    lib.mkEnableOption "Enable Headplane (Headscale web UI)";

  config = lib.mkIf config.solarsystem.modules.server.${serviceName} {
    services.headplane = {
      enable = true;
      settings = {
        server = {
          host = "127.0.0.1";
          port = servicePort;
          base_url = "https://${domain}";
          cookie_secret_path = cookieSecret;
        };
        # Lets Headplane edit DNS/ACL settings via the headscale config
        integration.proc.enabled = true;
      };
    };

    # Headplane wants exactly 32 chars; 24 random bytes -> 32 base64 chars
    systemd.services.headplane.serviceConfig.ExecStartPre =
      pkgs.writeShellScript "headplane-cookie-secret" ''
        if [ ! -s ${cookieSecret} ]; then
          umask 077
          ${pkgs.coreutils}/bin/head -c 24 /dev/urandom | ${pkgs.coreutils}/bin/base64 -w0 > ${cookieSecret}
        fi
      '';

    # Nginx virtual host w/ ACME DNS (tailnet-only by default)
    services.nginx.virtualHosts.${domain} = {
      useACMEHost = baseDomain;
      forceSSL = true;
      locations."= /".return = "302 /admin/";
      locations."/" = {
        proxyPass = "http://127.0.0.1:${toString servicePort}";
        proxyWebsockets = true;
      };
    };
  };
}
