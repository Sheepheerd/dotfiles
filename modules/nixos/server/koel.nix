{
  lib,
  config,
  pkgs,
  ...
}:

# Koel: web music streamer with drag-and-drop uploads (admin "Upload" page).
# Shares the Navidrome library, so uploads show up in both.
#
# First run on an empty database: the 10.x image only runs migrations, so
# create the admin (admin@koel.dev / KoelIsCool) once, then change it in the UI:
#   docker exec --user www-data koel php artisan koel:init --no-assets --no-interaction
let
  baseDomain = config.solarsystem.server.domain;
  serviceName = "koel";
  domain = "koel.${baseDomain}";
  servicePort = 3035;

  dataDir = "/var/lib/koel";
  musicDir = "/mnt/one-t-ssd/navidrome_media/music";
  networkName = "koel-net";

  # Digest-pinned: a moving tag would change what runs without a config
  # change. Bump by pulling the new tag and copying its digest here.
  koelImage = "phanan/koel:10.0.0@sha256:2d65b7fabe6181aac8a5352c83a981e3183a219c25eb3e8f8ef1973e7c067901";
  postgresImage = "postgres:16@sha256:33f923b05f64ca54ac4401c01126a6b92afe839a0aa0a52bc5aeb5cc958e5f20";

  # www-data inside the (Debian-based) koel image
  koelUid = "33";

  # Raise PHP's upload limits so whole albums / lossless files go through
  phpUploads = pkgs.writeText "koel-uploads.ini" ''
    upload_max_filesize = 1024M
    post_max_size = 1024M
    max_execution_time = 600
    memory_limit = 1024M
  '';
in
{
  options.solarsystem.modules.server.${serviceName} =
    lib.mkEnableOption "enable ${serviceName} music streaming + uploads";

  config = lib.mkIf config.solarsystem.modules.server.${serviceName} {

    virtualisation.docker.enable = true;
    virtualisation.oci-containers.backend = "docker";

    systemd.tmpfiles.settings."10-koel" = {
      ${dataDir}.d = {
        mode = "0750";
        user = "root";
        group = "root";
      };
      "${dataDir}/postgres".d = {
        mode = "0700";
        user = "999";
        group = "999";
      };
      "${dataDir}/images".d = {
        mode = "0755";
        user = koelUid;
        group = koelUid;
      };
      "${dataDir}/search-indexes".d = {
        mode = "0755";
        user = koelUid;
        group = koelUid;
      };
      # Files stay owned by their current owner; koel gets rw (uploads,
      # deletes, tag edits) via ACL. Uploads land in __KOEL__UPLOADS__
      ${musicDir}."A+".argument = "u:${koelUid}:rwX,d:u:${koelUid}:rwX";
    };

    # Postgres publishes no port, so only containers on this network reach it
    # (hence trust auth with no password)
    systemd.services.koel-network = {
      description = "create ${networkName} docker network";
      after = [ "docker.service" ];
      requires = [ "docker.service" ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };
      script = ''
        ${pkgs.docker}/bin/docker network inspect ${networkName} >/dev/null 2>&1 \
          || ${pkgs.docker}/bin/docker network create ${networkName}
      '';
    };

    # APP_KEY encrypts sessions/tokens: generate once on the host and keep it
    # out of the repo and the store
    systemd.services.koel-app-key = {
      description = "generate koel APP_KEY";
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        UMask = "0077";
      };
      script = ''
        if [ ! -s ${dataDir}/app.env ]; then
          echo "APP_KEY=base64:$(${pkgs.openssl}/bin/openssl rand -base64 32)" > ${dataDir}/app.env
        fi
      '';
    };

    virtualisation.oci-containers.containers = {
      koel-postgres = {
        image = postgresImage;
        autoStart = true;
        environment = {
          POSTGRES_USER = "koel";
          POSTGRES_DB = "koel";
          POSTGRES_HOST_AUTH_METHOD = "trust";
        };
        volumes = [ "${dataDir}/postgres:/var/lib/postgresql/data" ];
        extraOptions = [
          "--network=${networkName}"
          "--network-alias=database"
          "--health-cmd=pg_isready -U koel -d koel"
          "--health-interval=5s"
          "--health-timeout=3s"
          "--health-retries=15"
        ];
      };

      koel = {
        image = koelImage;
        autoStart = true;
        dependsOn = [ "koel-postgres" ];
        environmentFiles = [ "${dataDir}/app.env" ];
        environment = {
          APP_URL = "https://${domain}";
          FORCE_HTTPS = "true";
          DB_CONNECTION = "pgsql";
          DB_HOST = "database";
          DB_PORT = "5432";
          DB_DATABASE = "koel";
          DB_USERNAME = "koel";
          DB_PASSWORD = "";
          STORAGE_DRIVER = "local";
          MEDIA_PATH = "/music";
          MEMORY_LIMIT = "2048";
        };
        volumes = [
          "${musicDir}:/music"
          "${dataDir}/images:/var/www/html/storage/app/public/images"
          "${dataDir}/search-indexes:/var/www/html/storage/search-indexes"
          "${phpUploads}:/usr/local/etc/php/conf.d/zz-koel-uploads.ini:ro"
        ];
        ports = [ "127.0.0.1:${toString servicePort}:80" ];
        extraOptions = [ "--network=${networkName}" ];
      };
    };

    systemd.services.docker-koel-postgres = {
      after = [ "koel-network.service" ];
      requires = [ "koel-network.service" ];
    };

    systemd.services.docker-koel = {
      after = [
        "koel-network.service"
        "koel-app-key.service"
      ];
      requires = [
        "koel-network.service"
        "koel-app-key.service"
      ];
      unitConfig.RequiresMountsFor = [ musicDir ];
      serviceConfig.RestartSec = "15s";
    };

    # Pick up files added outside the web UI (scp, Nextcloud, Navidrome dir)
    systemd.services.koel-scan = {
      description = "rescan koel music library";
      after = [ "docker-koel.service" ];
      requires = [ "docker-koel.service" ];
      serviceConfig.Type = "oneshot";
      script = ''
        ${pkgs.docker}/bin/docker exec --user www-data koel php artisan koel:scan
      '';
    };
    systemd.timers.koel-scan = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "hourly";
        Persistent = true;
      };
    };

    services.nginx.virtualHosts.${domain} = {
      useACMEHost = baseDomain;
      forceSSL = true;
      locations."/" = {
        proxyPass = "http://127.0.0.1:${toString servicePort}";
        proxyWebsockets = true;
        extraConfig = ''
          client_max_body_size 0;
          proxy_request_buffering off;
          proxy_read_timeout 600s;
          proxy_send_timeout 600s;
        '';
      };
    };
  };
}
