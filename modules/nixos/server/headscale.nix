{
  config,
  lib,
  ...
}:

let
  baseDomain = config.solarsystem.server.domain;
  cfg = config.solarsystem.modules;
  domain = "headscale.${baseDomain}";
  serverIp = config.solarsystem.server.tailnetIp;
in
{
  options.solarsystem.modules = {
    headscaleServer = lib.mkEnableOption "Enable Headscale VPN service";

  };
  config = lib.mkIf cfg.headscaleServer {
    services.headscale = {
      enable = true;
      address = "127.0.0.1";
      port = 8080;
      settings = {
        server_url = "https://${domain}";

        dns = {
          override_local_dns = true;
          base_domain = "tailnet.${baseDomain}";
          magic_dns = true;
          nameservers = {
            global = [
              serverIp
              # "1.1.1.1"
            ];
          };
        };
        derp = {
          # Use default Tailscale DERP servers
          urls = [ "https://controlplane.tailscale.com/derpmap/default" ];
          auto_update_enabled = true;
          update_frequency = "24h";

        };
        database = {
          type = "sqlite";
          sqlite = {
            path = "/var/lib/headscale/db.sqlite";
            write_ahead_log = true;
          };
        };
        policy = {
          mode = "file";
          path = config.age.secrets.head-acl.path;
        };
      };

    };
    services.nginx = {
      virtualHosts.${domain} = {
        # the only vhost reachable from the internet (443 is port-forwarded)
        tailnetOnly = false;
        useACMEHost = baseDomain;
        forceSSL = true;

        locations."/" = {
          proxyPass = "http://127.0.0.1:${toString config.services.headscale.port}";
          proxyWebsockets = true;
        };

      };
    };

    age.secrets.head-acl = {
      file = ../../../secrets/server/head-acl.age;
      owner = "headscale";
      group = "headscale";
      mode = "0440";
    };
    age.secrets.cloud-dns = {
      file = ../../../secrets/server/cloud-dns.age;
      owner = config.services.cloudflare-ddns.user;
      group = config.services.cloudflare-ddns.group;
      mode = "0400";
    };

    services.cloudflare-ddns = {
      enable = true;

      credentialsFile = config.age.secrets.cloud-dns.path;

      domains = [ domain ];

      proxied = "false";

    };

  };
}
