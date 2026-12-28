{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.solarsystem.modules.nixvim;
in
{
  options.solarsystem.modules.nixvim.typescript.enable = lib.mkEnableOption "TypeScript support";

  config = lib.mkIf (cfg.enable && cfg.typescript.enable) {
    programs.nixvim = {
      # Wraps its own TypeScript 5; pkgs.typescript is 7+, which has no tsserver.
      lsp.servers.ts_ls = {
        enable = true;
        package = pkgs.typescript-language-server;
      };

      plugins.treesitter.grammarPackages =
        with config.programs.nixvim.plugins.treesitter.package.builtGrammars; [
          tsx
          typescript
        ];
    };
  };
}
