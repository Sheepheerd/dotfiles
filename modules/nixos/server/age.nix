{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  cfg = config.solarsystem.modules.ageServer;
in
{
  options.solarsystem.modules.ageServer = lib.mkEnableOption "Enable age secrets and include agenix";

  config = lib.mkIf cfg {

    environment.systemPackages = [
      inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];

  };
}
