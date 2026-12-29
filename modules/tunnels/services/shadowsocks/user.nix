{
  hostName,
  systemInfo,
  hosts,
  config,
  lib,
  pkgs,
  ...
}:
let
  serversWithConfig = lib.pipe systemInfo [
    (lib.filterAttrs (
      name: info:
      name != hostName
      && builtins.elem "server" info.groups
      && builtins.elem "tunnels" info.groups
    ))

    builtins.attrNames
    (lib.imap1 (
      i: name: {
        inherit name;
        localIp = "127.10.80.${toString (i + 1)}";
      }
    ))
  ];
in
{
  networking.hosts = builtins.listToAttrs (
    map (srv: {
      name = srv.localIp;
      value = [ "${srv.name}.proxy" ];
    }) serversWithConfig
  );

  systemd.services = builtins.listToAttrs (
    map (srv: {
      name = "shadowsocks-client-${srv.name}";
      value = {
        description = "Shadowsocks Rust Local Client - ${srv.name}";
        wantedBy = [ "multi-user.target" ];
        after = [ "network.target" ];

        serviceConfig = {
          ExecStart =
            let
              inherit (hosts.${srv.name}.services.shadowsocks)
                port
                encryptionMethod
                ;
            in
            ''
              ${pkgs.shadowsocks-rust}/bin/sslocal \
                --server-addr ${
                  hosts.${srv.name}.networking.fqdn
                }:${toString port} \
                --encrypt-method ${encryptionMethod} \
                --local-addr ${srv.localIp}:1080 \
                --plugin ${lib.getExe pkgs.shadowsocks-v2ray-plugin} \
                -6
            '';
          Restart = "on-failure";
          RestartSec = "5s";

          DynamicUser = true;
          NoNewPrivileges = true;
          ProtectSystem = "strict";
          PrivateTmp = true;

          EnvironmentFile = config.sops.templates."shadowsocks-client.env".path;
        };
      };
    }) serversWithConfig
  );

  sops.templates."shadowsocks-client.env" = {
    content = ''
      SS_SERVER_PASSWORD="${config.sops.placeholder."shadowsocks/password"}"
    '';
  };
}
