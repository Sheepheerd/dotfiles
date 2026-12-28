{ lib, config, ... }:
let
  cfg = config.solarsystem.modules.nixvim;
in
{
  options.solarsystem.modules.nixvim.copilot.enable = lib.mkEnableOption "Copilot completion";

  config = lib.mkIf (cfg.enable && cfg.copilot.enable) {
    programs.nixvim.plugins = {
      copilot-lua = {
        enable = true;
        settings = {
          panel.enabled = false;
          suggestion.auto_trigger = false;
        };
      };

      blink-copilot.enable = true;
      blink-cmp.settings.sources = {
        default = [ "copilot" ];
        providers.copilot = {
          async = true;
          module = "blink-copilot";
          name = "copilot";
          score_offset = 11;
        };
      };
    };
  };
}
