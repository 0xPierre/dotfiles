# Self-hosted LiteLLM proxy shared by opencode, Zed, pi and omp (plain data, not a module).
# Fronts Qwen4-35B-A3B on llama.cpp (agenty, 196k context shared by 2 slots) with thinking on/off variants.
let
  tailnet = import ./tailnet.nix;
in
{
  baseURL = "http://${tailnet.agenty}:4000/v1";
  # The key stays out of the repo (and /nix/store): each tool reads this file,
  # relative to $HOME, when it runs. Create it with mode 600.
  keyFile = ".config/litellm/key";
  models = [
    {
      id = "qwen4.thinking";
      name = "Qwen4 35B-A3B (thinking)";
      context = 196608;
      output = 32768;
    }
    {
      id = "qwen4.no-thinking";
      name = "Qwen4 35B-A3B (no thinking)";
      context = 196608;
      output = 32768;
    }
  ];
}
