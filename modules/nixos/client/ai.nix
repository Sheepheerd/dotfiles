{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:

{
  options.solarsystem.modules.ai = lib.mkEnableOption "AI tooling (claude-code, pi, python and node)";

  config = lib.mkIf config.solarsystem.modules.ai {
    environment.systemPackages = [
      inputs.claude-code.packages.${pkgs.stdenv.hostPlatform.system}.default
      pkgs.python3
      pkgs.nodejs
    ];
  };
}
