{ lib, pkgs, ... }@args:
let
  # HORRIBLE SHIT I NEED TO USE FLAKE-PART !!!!!!!!!!!!!!!!!!!!!!!!!!!
  # TODO
  package = import ../../../workstation/programs/niri/_package.nix (
    args // { inherit pkgs; }
  );
in
{
  programs.niri.package = lib.mkForce (
    package.wrap {
      settings = {
        outputs = {
          "DP-2" = {
            mode = "1920x1080@60.000";
            position = _: {
              props = {
                x = -1920;
                y = 0;
              };
            };
          };
          "DP-4" = {
            mode = "2560x1440@240.000";
            focus-at-startup = { };
            position = _: {
              props = {
                x = 0;
                y = 0;
              };
            };
          };
          "HDMI-A-3" = {
            mode = "1920x1080@100.047";
            position = _: {
              props = {
                x = 2560;
                y = 0;
              };
            };
          };
          "DP-3" = {
            mode = "1920x1080@60.000";
            transform = "180";
            position = _: {
              props = {
                x = 320;
                y = -1080;
              };
            };
          };
        };

        input = {
          keyboard = {
            xkb.layout = "fr";
            numlock = true;
          };

          mouse = {
            accel-speed = -0.5;
            accel-profile = "flat";
          };
        };

        workspaces = {
          "browser".open-on-output = "DP-4";
          "dotfiles".open-on-output = "DP-4";

          "_w3".open-on-output = "DP-4";
          "_w4".open-on-output = "DP-4";
          "_w5".open-on-output = "DP-4";
          "_w6".open-on-output = "DP-4";
          "_w7".open-on-output = "DP-4";
          "_w8".open-on-output = "DP-3";

          "entertainment".open-on-output = "HDMI-A-3";
          "chat".open-on-output = "DP-2";
          "magic".open-on-output = "DP-4";
        };
      };
    }
  );
}
