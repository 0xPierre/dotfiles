{
  self,
  inputs,
  ...
}:
{
  imports = [
    ./specialisations.nix
    ./terminal
    inputs.nix-index-db.homeModules.nix-index
    self.modules.theme
  ];

  home = {
    username = "pi";
    homeDirectory = "/home/pi";
    stateVersion = "26.05";
    extraOutputsToInstall = [
      "doc"
      "devdoc"
    ];
  };
}
