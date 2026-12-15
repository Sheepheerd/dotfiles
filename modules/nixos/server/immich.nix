{
  lib,
  config,
  pkgs,
  ...
}:
let
  baseDomain = config.solarsystem.server.domain;
  servicePort = 3001;
  serviceUser = "immich";
  serviceName = "immich";
in
{
  options.solarsystem.modules.server.immich = lib.mkEnableOption "enable ${serviceName} on server";
  config = lib.mkIf config.solarsystem.modules.server.immich {

    users.users.${serviceUser} = {
      # home = "/var/lib/immich";
      # createHome = true;
      extraGroups = [
        "video"
        "render"
      ];
    };

    services.${serviceName} = {
      accelerationDevices = null;
      package = pkgs.immich;
      enable = true;
      host = "127.0.0.1";
      port = servicePort;
      mediaLocation = "/mnt/one-t-ssd/immich"; # dataDir

      database = {
        enable = true;
      };

    };

    systemd.services =
      lib.genAttrs
        [
          "immich-server"
          "immich-machine-learning"
        ]
        (_: {
          unitConfig.RequiresMountsFor = [ config.services.immich.mediaLocation ];
        });

    # CHECK JOPLIN
    services.postgresql = {
      enable = true;
      package = pkgs.postgresql_16;
      dataDir = "/var/lib/postgresql/16";
    };

    services.nginx = {
      virtualHosts = {
        "images.${baseDomain}" = {
          useACMEHost = baseDomain;
          forceSSL = true;
          locations = {
            "/" = {
              proxyPass = "http://127.0.0.1:${toString servicePort}";
              proxyWebsockets = true;
              recommendedProxySettings = true;
              extraConfig = ''
                client_max_body_size 50000M;
                proxy_read_timeout   600s;
                proxy_send_timeout   600s;
                send_timeout         600s;
              '';
            };
          };
        };
      };
    };

  };

}
