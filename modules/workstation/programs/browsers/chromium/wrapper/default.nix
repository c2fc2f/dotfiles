{
  username,
  pkgs,
  lib,
  config,
  hostHeader,
  hosts,
  ...
}:
let
  inherit (config.home-manager.users.${username}.xdg) configHome;

  webapp = [
    {
      name = "Youtube";
      url = "https://www.youtube.com";
      ramProfile = true;
      extensions = with pkgs.custom.chromium; [
        ublock-origin
        sponsor-block
      ];
    }
    {
      name = "Figma";
      url = "https://figma.com";
    }
    {
      name = "Gemini";
      url = "https://gemini.google.com";
    }
    {
      name = "Claude";
      url = "https://claude.ai";
    }
    {
      name = "ChatGPT";
      url = "https://chatgpt.com";
    }
    {
      name = "SAGAI";
      url = hosts.${hostHeader}.services.librechat.env.DOMAIN_CLIENT;
    }
  ];

  makeWrapper =
    app:
    let
      id = lib.toLower app.name;
      ramProfile = app.ramProfile or false;
      chromium = lib.getExe pkgs.unstable.ungoogled-chromium;

      flags = [
        "--app=${app.url}"
        "--process-per-site"
        "--renderer-process-limit=1"
        "--no-pings"
        "--disable-cache"
        "--disk-cache-size=1"
        "--media-cache-size=1"
        "--disk-cache-dir=/dev/null"
        "--disable-application-cache"
        "--disable-gpu-shader-disk-cache"
      ]
      ++ lib.optional (
        app ? extensions && builtins.length app.extensions > 0
      ) "--load-extension=${lib.concatStringsSep "," app.extensions}"
      ++ (app.extraFlags or [ ]);

      flagsString = lib.escapeShellArgs flags;

      launcher = pkgs.writeShellScript "webapp-${id}" (
        if ramProfile then
          ''
            set -u
            templateDir="${configHome}/chromium-${id}-template"
            runtimeDir="''${XDG_RUNTIME_DIR:?XDG_RUNTIME_DIR is not set}"

            wipePrivateData() {
              (
                cd "$1/Default" 2>/dev/null || exit 0
                rm -rf \
                  "Cookies" "Cookies-journal" "Network" \
                  "History" "History-journal" "Visited Links" \
                  "Top Sites" "Favicons" "Shortcuts" \
                  "Login Data" "Web Data" \
                  "Local Storage" "Session Storage" "Sessions" \
                  "IndexedDB" "Service Worker" "File System" "databases" \
                  "Cache" "Code Cache" "GPUCache"
              )
            }

            if [ "''${1:-}" = "--setup" ] || [ ! -d "$templateDir/Default" ]; then
              mkdir -p "$templateDir"
              trap 'wipePrivateData "$templateDir"' EXIT
              ${chromium} --user-data-dir="$templateDir" ${flagsString}
            else
              profileDir="$(mktemp -d -p "$runtimeDir" chromium-${id}.XXXXXX)"
              trap 'rm -rf "$profileDir"' EXIT

              cp -a "$templateDir/." "$profileDir/"
              rm -f \
                "$profileDir"/SingletonLock \
                "$profileDir"/SingletonSocket \
                "$profileDir"/SingletonCookie

              ${chromium} --user-data-dir="$profileDir" ${flagsString}
            fi
          ''
        else
          ''
            exec ${chromium} --user-data-dir="${configHome}/chromium-${id}" ${flagsString}
          ''
      );
    in
    pkgs.makeDesktopItem {
      name = id;
      desktopName = app.name;
      exec = "${launcher}";
      icon = "${./assets/${id}.svg}";
      comment = "Launch ${app.name} in standalone window";
      actions = lib.optionalAttrs ramProfile {
        setup = {
          name = "Edit extension settings";
          exec = "${launcher} --setup";
        };
      };
    };
in
{
  nixpkgs.overlays = [ (import ./_extensions) ];

  home-manager.users.${username} = {
    home.packages = map makeWrapper webapp;
  };
}
