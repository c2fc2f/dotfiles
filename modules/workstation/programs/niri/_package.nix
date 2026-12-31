{
  nix-wrapper,
  niri,
  focal,
  lib,
  pkgs,
  username,
  hosts,
  hostHeader,
  ...
}:
nix-wrapper.wrappers.niri.wrap {
  inherit pkgs;

  package = niri.packages.${pkgs.stdenv.hostPlatform.system}.default;

  runtimePkgs = with pkgs; [ xwayland-satellite ];

  settings = {
    prefer-no-csd = { };

    input = {
      keyboard = {
        xkb.layout = "fr";
        numlock = true;
      };
    };

    binds = {
      "Mod+Return".spawn = lib.getExe pkgs.kitty;

      "Mod+Shift+Q".close-window = { };
      "Mod+X".maximize-column = { };
      "Mod+F".fullscreen-window = { };
      "Mod+Shift+F".toggle-windowed-fullscreen = { };
      "Mod+Space".toggle-window-floating = { };
      "Mod+C".center-column = { };

      "Mod+Left".focus-column-left = { };
      "Mod+Right".focus-column-right = { };
      "Mod+Up".focus-window-up = { };
      "Mod+Down".focus-window-down = { };

      "Mod+Shift+Left".move-column-left = { };
      "Mod+Shift+Right".move-column-right = { };
      "Mod+Shift+Up".move-window-up = { };
      "Mod+Shift+Down".move-window-down = { };

      "Mod+ampersand".focus-workspace = "browser";
      "Mod+eacute".focus-workspace = "dotfiles";
      "Mod+quotedbl".focus-workspace = "_w3";
      "Mod+apostrophe".focus-workspace = "_w4";
      "Mod+parenleft".focus-workspace = "_w5";
      "Mod+minus".focus-workspace = "_w6";
      "Mod+egrave".focus-workspace = "_w7";
      "Mod+underscore".focus-workspace = "_w8";
      "Mod+ccedilla".focus-workspace = "entertainment";
      "Mod+agrave".focus-workspace = "chat";
      "Mod+S".spawn = lib.getExe (
        pkgs.writeShellApplication {
          name = "toggle-magic";
          runtimeInputs = with pkgs; [ jq ];
          text = ''
            CURRENT_WS=$(niri msg --json workspaces | jq -r '.[] | select(.is_focused == true) | .name')
            if [ "$CURRENT_WS" == "magic" ]; then
              niri msg action focus-workspace-previous
            else
              niri msg action focus-workspace "magic"
            fi
          '';
        }
      );

      "Mod+Shift+ampersand".move-column-to-workspace = "browser";
      "Mod+Shift+eacute".move-column-to-workspace = "dotfiles";
      "Mod+Shift+quotedbl".move-column-to-workspace = "_w3";
      "Mod+Shift+apostrophe".move-column-to-workspace = "_w4";
      "Mod+Shift+parenleft".move-column-to-workspace = "_w5";
      "Mod+Shift+minus".move-column-to-workspace = "_w6";
      "Mod+Shift+egrave".move-column-to-workspace = "_w7";
      "Mod+Shift+underscore".move-column-to-workspace = "_w8";
      "Mod+Shift+ccedilla".move-column-to-workspace = "entertainment";
      "Mod+Shift+agrave".move-column-to-workspace = "chat";
      "Mod+Shift+S".move-column-to-workspace = "magic";

      "Print".spawn = [
        (lib.getExe focal.packages.${pkgs.stdenv.hostPlatform.system}.default)
        "image"
        "--area"
        "selection"
      ];

      # Special keys
      "xf86monbrightnessup".spawn = [
        (lib.getExe pkgs.brightnessctl)
        "set"
        "10%+"
      ];
      "xf86monbrightnessdown".spawn = [
        (lib.getExe pkgs.brightnessctl)
        "set"
        "10%-"
      ];
      "xf86audioraisevolume".spawn = [
        (lib.getExe pkgs.pamixer)
        "-i"
        "5"
      ];
      "xf86audiolowervolume".spawn = [
        (lib.getExe pkgs.pamixer)
        "-d"
        "5"
      ];
      "xf86audiomute".spawn = [
        (lib.getExe pkgs.pamixer)
        "-t"
      ];

      "xf86audioplay".spawn = [
        (lib.getExe pkgs.playerctl)
        "play-pause"
      ];
      "xf86audiopause".spawn = [
        (lib.getExe pkgs.playerctl)
        "play-pause"
      ];
      "xf86audionext".spawn = [
        (lib.getExe pkgs.playerctl)
        "next"
      ];
      "xf86audioprev".spawn = [
        (lib.getExe pkgs.playerctl)
        "previous"
      ];

      "Mod+d".spawn-sh =
        "${lib.getExe' pkgs.procps "pkill"} -x rofi || rofi -show drun";

      "Mod+L".spawn = [
        (lib.getExe' pkgs.systemd "loginctl")
        "lock-session"
      ];
    };

    workspaces = {
      "browser" = { };
      "dotfiles" = { };

      "_w3" = { };
      "_w4" = { };
      "_w5" = { };
      "_w6" = { };
      "_w7" = { };
      "_w8" = { };

      "entertainment" = { };
      "chat" = { };
      "magic" = { };
    };

    spawn-at-startup = [
      [
        "kitty"
        "--class"
        "dotfiles-vim"
        "--directory"
        "/home/${username}/git/dotfiles"
        "vim"
      ]
      [
        "sh"
        "-c"
        "sleep 2 && exec kitty --class dotfiles-term --directory /home/${username}/git/dotfiles"
      ]
    ];

    window-rules = [
      {
        matches = [
          { app-id = "librewolf"; }
          { app-id = "chromium-browser"; }
        ];
        open-on-workspace = "browser";
        open-maximized = true;
      }
      {
        matches = [
          { app-id = "^dotfiles-vim$"; }
          { app-id = "^dotfiles-term$"; }
        ];
        open-on-workspace = "dotfiles";
        open-maximized = false;
      }
      {
        matches = [
          { app-id = "chrome-www.youtube.com__-Default"; }
          { app-id = "org.jellyfin.JellyfinDesktop"; }
          { app-id = "spotify"; }
        ];
        open-on-workspace = "entertainment";
        open-maximized = true;
      }
      {
        matches = [
          { app-id = "vesktop"; }
          { app-id = "element"; }
          { app-id = "thunderbird"; }
          { app-id = "org.telegram.desktop"; }
          { app-id = "com.ktechpit.whatsie"; }
          { app-id = "com.teamspeak.teamspeak"; }
        ];
        open-on-workspace = "chat";
        open-maximized = true;
      }
      {
        matches = [
          { app-id = "chrome-claude.ai__-Default"; }
          {
            app-id = "chrome-${
              lib.removePrefix "https://"
                hosts.${hostHeader}.services.librechat.env.DOMAIN_CLIENT
            }__-Default";
          }
          { app-id = "chrome-gemini.google.com__-Default"; }
        ];
        open-on-workspace = "magic";
        open-maximized = true;
      }
    ];

    animations = {
      workspace-switch = {
        off = { };
      };
    };

    layout = {
      gaps = 2.5;

      focus-ring = {
        width = 2;
        active-color = "#ff69ff";
        inactive-color = "#595959";
      };
    };
  };
}
