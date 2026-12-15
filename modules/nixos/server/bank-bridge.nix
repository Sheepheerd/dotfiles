{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:

# Polls Gmail over IMAP for WPCU alert emails, parses them into accounts and
# transactions, and serves them as a SimpleFIN endpoint for Sure / Firefly III.
let
  baseDomain = config.solarsystem.server.domain;
  serviceName = "bank-bridge";
  serviceUser = "bank-bridge";
  domain = "bridge.${baseDomain}";
  # headscale already has 8080
  servicePort = 3015;
in
{
  imports = [ inputs.bank-bridge.nixosModules.bank-bridge ];

  options.solarsystem.modules.server.${serviceName} =
    lib.mkEnableOption "Enable Bank Bridge (bank alert emails -> SimpleFIN)";

  config = lib.mkIf config.solarsystem.modules.server.${serviceName} {
    # IMAP_USER (Gmail address), IMAP_PASSWORD (Gmail app password),
    # IMAP_SEARCH_FROM (WPCU alert sender) and API_TOKEN
    age.secrets.bank-bridge-env = {
      file = ../../../secrets/server/bank-bridge.age;
      owner = serviceUser;
      mode = "0400";
    };

    services.bank-bridge = {
      enable = true;
      package = inputs.bank-bridge.packages.${pkgs.stdenv.hostPlatform.system}.default;
      port = servicePort;
      environmentFile = config.age.secrets.bank-bridge-env.path;
      imap = {
        enable = true;
        host = "imap.gmail.com";
        pollInterval = "5m";
      };
    };

    systemd.services.bank-bridge.restartTriggers = [ config.age.secrets.bank-bridge-env.file ];

    # Nginx virtual host w/ ACME DNS
    services.nginx.virtualHosts.${domain} = {
      useACMEHost = baseDomain;
      forceSSL = true;
      locations."/".proxyPass = "http://127.0.0.1:${toString servicePort}";
    };
  };
}
