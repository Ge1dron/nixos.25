{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.modules.programs.ai;

  ollamaModels = [
    # models deepseek
    "deepseek-r1:1.5b"
    "deepseek-r1:8b"
    "deepseek-r1:32b"
    "t1c/deepseek-math-7b-rl:Q4"
    "deepseek-coder:6.7b"
    "deepseek-coder:33b"
    # model OpenAI
    "gpt-oss:20b"
    "openchat:7b"
    # model Meta
    "llama3.2:3b"
    # model Mistral
    "mathstral:7b"
    # models google
    "bjoernb/gemma4-e2b-think:latest"
    "gemma4:e4b"
    "gemma3:12b"
    "gemma4:26b"
    "gemma4:31b"
    "translategemma:4b"
    "translategemma:27b"
    # Alibaba models
    "qwen3.5:9b"
    "qwen3.5:27b"
    "qwen3-vl:2b"
    "qwen3-vl:4b"
    "qwen3-vl:8b"
    "qwen3-vl:30b"
    "qwen2.5-coder:0.5b"
    "qwen2.5-coder:1.5b"
    "qwen2.5-coder:7b"
    "qwen2.5-coder:14b"
    # IBM models
    "ibm/granite4.0-preview:tiny-instruct-f16"
    # uncuncensored models
    "satgeze/gemma4-26b-uncensored-1m:latest"
    "dolphin-mistral:7b"
    "wizardlm-uncensored:13b"
    "llama2-uncensored:7b"
    "wissembijaui/qween-coder:latest"
    "dolphincoder:15b"
    "gurubot/gpt-oss-derestricted:20b"
    "aia/DeepSeek-R1-Distill-Qwen-32B-Uncensored-i1:latest"
    "thirdeyeai/DeepSeek-R1-Distill-Qwen-7B-uncensored:Q8_0"
  ];
in
{
  options.modules.programs.ai-nvidia.enable = lib.mkEnableOption "AI stack for NVidia";

  config = lib.mkIf config.modules.programs.ai-nvidia.enable {
    environment.variables = {
      OLLAMA_MODELS = "/nix/.ollama/models";
    };

    users.users.open-webui = {
      isSystemUser = true;
      group = "open-webui";
    };
    users.groups.open-webui = { };

    services.open-webui = {
      enable = true;
      host = "127.0.0.1";
      port = 8080;
      stateDir = "/nix/open-webui";
      environment = {
        ENABLE_SIGNUP = "False";
        WEBUI_AUTH = "False";
        OLLAMA_BASE_URL = "http://127.0.0.1:11434";
      };
    };

    # 2. Переопределяем настройки systemd
    systemd.services.open-webui = {
      serviceConfig = {
        # Отключаем магию динамического пользователя
        DynamicUser = lib.mkForce false;
        User = "open-webui";
        Group = "open-webui";

        StateDirectory = lib.mkForce "";
        ReadWritePaths = [ "/nix/open-webui" ];
      };
    };

    services.ollama = {
      enable = true;
      package = pkgs.ollama-cuda;
      home = "/nix/.ollama";
      environmentVariables = {
        OLLAMA_NUM_PARALLEL = "2";
      };
      loadModels = ollamaModels;
    };

    systemd.services.ollama = {
      serviceConfig = {
        TimeoutStartSec = "60s";
        StateDirectory = lib.mkForce "";
        ReadWritePaths = [ "/nix/.ollama" ];
      };
    };
  };
}
