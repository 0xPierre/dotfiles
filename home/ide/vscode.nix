{ pkgs, ... }:
{
  programs.vscode = {
    enable = true;
    package = pkgs.vscode;
    profiles.default.extensions = with pkgs.vscode-extensions; [
      ms-vscode.cpptools # required by PlatformIO
      ms-vscode.cpptools-extension-pack
      platformio.platformio-vscode-ide
    ];
  };
}
