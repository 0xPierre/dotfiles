# Dev environments, enter with `nix develop .#<name>`
# or `use flake ~/Documents/Projects/dotfiles#<name>` in a project's .envrc
{ pkgs }:
let
  # soapyuhd fails against UHD 4.11, drop once nixpkgs ships SoapyUHD >= 0.4.2
  # and a UHD with EttusResearch/uhd@7a44637:
  # - {rx,tx}_streamer::get_stream_info() became pure virtual (SoapyUHD#78)
  # - UHD forgot to install uhd/utils/log_add_impl.hpp, which log_add.hpp includes
  sdrPkgs = pkgs.extend (
    _final: prev: {
      soapyuhd = prev.soapyuhd.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [
          (prev.fetchpatch {
            url = "https://github.com/pothosware/SoapyUHD/commit/3a97da9401ae245e8a604af5e1e0dbb044569f0a.patch";
            hash = "sha256-BsRlWXNjY+vyYR4CouVuTCAEL4HTsYhmcNAcH9pff4k=";
          })
        ];
        buildInputs = old.buildInputs ++ [
          (prev.runCommand "uhd-missing-headers" { } ''
            install -Dm644 ${prev.uhd.src}/host/include/uhd/utils/log_add_impl.hpp \
              $out/include/uhd/utils/log_add_impl.hpp
          '')
        ];
      });

      # gnuradio then has to be built locally (it links soapyuhd) and the
      # statistical qa_fastnoise test is flaky (variance 1.993 vs 2 +/- 0.005)
      gnuradio = prev.gnuradio.override {
        unwrapped = prev.gnuradio.unwrapped.overrideAttrs (old: {
          preCheck = (old.preCheck or "") + ''
            export ARGS="-E qa_fastnoise"
          '';
        });
      };
      # derived from gnuradio but doesn't use soapyuhd: keep the cached build
      inherit (pkgs) gnuradioMinimal;
    }
  );
in
{
  sdr = import ./sdr.nix { pkgs = sdrPkgs; };
}
