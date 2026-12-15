{
  config,
  lib,
  ...
}:
let
  baseDomain = config.solarsystem.server.domain;
  cfg = config.services.radicale;
  listen = "127.0.0.1:5232";
  collections = "/mnt/one-t-ssd/radicale/collections";
in
{
  options.solarsystem.modules.server.radicale = lib.mkEnableOption "Enable radical service";

  config = lib.mkIf config.solarsystem.modules.server.radicale {
    services.radicale = {
      enable = true;
      settings = {
        server.hosts = [ listen ];
        auth.type = "none";
        storage.filesystem_folder = collections;
      };
    };
    # The module creates the user
    users.users.${cfg.user}.extraGroups = [ "users" ];

    systemd.tmpfiles.rules = [ "d ${collections} 0750 ${cfg.user} ${cfg.group} -" ];
    systemd.services.radicale.unitConfig.RequiresMountsFor = [ collections ];

    services.nginx.virtualHosts."radical.${baseDomain}" = {
      useACMEHost = baseDomain;
      forceSSL = true;
      locations."/" = {
        proxyPass = "http://${listen}";
        extraConfig = ''
          client_max_body_size 16M;
        '';
      };
    };
  };
}
