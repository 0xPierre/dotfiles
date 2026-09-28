# Dev environments, enter with `nix develop .#<name>`
# or `use flake ~/Documents/Projects/dotfiles#<name>` in a project's .envrc
{ pkgs }:
{
  sdr = import ./sdr.nix { inherit pkgs; };
}
