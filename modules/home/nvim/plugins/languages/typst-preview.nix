{ lib, config, ... }:
let
  cfg = config.solarsystem.modules.nixvim;
in
{
  # The plugin pulls in tinymist, so it follows the tinymist server toggle.
  config = lib.mkIf (cfg.enable && cfg.lsp.enable && cfg.lsp.servers.tinymist) {
    programs.nixvim.plugins.typst-preview.enable = true;
  };
}
