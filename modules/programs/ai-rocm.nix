{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.modules.programs.ai;
  ollamaModels = [
    # models NVIDIA
    "nemotron-3.5-bolt:e4b"
    # models deepseek
    "deepseek-r1:1.5b"
    "deepseek-r1:8b"
    # model Meta
    "llama3.2:3b"
    # models google
    "bjoernb/gemma4-e2b-think:latest"
    "gemma4:e4b"
    "translategemma:4b"
    # uncuncensored models
    "gurubot/gpt-oss-derestricted:20b"
  ];
in
{
  options.modules.programs.ai-rocm.enable = lib.mkEnableOption "AI stack for AMD GPU";
  config = lib.mkIf config.modules.programs.ai-rocm.enable {
    environment.variables = {
      OLLAMA_MODELS = "/nix/.ollama/models";
    };

    users.users.open-webui = {
      isSystemUser = true;
      group = "open-webui";
    };
    users.groups.open-webui = { };

    services.open-webui = {
      enable = false;
      host = "127.0.0.1";
      port = 8080;
      stateDir = "/nix/open-webui";
      environment = {
        ENABLE_SIGNUP = "False";
        WEBUI_AUTH = "False";
        OLLAMA_BASE_URL = "http://127.0.0.1:11434";
      };
    };

    systemd.services.open-webui = {
      serviceConfig = {
        DynamicUser = lib.mkForce false;
        User = "open-webui";
        Group = "open-webui";

        StateDirectory = lib.mkForce "";
        ReadWritePaths = [ "/nix/open-webui" ];
      };
    };

    services.ollama = {
      enable = true;
      package = pkgs.ollama-rocm;
      home = "/nix/.ollama";
      environmentVariables = {
        OLLAMA_NUM_PARALLEL = "2";

        HSA_OVERRIDE_GFX_VERSION = "11.0.0";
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
