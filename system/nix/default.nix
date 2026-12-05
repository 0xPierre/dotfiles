{
  nixpkgs.config.allowUnfree = true;
  # geopandas 1.1.4 test suite fails on python3.14 (pyogrio/pyarrow), it's pulled in by exegol
  # TODO: drop once fixed upstream in nixpkgs
  nixpkgs.overlays = [
    (_final: prev: {
      pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
        (_pyfinal: pyprev: {
          geopandas = pyprev.geopandas.overridePythonAttrs { doCheck = false; };
        })
      ];
      # exegol 6.0.2 pins gitpython~=3.1.43 but nixpkgs ships 3.2.x
      # TODO: drop once exegol relaxes the pin upstream
      exegol = prev.exegol.overridePythonAttrs (old: {
        pythonRelaxDeps = (old.pythonRelaxDeps or [ ]) ++ [ "gitpython" ];
      });
    })
  ];
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.settings = {
    substituters = [
      "https://hyprland.cachix.org"
      "https://noctalia.cachix.org"
    ];
    trusted-substituters = [
      "https://hyprland.cachix.org"
      "https://noctalia.cachix.org"
    ];
    trusted-public-keys = [
      "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
    trusted-users = [
      "root"
      "@wheel"
    ];
  };
}
