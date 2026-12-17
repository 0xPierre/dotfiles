# AI tools (role `ai`): dictation, coding agents on the LiteLLM proxy, Claude Code,
# and T3 Code (GUI driving Claude Code, plus opencode/pi which already use LiteLLM)
{ pkgs, ... }:
{
  imports = [
    ./hex.nix
    ./opencode.nix
    ./pi.nix
  ];

  home.packages = [
    pkgs.claude-code
    pkgs.t3code
  ];

  home.sessionVariables.T3CODE_TELEMETRY_ENABLED = "false";
}
