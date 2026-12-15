{
  config,
  lib,
  ...
}:
let
  baseDomain = config.solarsystem.server.domain;
  mediaDir = "/mnt/two-t-hdd/jellyfin_media/Movies";
in
{
  options.solarsystem.modules.server.jellyfin = lib.mkEnableOption "Enable jellyfin server";

  config = lib.mkIf config.solarsystem.modules.server.jellyfin {
    services.jellyfin = {
      enable = true;
      dataDir = "/mnt/two-t-hdd/jellyfin";
    };
    # The module creates the user; it also needs the GPU (hardware transcoding)
    # and the shared media library
    users.users.${config.services.jellyfin.user}.extraGroups = [
      "video"
      "render"
      "users"
      "media"
    ];

    systemd.services.jellyfin.unitConfig.RequiresMountsFor = [
      config.services.jellyfin.dataDir
      mediaDir
    ];
    systemd.tmpfiles.rules = [ "d ${mediaDir} 2775 root media -" ];

    services.nginx.virtualHosts."movies.${baseDomain}" = {
      useACMEHost = baseDomain;
      forceSSL = true;
      locations."/" = {
        # Jellyfin's HTTP port isn't configurable from Nix
        proxyPass = "http://127.0.0.1:8096";
        extraConfig = ''
          client_max_body_size 0;
        '';
      };
    };
  };
}
