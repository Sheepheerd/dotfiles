{ lib, ... }:
{
  solarsystem.modules.nixvim = {
    enable = lib.mkDefault true;
    godot.enable = lib.mkDefault false;
    youtube.enable = lib.mkDefault false;
    copilot.enable = lib.mkDefault false;
    typescript.enable = lib.mkDefault false;
    lsp = {
      enable = lib.mkDefault true;
      bundleClangd = lib.mkDefault false;
      servers = {
        arduino_language_server = lib.mkDefault true;
        clangd = lib.mkDefault true;
        lua_ls = lib.mkDefault true;
        nixd = lib.mkDefault true;
        basedpyright = lib.mkDefault true;
        rust = lib.mkDefault false;
        tinymist = lib.mkDefault false;
        bash = lib.mkDefault true;
        asm_lsp = lib.mkDefault false;

      };
    };
  };
}
