{ pkgs, lib, ... }:

let
  vllm = import ./vllm.nix;

  settings = {
    provider.vllm = {
      npm = "@ai-sdk/openai-compatible";
      name = "vLLM (local)";
      options.baseURL = vllm.baseURL;
      models.${vllm.model.id} = {
        inherit (vllm.model) name;
        limit = { inherit (vllm.model) context output; };
      };
    };
    model = "vllm/${vllm.model.id}";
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
