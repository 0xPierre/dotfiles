# pi (pi.dev) and oh-my-pi (omp), both pointed at the self-hosted LiteLLM proxy.
{
  pkgs,
  lib,
  litellm,
  ...
}:

let
  defaultModel = (builtins.head litellm.models).id;
  fastModel = (lib.last litellm.models).id;

  # Same provider schema for both tools. Thinking on/off is chosen by the
  # LiteLLM alias, so `reasoning` stays off and no reasoning params are sent.
  provider = {
    name = "LiteLLM (local)";
    baseUrl = litellm.baseURL;
    # "!command" is run by pi/omp at startup, so the key never hits the store.
    apiKey = "!cat ~/${litellm.keyFile}";
    api = "openai-completions";
    models = map (m: {
      inherit (m) id name;
      contextWindow = m.context;
      maxTokens = m.output;
      input = [ "text" ];
    }) litellm.models;
  };

  modelsConfig = builtins.toJSON { providers.litellm = provider; };
in
{
  home.packages = [
    pkgs.pi-coding-agent
    pkgs.omp
  ];

  # Read-only for both tools, so a store symlink is fine.
  home.file.".pi/agent/models.json".text = modelsConfig;
  # JSON is valid YAML.
  home.file.".omp/agent/models.yml".text = modelsConfig;

  # settings.json / config.yml are rewritten by the apps (TUI toggles), so only
  # the default-model keys are merged in, keeping everything else.
  home.activation.piDefaultModel = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    pi_settings="$HOME/.pi/agent/settings.json"
    run mkdir -p "$(dirname "$pi_settings")"
    [ -s "$pi_settings" ] || echo '{}' > "$pi_settings"
    tmp=$(mktemp)
    ${lib.getExe pkgs.jq} '.defaultProvider = "litellm" | .defaultModel = "${defaultModel}"' \
      "$pi_settings" > "$tmp" && run mv "$tmp" "$pi_settings"

    omp_config="$HOME/.omp/agent/config.yml"
    run mkdir -p "$(dirname "$omp_config")"
    [ -e "$omp_config" ] || touch "$omp_config"
    run ${lib.getExe pkgs.yq-go} -i '.modelRoles.default = "litellm/${defaultModel}" | .modelRoles.smol = "litellm/${fastModel}"' "$omp_config"
  '';
}
