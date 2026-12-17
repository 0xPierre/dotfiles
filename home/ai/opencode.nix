{
  pkgs,
  lib,
  litellm,
  ...
}:

let
  # apiKey is substituted by opencode when it loads the config.
  mkSettings = apiKey: {
    provider.litellm = {
      npm = "@ai-sdk/openai-compatible";
      name = "LiteLLM (local)";
      options = {
        inherit (litellm) baseURL;
        inherit apiKey;
      };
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

  settings = mkSettings "{file:~/${litellm.keyFile}}";

  # Sandboxes can't see ~/.config (nor its /nix/store symlinks), so the same
  # settings are passed inline and the key through the environment.
  # One-time: sbx policy allow network <agenty>:4000 (LiteLLM, address in
  # lib/tailnet.nix)
  sbx-opencode = pkgs.writeShellScriptBin "sbx-opencode" ''
    LITELLM_API_KEY=$(cat "$HOME/${litellm.keyFile}")
    export LITELLM_API_KEY
    export OPENCODE_CONFIG_CONTENT=${lib.escapeShellArg (builtins.toJSON (mkSettings "{env:LITELLM_API_KEY}"))}
    exec sbx run -e LITELLM_API_KEY -e OPENCODE_CONFIG_CONTENT opencode "$@"
  '';
in
{
  programs.opencode = {
    enable = true;
    inherit settings;
  };

  home.packages = [ sbx-opencode ];
}
