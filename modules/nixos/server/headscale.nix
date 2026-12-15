{
  self,
  config,
  lib,
  ...
}:

with lib;

let
  cfg = config.solarsystem.modules;
  domain = "headscale.heerd.dev";
  serverIp = "100.64.0.5";
in
{
  options.solarsystem.modules = {
    headscaleServer = mkEnableOption "Enable Headscale VPN service";

  };
  config = mkIf cfg.headscaleServer {
    services.headscale = {
      enable = true;
      address = "127.0.0.1";
      port = 8080;
      settings = {
        server_url = "https://${domain}";

        dns = {
          override_local_dns = true;
          base_domain = "tailnet.heerd.dev";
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
          path = "${config.age.secrets.head-acl.path}";
        };
      };

    };
    # The decrypted policy keeps the same /run/agenix path, so an ACL change alone
    # would not restart headscale; key the restart on the encrypted file instead.
    systemd.services.headscale.restartTriggers = [ config.age.secrets.head-acl.file ];

    networking.firewall.allowedTCPPorts = [
      80
      443
    ];
    services.nginx = {
      virtualHosts."headscale.heerd.dev" = {
        # the only vhost reachable from the internet (443 is port-forwarded)
        tailnetOnly = false;
        useACMEHost = "heerd.dev";
        forceSSL = true;

        locations."/" = {
          proxyPass = "http://127.0.0.1:${toString config.services.headscale.port}";
          proxyWebsockets = true;
        };

      };
    };

    age.secrets.head-acl = {
      file = self + /secrets/server/head-acl.age;
      owner = "headscale";
      group = "headscale";
      mode = "0440";
    };
    age.secrets.cloud-dns = {
      file = self + /secrets/server/cloud-dns.age;
      owner = config.services.cloudflare-ddns.user;
      group = config.services.cloudflare-ddns.group;
      mode = "0440";
    };

    services.cloudflare-ddns = {
      enable = true;

      credentialsFile = "${config.age.secrets.cloud-dns.path}";

      domains = [
        "headscale.heerd.dev"
      ];

      proxied = "false";

    };

  };
}
