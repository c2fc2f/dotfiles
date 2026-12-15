{ username, ... }:

{
  home-manager.users.${username} = {
    services.hyprpaper = {
      enable = true;

      settings = {
        splash = false;
        wallpaper = [
          {
            monitor = "";
            path = "${./assets/background.jpg}";
            fit_mode = "cover";
          }
        ];
      };
    };
  };
}
