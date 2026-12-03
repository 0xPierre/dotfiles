{
  description = "Pix's Fleet";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # brave was removed from nixpkgs; pinned to a known-good revision that still has it
    nixpkgs-brave.url = "github:NixOS/nixpkgs/e554fab72f81915600f3f449b786fd9af40439a5";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-db = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    uwu-colors = {
      url = "github:q60/uwu_colors";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # vicinae.url = "github:vicinaehq/vicinae";
    vicinae-extensions.url = "github:vicinaehq/extensions";

    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hyprland.url = "github:hyprwm/Hyprland";

    # `cachix` branch = latest commit already on noctalia.cachix.org.
    # No nixpkgs follows, it would change the hash and miss the cache.
    noctalia.url = "github:noctalia-dev/noctalia/cachix";

    tailray = {
      url = "github:NotAShelf/tailray";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # No binary cache: Hex compiles from source (~25 min). Its own nixpkgs
    # pin, so a nixpkgs bump here doesn't recompile it; only updating `hex` does.
    hex = {
      url = "github:anomalyco/hex";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      homeImports = import "${self}/home/profiles";
    in
    {
      modules.theme = ./modules/theme.nix;

      devShells.${system} = import ./devshells { inherit pkgs; };

      nixosConfigurations.pixos = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit self inputs; };
        modules = [
          ./hosts/pixos
          home-manager.nixosModules.home-manager
          {

            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;

            home-manager.extraSpecialArgs = {
              inherit self inputs;
            };
            home-manager.users.pi.imports = homeImports."pi@pixos";
          }
        ];
      };
    };
}
