{ inputs, user, ... }:
{
  imports = [
    ./terminal
    inputs.nix-index-db.homeModules.nix-index
  ];

  home = {
    username = user;
    homeDirectory = "/home/${user}";
    stateVersion = "26.11";
  };
}
