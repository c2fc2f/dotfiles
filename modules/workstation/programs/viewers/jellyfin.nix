{ pkgs, username, ... }:

{
  home-manager.users.${username} = {
    home.packages = [ pkgs.jellyfin-desktop ];
  };
}
