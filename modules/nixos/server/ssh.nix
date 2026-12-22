{
  lib,
  config,
  ...
}:
{
  options.solarsystem.modules.server.ssh = lib.mkEnableOption "enable ssh on server";
  config = lib.mkIf config.solarsystem.modules.server.ssh {
    services.openssh = {
      enable = true;
      startWhenNeeded = lib.mkForce false;
      settings = {
        PasswordAuthentication = false;
        X11Forwarding = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "prohibit-password";
      };
      # hostKeys = [
      #   {
      #     path = "/etc/ssh/ssh_host_ed25519_key";
      #     type = "ed25519";
      #   }
      # ];
    };
    users.users."${config.solarsystem.mainUser}".openssh.authorizedKeys.keyFiles = [
      (../../../secrets/keys/ssh/deathstar.pub)
      (../../../secrets/keys/ssh/novastar.pub)
    ];
    users.users.root.openssh.authorizedKeys.keyFiles = [
      (../../../secrets/keys/ssh/novastar-root.pub)
      # (../../../secrets/keys/ssh/yubikey.pub)
      # (../../../secrets/keys/ssh/magicant.pub)
    ];
    security.sudo.extraConfig = ''
      Defaults    env_keep+=SSH_AUTH_SOCK
    '';
  };
}
