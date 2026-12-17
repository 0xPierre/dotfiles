# Cap (cap.so): open-source screen recorder, from the official Linux AppImage.
# Not in nixpkgs. The URL is the CrabNebula CDN asset that
# https://cap.so/download/linux-appimage redirects to, so it is pinned to one
# version. To update: `curl -sI https://cap.so/download/linux-appimage`, take
# the new `location`, and set `hash = lib.fakeHash;` to get the new hash.
{
  lib,
  appimageTools,
  fetchurl,
}:

let
  pname = "cap";
  version = "0.6.3";

  src = fetchurl {
    url = "https://cdn.crabnebula.app/asset/01M768B4NZD7DHVSKG8TFY8QJB";
    name = "Cap-${version}.AppImage";
    hash = "sha256-+WUYRGz/u8hNiRQ9a0TKF80sMG3xJWVRu+j8WRPiNCA=";
  };

  contents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  # Screen capture goes through the xdg-desktop-portal + PipeWire.
  extraPkgs =
    pkgs: with pkgs; [
      pipewire
      libpulseaudio
      alsa-lib
      vulkan-loader
      libGL
      wayland
      libxkbcommon
      ffmpeg
    ];

  extraInstallCommands = ''
    desktop=$(find ${contents} -maxdepth 1 -name '*.desktop' | head -n1)
    if [ -n "$desktop" ]; then
      install -Dm444 "$desktop" $out/share/applications/${pname}.desktop
      sed -i 's|^Exec=[^ ]*|Exec=${pname}|' $out/share/applications/${pname}.desktop
    fi
    if [ -d ${contents}/usr/share/icons ]; then
      cp -r ${contents}/usr/share/icons $out/share/
    fi
  '';

  meta = {
    description = "Open-source screen recorder (Loom alternative)";
    homepage = "https://cap.so";
    license = lib.licenses.agpl3Only;
    mainProgram = pname;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
