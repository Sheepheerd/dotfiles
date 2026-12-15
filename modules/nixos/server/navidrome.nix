{
  config,
  lib,
  ...
}:
let
  baseDomain = config.solarsystem.server.domain;
  cfg = config.services.navidrome;
in
{
  options.solarsystem.modules.server.navidrome = lib.mkEnableOption "Enable navidrome service";

  config = lib.mkIf config.solarsystem.modules.server.navidrome {
    services.navidrome = {
      enable = true;
      settings.MusicFolder = "/mnt/one-t-ssd/navidrome_media/music";
    };
    # The module creates the user; the library is shared with koel
    users.users.${cfg.user}.extraGroups = [ "users" ];

    systemd.services.navidrome.unitConfig.RequiresMountsFor = [ cfg.settings.MusicFolder ];

    services.nginx.virtualHosts."music.${baseDomain}" = {
      useACMEHost = baseDomain;
      forceSSL = true;
      locations."/".proxyPass = "http://${cfg.settings.Address}:${toString cfg.settings.Port}";
    };
  };
}
