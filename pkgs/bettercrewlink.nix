# BetterCrewLink: proximity voice chat for Among Us, from the official Linux AppImage.
# Not in nixpkgs. To update: take the new release from
# https://github.com/OhMyGuus/BetterCrewLink/releases, bump `version` and set
# `hash = lib.fakeHash;` to get the new hash.
#
# It reads the game's memory (/proc/<pid>/maps, process_vm_readv), so it is
# patched to run on the host instead of through appimageTools.wrapType2: in the
# wrapper's bubblewrap user namespace the kernel refuses access to the game,
# which lives in another user namespace (umu/pressure-vessel). On the host it
# owns the game's namespace, so kernel.yama.ptrace_scope = 1 lets it through.
{
  lib,
  stdenv,
  appimageTools,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  alsa-lib,
  at-spi2-atk,
  cairo,
  cups,
  dbus,
  expat,
  glib,
  gtk3,
  libdrm,
  libgbm,
  libGL,
  libpulseaudio,
  libxkbcommon,
  nspr,
  nss,
  pango,
  systemd,
  xorg,
}:

let
  pname = "bettercrewlink";
  version = "3.2.2";

  src = fetchurl {
    url = "https://github.com/OhMyGuus/BetterCrewLink/releases/download/v${version}/Better-CrewLink-${version}.AppImage";
    hash = "sha256-QDhm1mv7O2sAcH8X4GnEek7Fxz/UX59Gzh7i8YVocAA=";
  };
in
stdenv.mkDerivation {
  inherit pname version;

  src = appimageTools.extract { inherit pname version src; };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    alsa-lib
    at-spi2-atk
    cairo
    cups
    dbus
    expat
    glib
    gtk3
    libdrm
    libgbm
    libxkbcommon
    nspr
    nss
    pango
    stdenv.cc.cc.lib
    xorg.libX11
    xorg.libXcomposite
    xorg.libXdamage
    xorg.libXext
    xorg.libXfixes
    xorg.libXrandr
    xorg.libxcb
  ];

  # dlopen()ed by Chromium at runtime
  runtimeDependencies = [
    libGL
    libpulseaudio
    systemd
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib $out/bin $out/share/applications
    cp -r . $out/lib/${pname}
    rm -rf $out/lib/${pname}/{usr,.DirIcon,${pname}.png,AppRun}

    makeWrapper $out/lib/${pname}/${pname} $out/bin/${pname} \
      --add-flags --no-sandbox

    install -Dm444 ${pname}.desktop $out/share/applications/${pname}.desktop
    substituteInPlace $out/share/applications/${pname}.desktop \
      --replace-fail 'Exec=AppRun --no-sandbox' 'Exec=${pname}'
    cp -r usr/share/icons $out/share/

    runHook postInstall
  '';

  meta = {
    description = "Free, open, Among Us proximity voice chat";
    homepage = "https://github.com/OhMyGuus/BetterCrewLink";
    license = lib.licenses.gpl3Only;
    mainProgram = pname;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
