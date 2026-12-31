{ ataccotheque, config, ... }:
let
  name = "ataccotheque";
  fullDomain = "biblio.atacc.org";
in
{
  imports = [ ataccotheque.nixosModules.default ];

  services.${name} = {
    enable = true;

    host = "127.1.20.1";
    port = 3315;

    domain = fullDomain;

    jwtSecretFile = config.sops.secrets."${name}/jwt/secret".path;

    database = {
      createLocally = true;
    };

    meilisearch = {
      createLocally = true;

      masterKeyFile =
        config.sops.secrets."${name}/meilisearch/masterKey".path;
    };
  };

  custom.services.haproxy = {
    backends = [
      {
        inherit name;
        mode = "http";
        servers =
          let
            inherit (config.services.${name}) host port;
          in
          [
            {
              name = "server1";
              addr = "${host}:${toString port}";
              check = true;
            }
          ];
      }
    ];

    maps = {
      url = [
        {
          url = fullDomain;
          backend = name;
        }
      ];
      redirect = [
        {
          url = "atacc-edu.org";
          target = "https://${fullDomain}";

          preservePath = true;
        }
      ];
    };
  };
}
