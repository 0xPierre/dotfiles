{
  description = "Pix's Fleet";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    # Must match the nixpkgs release above
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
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
      homeImports = import ./home/profiles;

      # Shared with every NixOS and home-manager module
      args = {
        inherit self inputs;
        user = "pi";
        palette = import ./modules/palette.nix;
        tailnet = import ./modules/tailnet.nix;
      };
    in
    {
      formatter.${system} = pkgs.nixfmt-tree;

      checks.${system}.lint =
        pkgs.runCommand "lint"
          {
            nativeBuildInputs = with pkgs; [
              deadnix
              nixfmt
              statix
            ];
          }
          ''
            cd ${self}
            deadnix --fail .
            statix check .
            nixfmt --check $(find . -name '*.nix')
            touch $out
          '';

      devShells.${system} = import ./devshells { inherit pkgs; };

      nixosConfigurations.pixos = nixpkgs.lib.nixosSystem {
        specialArgs = args;
        modules = [
          ./hosts/pixos
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = args;
            home-manager.users.${args.user}.imports = homeImports."pi@pixos";
          }
        ];
      };
    };
}
