{
  lib,
  config,
  pkgs,
  ...
}:

# nixpkgs ships pkgs.sure but no NixOS module yet. Names (user, database,
# /var/lib/sure) follow nixpkgs conventions so switching to an official
# services.sure later only means replacing this file's internals.
let
  baseDomain = config.solarsystem.server.domain;
  serviceName = "sure";
  serviceUser = "sure";
  domain = "sure.${baseDomain}";
  servicePort = 3010;
  stateDir = "/var/lib/sure";
  package = pkgs.sure;
  # The bundler env pkgs.sure was built with; its wrappers set BUNDLE_GEMFILE
  rubyEnv = builtins.head package.nativeBuildInputs;
  redis = config.services.redis.servers.${serviceName};

  environment = {
    RAILS_ENV = "production";
    SELF_HOSTED = "true";
    APP_DOMAIN = domain;
    BINDING = "127.0.0.1";
    PORT = toString servicePort;
    # nginx terminates TLS
    RAILS_FORCE_SSL = "false";
    RAILS_ASSUME_SSL = "true";
    # Peer auth over the unix socket, no password needed
    DB_HOST = "/run/postgresql";
    POSTGRES_USER = serviceUser;
    POSTGRES_DB = serviceUser;
    REDIS_URL = "unix://${redis.unixSocket}";
  };

  commonServiceConfig = {
    User = serviceUser;
    Group = serviceUser;
    WorkingDirectory = package;
    # SECRET_KEY_BASE
    EnvironmentFile = config.age.secrets.sure-env.path;
    PrivateTmp = true;
    ProtectSystem = "strict";
    ProtectHome = true;
    ReadWritePaths = [
      stateDir
      "/run/sure"
    ];
    NoNewPrivileges = true;
  };
in
{
  options.solarsystem.modules.server.${serviceName} =
    lib.mkEnableOption "Enable Sure personal finance app";

  config = lib.mkIf config.solarsystem.modules.server.${serviceName} {
    age.secrets.sure-env = {
      file = ../../../secrets/server/sure.age;
      owner = serviceUser;
      mode = "0400";
    };

    users.users.${serviceUser} = {
      isSystemUser = true;
      group = serviceUser;
      extraGroups = [ redis.group ];
    };
    users.groups.${serviceUser} = { };

    services.postgresql = {
      enable = true;
      ensureDatabases = [ serviceUser ];
      ensureUsers = [
        {
          name = serviceUser;
          ensureDBOwnership = true;
        }
      ];
    };

    services.redis.servers.${serviceName} = {
      enable = true;
      port = 0;
      unixSocketPerm = 660;
    };

    # pkgs.sure symlinks tmp/, log/ and storage/ into /run/sure
    systemd.tmpfiles.rules = [
      "d ${stateDir} 0750 ${serviceUser} ${serviceUser} -"
      "d ${stateDir}/storage 0750 ${serviceUser} ${serviceUser} -"
      "d /run/sure 0750 ${serviceUser} ${serviceUser} -"
      "d /run/sure/tmp 0750 ${serviceUser} ${serviceUser} -"
      "d /run/sure/log 0750 ${serviceUser} ${serviceUser} -"
      "L+ /run/sure/storage - - - - ${stateDir}/storage"
    ];

    systemd.services = {
      sure-migrate = {
        description = "Sure database migrations";
        after = [
          "postgresql-setup.service"
          "redis-${serviceName}.service"
        ];
        requires = [ "postgresql-setup.service" ];
        restartTriggers = [ package ];
        inherit environment;
        serviceConfig = commonServiceConfig // {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = "${rubyEnv}/bin/rake db:prepare";
        };
      };

      sure-web = {
        description = "Sure web server";
        wantedBy = [ "multi-user.target" ];
        after = [ "sure-migrate.service" ];
        requires = [ "sure-migrate.service" ];
        inherit environment;
        serviceConfig = commonServiceConfig // {
          ExecStart = "${rubyEnv}/bin/puma -C config/puma.rb";
          Restart = "on-failure";
        };
      };

      sure-worker = {
        description = "Sure background jobs";
        wantedBy = [ "multi-user.target" ];
        after = [ "sure-migrate.service" ];
        requires = [ "sure-migrate.service" ];
        inherit environment;
        serviceConfig = commonServiceConfig // {
          ExecStart = "${rubyEnv}/bin/sidekiq";
          Restart = "on-failure";
        };
      };
    };

    # Nginx virtual host w/ ACME DNS
    services.nginx.virtualHosts.${domain} = {
      useACMEHost = baseDomain;
      forceSSL = true;
      locations."/" = {
        proxyPass = "http://127.0.0.1:${toString servicePort}";
        proxyWebsockets = true;
        extraConfig = ''
          client_max_body_size 100M;
        '';
      };
    };
  };
}
