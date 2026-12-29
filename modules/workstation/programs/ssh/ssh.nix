{
  pkgs,
  lib,
  username,
  systemInfo,
  hosts,
  ...
}:
let
  serverHosts = lib.filter (
    name: lib.elem "server" systemInfo.${name}.groups
  ) (lib.attrNames systemInfo);
in
{
  home-manager.users.${username} = {
    programs.ssh.settings = {
      "Host *" = {
        ControlMaster = "auto";
        ControlPath = "/run/nix-ssh/%u-%r@%h:%p";
        ControlPersist = "10m";
        ServerAliveInterval = 10;
        ServerAliveCountMax = 3;
        PKCS11Provider = "${pkgs.opensc}/lib/opensc-pkcs11.so";
      };

      "Host github" = {
        hostname = "github.com";
        user = username;
      };
    }
    // (builtins.listToAttrs (
      map (name: {
        name = "Host ${name}";
        value = {
          hostname = hosts.${name}.networking.fqdn;
          user = username;
        };
      }) serverHosts
    ));
  };

  systemd.tmpfiles.rules = [ "d /run/nix-ssh 1777 root root -" ];
}
