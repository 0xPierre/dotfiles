{ pkgs }:

pkgs.mkShell {
  name = "sdr";

  packages = with pkgs; [
    libbladeRF              # bladeRF-cli, bibliothèque
    soapysdr-with-plugins   # SoapySDR + module bladeRF
    gqrx                    # récepteur simple pour débuter
    sdrpp                   # SDR++, alternative moderne
    gnuradio
    rtl-sdr                 # outils de la clé RTL
  ];
}
