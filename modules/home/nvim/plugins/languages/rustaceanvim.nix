{ lib, config, ... }:
let
  cfg = config.solarsystem.modules.nixvim;
in
{
  # rustaceanvim starts rust-analyzer itself, so lsp.nix must not enable it too.
  config = lib.mkIf (cfg.enable && cfg.lsp.enable && cfg.lsp.servers.rust) {
    programs.nixvim.plugins = {
      crates.enable = true;
      rustaceanvim = {
        enable = true;
        settings.tools.float_win_config.border = "rounded";
      };
    };
  };
}
