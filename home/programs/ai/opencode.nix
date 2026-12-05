{ pkgs, lib, ... }:

let
  vllm = import ./vllm.nix;
  litellm = import ./litellm.nix;

  settings = {
    #provider.vllm = {
    #  npm = "@ai-sdk/openai-compatible";
    #  name = "vLLM (local)";
    #  options.baseURL = vllm.baseURL;
    #  models.${vllm.model.id} = {
    #    inherit (vllm.model) name;
    #    limit = { inherit (vllm.model) context output; };
    #  };
    #};
    provider.litellm = {
      npm = "@ai-sdk/openai-compatible";
      name = "LiteLLM (local)";
      options = { inherit (litellm) baseURL apiKey; };
      models = builtins.listToAttrs (
        map (m: {
          name = m.id;
          value = {
            inherit (m) name;
            limit = { inherit (m) context output; };
          };
        }) litellm.models
      );
    };
    model = "litellm/${(builtins.head litellm.models).id}";
  };

  # Sandboxes can't see ~/.config (nor its /nix/store symlinks), so the same
  # settings are passed inline. One-time: sbx policy allow network 100.99.114.73:18020
  # and 100.99.114.73:4000 (LiteLLM)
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
