{ pkgs, username, ... }:

{
  home-manager.users.${username} = {
    home.packages = [ pkgs.custom.az-launcher ];
  };
}
