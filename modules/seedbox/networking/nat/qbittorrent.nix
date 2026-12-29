{
  lib,
  config,
  hostName,
  hostHeader,
  hosts,
  ...
}:
let
  inherit (config.custom.vpn.servers.${hostName}.address.private)
    ipv4
    ipv6
    ;
  inherit (config.custom.vpn.users.${hostHeader}) suffix;

  port =
    hosts.${hostHeader}.services.qbittorrent.serverConfig.BitTorrent.Session.Port;
in
{
  networking.nat = {
    enable = true;

    forwardPorts = [
      {
        sourcePort = port;
        proto = "tcp";
        destination = "${ipv4}${suffix}:${toString port}";
      }
      {
        sourcePort = port;
        proto = "udp";
        destination = "${ipv4}${suffix}:${toString port}";
      }
    ]
    ++ (lib.optionals (ipv6 != null) [
      {
        sourcePort = port;
        proto = "tcp";
        destination = "[${ipv6}${suffix}]:${toString port}";
      }
      {
        sourcePort = port;
        proto = "udp";
        destination = "[${ipv6}${suffix}]:${toString port}";
      }
    ]);
  };

  networking.firewall = {
    allowedTCPPorts = [ port ];
    allowedUDPPorts = [ port ];
  };
}
