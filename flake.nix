{
  description = "PixOS: NixOS and home-manager configuration";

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
      # Shared with every NixOS and home-manager module
      args = {
        inherit self inputs;
        user = "pi";
        theme = import ./lib/theme.nix;
        tailnet = import ./lib/tailnet.nix;
        litellm = import ./lib/litellm.nix;
      };

      # A machine is hosts/<name>/default.nix (NixOS) + hosts/<name>/home.nix
      # (home-manager), each picking roles from system/default.nix and home/default.nix.
      mkHost =
        name:
        nixpkgs.lib.nixosSystem {
          specialArgs = args;
          modules = [
            ./hosts/${name}
            home-manager.nixosModules.home-manager
            {
              networking.hostName = name;
              nixpkgs.overlays = [ self.overlays.default ];
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                extraSpecialArgs = args;
                users.${args.user}.imports = [ ./hosts/${name}/home.nix ];
              };
            }
          ];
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

      packages.${system} = import ./pkgs { inherit pkgs; };
      overlays.default = final: _prev: import ./pkgs { pkgs = final; };

      nixosConfigurations = {
        pixos = mkHost "pixos";
      };
    };
}
