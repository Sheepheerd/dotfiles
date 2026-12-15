{
  lib,
  config,
  ...
}:

# RomM: ROM library manager with the EmulatorJS in-browser player.
let
  baseDomain = config.solarsystem.server.domain;
  serviceName = "romm";
  domain = "games.${baseDomain}";
  # headscale already has 8080
  servicePort = 3020;
  romDir = "/mnt/two-t-hdd/rom/library";
  libraryDir = "${config.services.romm.dataDir}/library";
in
{
  options.solarsystem.modules.server.${serviceName} =
    lib.mkEnableOption "Enable RomM (ROM library + browser emulator)";

  config = lib.mkIf config.solarsystem.modules.server.${serviceName} {
    # Metadata provider credentials: IGDB_CLIENT_ID, IGDB_CLIENT_SECRET,
    # SCREENSCRAPER_USER, SCREENSCRAPER_PASSWORD, STEAMGRIDDB_API_KEY,
    # RETROACHIEVEMENTS_API_KEY. Read by systemd (root) as EnvironmentFile
    age.secrets.romm-env = {
      file = ../../../secrets/server/romm.age;
      mode = "0400";
    };

    services.romm = {
      enable = true;
      port = servicePort;
      nginx.virtualHost = domain;
      environmentFile = config.age.secrets.romm-env.path;
      # Keyless providers; Hasheous/Playmatch match ROMs by file hash
      extraEnvironment = {
        HASHEOUS_API_ENABLED = "true";
        PLAYMATCH_API_ENABLED = "true";
        LAUNCHBOX_API_ENABLED = "true";
        HLTB_API_ENABLED = "true";
      };
    };

    # Upstream fixes the library at dataDir/library; mount the existing
    # collection (library/roms/<platform>/...) there
    fileSystems.${libraryDir} = {
      device = romDir;
      fsType = "none";
      options = [
        "bind"
        "nofail"
      ];
    };

    systemd.tmpfiles.settings."10-romm" = {
      # Would chown the bind-mounted collection to romm 0750
      ${libraryDir} = lib.mkForce { };
      # Files stay owned by sheep; romm gets rw (uploads, deletes) via ACL
      ${romDir}."A+".argument = "u:romm:rwX,d:u:romm:rwX";
    };

    systemd.services =
      lib.genAttrs
        [
          "romm"
          "romm-worker"
          "romm-scheduler"
          "romm-watcher"
        ]
        (_: {
          unitConfig.RequiresMountsFor = [ libraryDir ];
          restartTriggers = [ config.age.secrets.romm-env.file ];
        })
      // {
        # Packaged romm-worker only listens on high/default/low, but RomM 5.x
        # enqueues library scans on "scans" and streaming on "streaming", so
        # scans were dropped with "No scan worker is listening"
        romm-worker = {
          unitConfig.RequiresMountsFor = [ libraryDir ];
          restartTriggers = [ config.age.secrets.romm-env.file ];
          serviceConfig.ExecStart = lib.mkForce "${config.services.romm.package}/bin/romm-worker scans streaming";
        };
      };

    # Nginx virtual host w/ ACME DNS
    services.nginx.virtualHosts.${domain} = {
      useACMEHost = baseDomain;
      forceSSL = true;
    };
  };
}
