# Self-hosted vLLM endpoint shared by opencode and Zed (plain data, not a module)
{
  baseURL = "http://100.99.114.73:18020/v1";
  model = {
    id = "qwen3.8-27b";
    name = "Qwen3.8 27B";
    context = 150000;
    output = 32768;
  };
}
