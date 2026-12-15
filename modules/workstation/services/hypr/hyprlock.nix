{
  pkgs,
  lib,
  username,
  ...
}:

{
  fonts.packages = with pkgs; [ nerd-fonts.jetbrains-mono ];

  home-manager.users.${username} = { config, ... }: {
    programs.hyprlock = {
      enable = true;

      settings = {
        general = {
          disable_loading_bar = true;
          hide_cursor = true;
          grace = 0;
          no_fade_in = false;
        };

        background = [
          {
            monitor = "";
            path = "${./assets/background.jpg}";
            blur_passes = 3;
            blur_size = 5;
            noise = 0.0117;
            contrast = 0.8916;
            brightness = 0.75;
            vibrancy = 0.1696;
          }
        ];

        label = [
          {
            monitor = "";
            text = "$TIME";
            color = "rgba(205, 214, 244, 0.9)";
            font_size = 64;
            font_family = "JetBrainsMono Nerd Font";
            position = "0, 145";
            halign = "center";
            valign = "center";
          }
          {
            monitor = "";
            text = "$PAMPROMPT";
            color = "rgba(205, 214, 244, 0.85)";
            font_size = 16;
            font_family = "JetBrainsMono Nerd Font";
            position = "0, 55";
            halign = "center";
            valign = "center";
          }
        ];

        input-field = [
          {
            monitor = "";
            size = "280, 50";
            outline_thickness = 2;
            dots_size = 0.25;
            dots_spacing = 0.35;
            dots_center = true;
            dots_rounding = -1;

            outer_color = "rgb(cdd6f4)";
            inner_color = "rgba(0, 0, 0, 0.35)";
            font_color = "rgb(cdd6f4)";
            check_color = "rgb(cc8822)";
            fail_color = "rgb(f38ba8)";

            fade_on_empty = false;
            placeholder_text = ''
              <span foreground="##cdd6f480">PIN / Password...</span>
            '';
            fail_text = "<i>$FAIL <b>($ATTEMPTS)</b></i>";
            rounding = -1;

            position = "0, 0";
            halign = "center";
            valign = "center";
          }
        ];
      };
    };

    systemd.user.services.hyprlock = {
      Unit = {
        Description = "Screen locker for Wayland (hyprlock)";
        Documentation = [ "man:hyprlock(1)" ];
        Before = [ "sleep.target" ];
        PartOf = [ "lock.target" ];
        After = [ "lock.target" ];
        OnSuccess = [ "unlock.target" ];
      };
      Service = {
        Type = "simple";
        ExecStart = lib.getExe config.programs.hyprlock.package;
        Restart = "on-failure";
      };
      Install = {
        WantedBy = [ "lock.target" ];
      };
    };
  };

  services.systemd-lock-handler.enable = true;

  security.pam.services.hyprlock = {
    u2fAuth = true;
    rules.auth.wait-enter = {
      order = 100;
      control = "requisite";
      modulePath = "${pkgs.linux-pam}/lib/security/pam_exec.so";
      args = [
        "quiet"
        "expose_authtok"
        "${pkgs.writeShellScript "pam-wait" "exit 0"}"
      ];
    };
  };
}
