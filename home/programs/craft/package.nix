# One ArtCraft app (github.com/storytold) from its official release AppImage.
# Adapted from github:ipeglin/artcraft-nix, vendored so the only trust root is
# upstream's release + the sha256 GitHub published for it.
#
# The AppImages are a Rust binary (plus a `-cli` companion) linked against
# glibc/libgcc/ALSA that dlopen()s its graphics stack, so the payload is
# extracted and autoPatchelf'd with that set on the RPATH.
{
  lib,
  stdenv,
  fetchurl,
  appimageTools,
  autoPatchelfHook,
  makeWrapper,
  alsa-lib,
  dbus,
  libGL,
  vulkan-loader,
  wayland,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxkbcommon,
  # app-specific
  pname,
  version,
  hash,
}:

stdenv.mkDerivation {
  inherit pname version;

  src = appimageTools.extract {
    inherit pname version;
    src = fetchurl {
      url = "https://github.com/storytold/${pname}/releases/download/v${version}/${pname}-${version}-linux-x86_64.AppImage";
      inherit hash;
    };
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];
  buildInputs = [
    stdenv.cc.cc.lib
    alsa-lib
  ];
  runtimeDependencies = [
    dbus
    libGL
    vulkan-loader
    wayland
    libx11
    libxcb
    libxcursor
    libxi
    libxkbcommon
  ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 -t $out/bin usr/bin/*
    if [ -d usr/share ]; then cp -r usr/share $out/share; fi
    runHook postInstall
  '';

  # Some apps preflight libraries with `ldconfig -p`, which can't see the RPATH.
  postFixup = ''
    for bin in $out/bin/*; do
      var="$(basename "$bin" | tr 'a-z-' 'A-Z_')_SKIP_LIB_CHECK"
      if grep -qa "$var" "$bin"; then
        wrapProgram "$bin" --set-default "$var" 1
      fi
    done
  '';

  meta = {
    homepage = "https://github.com/storytold/${pname}";
    license = with lib.licenses; [
      mit
      asl20
    ];
    mainProgram = pname;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
