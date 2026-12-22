{
  lib,
  config,
  ...
}:

# Vaultwarden: Bitwarden-compatible password manager server.
let
  baseDomain = config.solarsystem.server.domain;
  serviceName = "vaultwarden";
  domain = "vault.${baseDomain}";
  servicePort = 8222;
in
{
  options.solarsystem.modules.server.${serviceName} =
    lib.mkEnableOption "Enable Vaultwarden password manager";

  config = lib.mkIf config.solarsystem.modules.server.${serviceName} {
    services.vaultwarden = {
      enable = true;
      inherit domain;
      # Upstream vhost proxies / and the websocket notification hubs
      configureNginx = true;
      # Nightly sqlite + attachments copy, off the data disk
      backupDir = "/mnt/two-t-hdd/backups/vaultwarden";
      config = {
        ROCKET_PORT = servicePort;
        # Flip to false once your account exists; the vhost is tailnet-only either way
        SIGNUPS_ALLOWED = true;
        INVITATIONS_ALLOWED = false;
        SHOW_PASSWORD_HINT = false;
      };
    };

    systemd.services.backup-vaultwarden.unitConfig.RequiresMountsFor = [
      "/mnt/two-t-hdd"
    ];

    # Nginx virtual host w/ ACME DNS
    services.nginx.virtualHosts.${domain} = {
      useACMEHost = baseDomain;
      forceSSL = true;
      # Attachments / large vault imports
      extraConfig = ''
        client_max_body_size 128M;
      '';
    };
  };
}
