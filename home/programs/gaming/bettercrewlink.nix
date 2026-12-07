# BetterCrewLink: proximity voice chat for Among Us, from the official Linux AppImage.
# Not in nixpkgs. To update: take the new release from
# https://github.com/OhMyGuus/BetterCrewLink/releases, bump `version` and set
# `hash = lib.fakeHash;` to get the new hash.
#
# It reads the game's memory with process_vm_readv, which kernel.yama.ptrace_scope = 1
# (system/core/security.nix) refuses since BetterCrewLink is not the game's parent.
{
  lib,
  appimageTools,
  fetchurl,
}:

let
  pname = "bettercrewlink";
  version = "3.2.2";

  src = fetchurl {
    url = "https://github.com/OhMyGuus/BetterCrewLink/releases/download/v${version}/Better-CrewLink-${version}.AppImage";
    hash = "sha256-QDhm1mv7O2sAcH8X4GnEek7Fxz/UX59Gzh7i8YVocAA=";
  };

  contents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraPkgs = pkgs: with pkgs; [ libpulseaudio ];

  extraInstallCommands = ''
    install -Dm444 ${contents}/${pname}.desktop $out/share/applications/${pname}.desktop
    substituteInPlace $out/share/applications/${pname}.desktop \
      --replace-fail 'Exec=AppRun' 'Exec=${pname}'
    cp -r ${contents}/usr/share/icons $out/share/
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
