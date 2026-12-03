# Self-hosted LiteLLM proxy shared by opencode and Zed (plain data, not a module).
# Same host as vLLM; fronts the same Qwen model with thinking on/off variants.
{
  baseURL = "http://100.99.114.73:4000/v1";
  apiKey = "REDACTED";
  models = [
    {
      id = "qwen3.8-tc.thinking";
      name = "Qwen3.8 27B (thinking)";
      context = 150000;
      output = 32768;
    }
    {
      id = "qwen3.8-tc.no-thinking";
      name = "Qwen3.8 27B (no thinking)";
      context = 150000;
      output = 32768;
    }
  ];
}
