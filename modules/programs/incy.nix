{
  config,
  pkgs,
  lib,
  ...
}:

let
  cfg = config.modules.programs.incy;

  incy-client = pkgs.stdenv.mkDerivation rec {
    pname = "incy-client";
    version = "3.9.0";

    src = pkgs.fetchurl {
      url = "https://github.com/INCY-DEV/incy-platforms/releases/download/desktop-v${version}/incy-linux-x64-portable.zip";
      # Подставь SRI-хеш из команды ниже.
      hash = "sha256-ZfxrP9E6t/MkmY2WHuiOO0xGaxUpKBX6zZDp+ny+AgU=";
    };

    nativeBuildInputs = with pkgs; [
      unzip
      autoPatchelfHook
      makeWrapper
    ];

    buildInputs = with pkgs; [
      glib
      nss
      nspr
      atk
      at-spi2-atk
      cups
      dbus
      libdrm
      gtk3
      alsa-lib
      mesa
      pango
      cairo
      libxkbcommon
      libX11
      libXcomposite
      libXdamage
      libXext
      libXfixes
      libXrandr
      libxcb
      libXtst
      libXScrnSaver
    ];

    installPhase = ''
      runHook preInstall

      mkdir -p "$out/lib/incy" "$out/bin" "$out/share/applications"
      cp -r ./* "$out/lib/incy/"

      chmod +x "$out/lib/incy/bin/incy"
      makeWrapper "$out/lib/incy/bin/incy" "$out/bin/incy"

      cat > "$out/share/applications/incy.desktop" <<EOF
      [Desktop Entry]
      Name=INCY
      Exec=$out/bin/incy
      Terminal=false
      Type=Application
      Icon=$out/lib/incy/lib/incy.png
      Categories=Network;
      EOF

      runHook postInstall
    '';

    meta = {
      description = "INCY proxy client";
      platforms = [ "x86_64-linux" ];
    };
  };
in
{
  options.modules.programs.incy.enable = lib.mkEnableOption "INCY client";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ incy-client ];
  };
}
