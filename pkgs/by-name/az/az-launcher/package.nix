{
  lib,
  appimageTools,
  fetchzip,
}:

let
  pname = "az-launcher";
  version = "3.2.0";

  src = fetchzip {
    name = "AZ-Launcher-${version}.AppImage";
    url = "https://www.az-launcher.nz/goto/dl?arch=linux64";
    extension = "tar";
    hash = "sha256-poasnfQ0RTKCXApbpUiObrYmF2ld6f0cTdVS+HoGVPM=";
    postFetch = ''
      mv "$out/AZ-Launcher_x86_64.AppImage" "$TMPDIR/appimage"
      rm -r "$out"
      mv "$TMPDIR/appimage" "$out"
    '';
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
  };
in
appimageTools.wrapType2 rec {
  inherit pname version src;

  extraPkgs =
    pkgs: with pkgs; [
      glib
      glib-networking
      webkitgtk_4_1
      gsettings-desktop-schemas
    ];

  profile = ''
    export GIO_EXTRA_MODULES=/usr/lib/gio/modules
    export GSETTINGS_SCHEMA_DIR=/usr/share/glib-2.0/schemas

    # Work around WebKitGTK crashing with the DMABUF renderer on NVIDIA drivers
    export WEBKIT_DISABLE_DMABUF_RENDERER=1
  '';

  extraInstallCommands = ''
    install -Dm444 ${appimageContents}/az-launcher.desktop -t $out/share/applications
    cp -r ${appimageContents}/usr/share/icons $out/share
    substituteInPlace $out/share/applications/az-launcher.desktop \
      --replace-fail 'Exec=/usr/bin/AZ-Launcher' 'Exec=${meta.mainProgram}'
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Minecraft modpack launcher";
    homepage = "https://www.az-launcher.nz/";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "az-launcher";
    platforms = [ "x86_64-linux" ];
    maintainers = [ lib.maintainers.c2fc2f ];
  };
}
