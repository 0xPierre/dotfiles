{ pkgs }:

let
  python = pkgs.python3;
  soapyPy = python.pkgs.soapysdr-with-plugins;

  gqrx = pkgs.gqrx.overrideAttrs (old: {
    buildInputs = map (
      p:
      if (p.pname or "") == "gr-osmosdr" then
        p.override {
          features.uhd = false;
          soapysdr-with-plugins = pkgs.soapysdr-with-plugins.override { soapyuhd = pkgs.emptyDirectory; };
        }
      else
        p
    ) old.buildInputs;
  });
in
pkgs.mkShell {
  name = "sdr";

  packages = with pkgs; [
    libbladeRF
    soapysdr-with-plugins
    gqrx
    sdrpp
    gnuradio
    rtl-sdr
    urh
    rtl_433
    inspectrum

    python
    uv
  ];

  UV_PYTHON = "${python}/bin/python3";
  UV_PYTHON_DOWNLOADS = "never";
  UV_PYTHON_PREFERENCE = "only-system";

  PYTHONPATH = "${soapyPy}/${python.sitePackages}";

  LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath [
    pkgs.libbladeRF
    pkgs.stdenv.cc.cc.lib
    pkgs.zlib
    pkgs.wayland
  ];

  shellHook = ''
    for sp in .venv/lib/python*/site-packages; do
      [ -d "$sp" ] && echo "${soapyPy}/${python.sitePackages}" > "$sp/nix-soapysdr.pth"
    done
    export QT_PLUGIN_PATH="${pkgs.libsForQt5.qtbase.bin}/${pkgs.libsForQt5.qtbase.qtPluginPrefix}:${pkgs.libsForQt5.qtwayland.bin}/${pkgs.libsForQt5.qtbase.qtPluginPrefix}''${QT_PLUGIN_PATH:+:$QT_PLUGIN_PATH}"
  '';
}
