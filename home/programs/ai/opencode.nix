{ pkgs, lib, ... }:

let
  settings = {
    provider.vllm = {
      npm = "@ai-sdk/openai-compatible";
      name = "vLLM (local)";
      options.baseURL = "http://100.99.114.73:18020/v1";
      models."qwen3.8-27b" = {
        name = "Qwen3.8 27B";
        limit = {
          context = 150000;
          output = 16384;
        };
      };
    };
    model = "vllm/qwen3.8-27b";
  };

  # Sandboxes can't see ~/.config (nor its /nix/store symlinks), so the same
  # settings are passed inline. One-time: sbx policy allow network 100.99.114.73:18020
  sbx-opencode = pkgs.writeShellScriptBin "sbx-opencode" ''
    export OPENCODE_CONFIG_CONTENT=${lib.escapeShellArg (builtins.toJSON settings)}
    exec sbx run -e OPENCODE_CONFIG_CONTENT opencode "$@"
  '';
in
{
  programs.opencode = {
    enable = true;
    inherit settings;
  };

  home.packages = [ sbx-opencode ];
}
