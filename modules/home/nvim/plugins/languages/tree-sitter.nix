{ config, ... }:
{
  programs.nixvim = {
    plugins = {
      ts-autotag = {
        enable = true;
      };
      treesitter = {
        enable = true;
        # The default is every grammar (about 270 MiB). Language modules add their own.
        grammarPackages = with config.programs.nixvim.plugins.treesitter.package.builtGrammars; [
          arduino
          bash
          c
          cmake
          cpp
          css
          diff
          dockerfile
          git_config
          git_rebase
          gitcommit
          gitignore
          html
          ini
          javascript
          json
          lua
          luadoc
          make
          markdown
          markdown_inline
          nix
          python
          qmljs
          query
          regex
          rust
          toml
          typst
          vim
          vimdoc
          xml
          yaml
          zsh
        ];
        settings = {
          highlight = {
            enable = true;
          };
          indent = {
            enable = true;
          };
          autopairs = {
            enable = true;
          };

          incremental_selection = {
            enable = true;
            keymaps = {
              init_selection = "<C-space>";
              node_incremental = "<C-space>";
              scope_incremental = false;
              node_decremental = "<bs>";
            };
          };
        };
        nixvimInjections = true;
      };

      treesitter-context = {
        enable = false;
      };

    };
  };
}
