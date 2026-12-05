# The `base` role (see ./roles.nix). home.stateVersion is set per host.
{ inputs, user, ... }:
{
  imports = [
    ./terminal
    ./programs/editors/helix
    inputs.nix-index-db.homeModules.nix-index
  ];

  home = {
    username = user;
    homeDirectory = "/home/${user}";
  };
}
