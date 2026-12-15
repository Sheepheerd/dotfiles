{
  lib,
  config,
  pkgs,
  ...
}:
let
  baseDomain = config.solarsystem.server.domain;

  serviceUser = "nextcloud";
  serviceGroup = serviceUser;
  serviceName = "nextcloud";
in
{
  options.solarsystem.modules.server.${serviceName} =
    lib.mkEnableOption "enable ${serviceName} on server";
  config = lib.mkIf config.solarsystem.modules.server.${serviceName} {

    age.secrets.nextcloud-admin-pass = {
      file = ../../../secrets/server/nextcloud-admin-pass.age;
      owner = serviceUser;
      group = serviceGroup;
      mode = "0440";
    };

    users = {
      groups.${serviceGroup}.gid = 777;
      users.${serviceUser} = {
        uid = 777;
        group = lib.mkForce serviceGroup;
        isSystemUser = true;
      };
    };

    fileSystems."/var/lib/nextcloud" = {
      device = "/mnt/two-t-hdd/${serviceName}";
      fsType = "none";
      options = [
        "bind"
        "nofail"
      ];
      depends = [ "/mnt/two-t-hdd" ];
    };
    systemd.services =
      lib.genAttrs
        [
          "nextcloud-setup"
          "nextcloud-cron"
          "nextcloud-update-db"
          "phpfpm-nextcloud"
        ]
        (_: {
          unitConfig.RequiresMountsFor = [ "/var/lib/nextcloud" ];
        });

    services.nextcloud = {
      enable = true;
      package = pkgs.nextcloud33;
      configureRedis = true;
      appstoreEnable = true;

      hostName = "nextcloud.${baseDomain}";
      https = true;
      home = "/var/lib/nextcloud";
      database.createLocally = true;
      extraApps = {
        inherit (config.services.nextcloud.package.packages.apps)
          tasks
          news
          notes
          ;
        # upstream nixpkgs 33.json ships an empty hash for onlyoffice 10.2.0
        onlyoffice = pkgs.fetchNextcloudApp {
          appName = "onlyoffice";
          appVersion = "10.2.0";
          url = "https://github.com/ONLYOFFICE/onlyoffice-nextcloud/releases/download/v10.2.0/onlyoffice.tar.gz";
          hash = "sha256-QX2OJKoArx9pFoZBdeXXSc6K0UGzpUCZ6imZJSnBeQc=";
          license = "agpl3Plus";
        };
      };
      extraAppsEnable = true;
      # autoUpdateApps.enable = true;

      config = {
        dbtype = "pgsql";
      };
      settings = {
        trusted_domains = [
          "localhost"
          "127.0.0.1"
          # "100.113.25.38"
          "100.64.0.2"
          "solis"
          "nextcloud.${baseDomain}"
        ];
        extraTrustedDomains = [ "nextcloud.${baseDomain}" ];
        overwriteProtocol = "https";

        enabledPreviewProviders = [
          "OC\\Preview\\BMP"
          "OC\\Preview\\GIF"
          "OC\\Preview\\JPEG"
          "OC\\Preview\\Krita"
          "OC\\Preview\\MarkDown"
          "OC\\Preview\\MP3"
          "OC\\Preview\\OpenDocument"
          "OC\\Preview\\PNG"
          "OC\\Preview\\TXT"
          "OC\\Preview\\XBitmap"
          "OC\\Preview\\HEIC"
        ];
      };
      maxUploadSize = "100G";
    };

    services.nginx = {

      virtualHosts = {
        "nextcloud.${baseDomain}" = {
          useACMEHost = baseDomain;
          forceSSL = true;
          # locations = {
          #   "/" = {
          #     # proxyPass = "http://${serviceName}";
          #     proxyPass = "http://127.0.0.1:8080";
          #     proxyWebsockets = true;
          #     # extraConfig = ''
          #     #   client_max_body_size 0;
          #     # '';
          #   };
          # };
        };
      };
    };
  };
}
