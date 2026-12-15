{
  lib,
  config,
  ...
}:
let
  baseDomain = config.solarsystem.server.domain;
  serviceUser = "calibre";
  serviceGroup = "calibre";
  serviceName = "calibre";
  library = "/var/lib/calibre-server";
in
{
  options.solarsystem.modules.server.calibre = lib.mkEnableOption "enable ${serviceName} on server";
  config = lib.mkIf config.solarsystem.modules.server.calibre {

    users = {
      groups.${serviceGroup} = { };
      users.${serviceUser} = {
        group = lib.mkForce serviceGroup;
        isSystemUser = true;
      };
    };

    fileSystems.${library} = {
      device = "/mnt/one-t-ssd/calibre";
      fsType = "none";
      options = [
        "bind"
        "nofail"
      ];
      depends = [ "/mnt/one-t-ssd" ];
    };
    services = {
      calibre-server = {
        enable = true;

        host = "localhost";
        port = 8195;
        libraries = [ library ];
        auth.enable = false;

        user = "calibre";
        group = "calibre";
      };
      calibre-web = {
        enable = true;
        listen = {
          ip = "127.0.0.1";
          port = 8095;
        };
        options = {
          enableBookConversion = true;
          enableBookUploading = true;
          # reverseProxyAuth.enable = true;
          calibreLibrary = "/var/lib/calibre-server";
        };

        user = "calibre";
        group = "calibre";
      };
    };

    services.nginx = {
      virtualHosts = {
        "books.${baseDomain}" = {
          useACMEHost = baseDomain;
          forceSSL = true;
          locations = {
            "/" = {
              proxyPass = "http://${config.services.calibre-web.listen.ip}:${toString config.services.calibre-web.listen.port}";
              extraConfig = ''
                client_max_body_size    0;

              '';
            };
          };
        };
      };
    };
    systemd.services.calibre-server.unitConfig.RequiresMountsFor = [ library ];
    systemd.services.calibre-web = {
      after = [ "calibre-server.service" ];
      unitConfig.RequiresMountsFor = [ library ];
    };

  };

}
