{
  custom.secrets.sisyphus.enable = true;

  sops.secrets = {
    "ataccotheque/jwt/secret".sopsFile = ./secrets.yaml;
    "ataccotheque/meilisearch/masterKey".sopsFile = ./secrets.yaml;
  };
}
