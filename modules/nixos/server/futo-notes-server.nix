{
  lib,
  config,
  pkgs,
  ...
}:
let
  baseDomain = config.solarsystem.server.domain;
  servicePort = 3005;
  serviceName = "futo-notes";
  serviceHost = "notes.${baseDomain}";

  dataDir = "/var/lib/futo-notes";
  networkName = "futo-notes-net";

  # Digest-pinned: a moving tag would change what runs without a config
  # change. Bump by pulling the new tag and copying its digest here.
  serverImage = "gitlab.futo.org:5050/futo-notes/futo-notes-server/server:stable@sha256:4c5e46f10eff7eabed542ba360115fc97fd3fe78eee46e4f46b60198cb245e9f";
  postgresImage = "postgres:16@sha256:33f923b05f64ca54ac4401c01126a6b92afe839a0aa0a52bc5aeb5cc958e5f20";

  postgresDb = "futo_notes";
  postgresUser = "futo_notes";
in
{
  options.solarsystem.modules.server.futo-notes =
    lib.mkEnableOption "enable ${serviceName} on server";
  config = lib.mkIf config.solarsystem.modules.server.futo-notes {

    # FUTO_NOTES_PASSWORD, POSTGRES_PASSWORD and DATABASE_URL (which embeds the
    # same postgres password). Postgres only reads POSTGRES_PASSWORD when it
    # initialises an empty data dir; to rotate it, ALTER ROLE inside the
    # container first, then update this file.
    age.secrets.futo-notes-env = {
      file = ../../../secrets/server/futo-notes.age;
      mode = "0400";
    };

    virtualisation.docker.enable = true;
    virtualisation.oci-containers.backend = "docker";

    systemd.tmpfiles.rules = [
      "d ${dataDir} 0750 root root -"
      "d ${dataDir}/blobs 0750 root root -"
      "d ${dataDir}/postgres 0700 999 999 -"
    ];

    systemd.services.futo-notes-network = {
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

    virtualisation.oci-containers.containers = {

      futo-notes-postgres = {
        image = postgresImage;
        autoStart = true;
        environment = {
          POSTGRES_USER = postgresUser;
          POSTGRES_DB = postgresDb;
        };
        environmentFiles = [ config.age.secrets.futo-notes-env.path ];
        volumes = [ "${dataDir}/postgres:/var/lib/postgresql/data" ];
        extraOptions = [
          "--network=${networkName}"
          "--network-alias=postgres"
          "--health-cmd=pg_isready -U ${postgresUser} -d ${postgresDb}"
          "--health-interval=5s"
          "--health-timeout=3s"
          "--health-retries=15"
        ];
      };

      futo-notes-server = {
        image = serverImage;
        autoStart = true;
        dependsOn = [ "futo-notes-postgres" ];
        environment = {
          PORT = "3000";
          BLOB_DIR = "/data/blobs";
          LOG_LEVEL = "info";
          AUTH_MODE = "password";
        };
        environmentFiles = [ config.age.secrets.futo-notes-env.path ];
        volumes = [ "${dataDir}/blobs:/data/blobs" ];
        ports = [ "127.0.0.1:${toString servicePort}:3000" ];
        extraOptions = [ "--network=${networkName}" ];
      };

    };

    systemd.services.docker-futo-notes-postgres = {
      after = [ "futo-notes-network.service" ];
      requires = [ "futo-notes-network.service" ];
    };

    systemd.services.docker-futo-notes-server = {
      after = [
        "futo-notes-network.service"
        "blocky.service"
      ];
      requires = [ "futo-notes-network.service" ];
      restartTriggers = [ config.age.secrets.futo-notes-env.file ];
      serviceConfig.RestartSec = "15s";
    };

    services.nginx = {
      virtualHosts = {
        "${serviceHost}" = {
          useACMEHost = baseDomain;
          forceSSL = true;
          locations = {
            "/" = {
              proxyPass = "http://127.0.0.1:${toString servicePort}";
              proxyWebsockets = true;
              recommendedProxySettings = true;
              extraConfig = ''
                proxy_buffering      off;
                proxy_read_timeout   3600s;
                proxy_send_timeout   3600s;
                client_max_body_size 512M;
              '';
            };
          };
        };
      };
    };

  };

}
