{ username, config, ... }:

{
  system.stateVersion = config.system.nixos.release;

  nixpkgs.config.allowUnfree = true;

  home-manager.users.${username} = { config, ... }: {
    home.stateVersion = config.home.version.release;
  };
}
