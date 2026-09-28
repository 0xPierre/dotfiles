{ pkgs }:

pkgs.mkShell {
  name = "sdr";

  packages = with pkgs; [
    gnuradio # includes gnuradio-companion
  ];
}
