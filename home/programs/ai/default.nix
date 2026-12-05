# AI tools (role `ai`): dictation, coding agents on the LiteLLM proxy, Claude Code
{ pkgs, ... }:
{
  imports = [
    ./hex.nix
    ./opencode.nix
    ./pi.nix
  ];

  home.packages = [ pkgs.claude-code ];
}
