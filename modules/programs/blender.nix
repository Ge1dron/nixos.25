{ config, lib, pkgs, ... }:

with lib;

let
  cfg = config.custom.blender;
in
{
  options.custom.blender = {
    enable = mkEnableOption "Blender with GPU support";
    nvidia = {
      enable = mkEnableOption "NVIDIA CUDA support";
      optix = mkEnableOption "NVIDIA OptiX";
    };
    amd = {
      enable = mkEnableOption "AMD HIP support";
    };
  };

  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      blender  # ← Просто устанавливаем blender без override
    ];

    environment.variables = {
      CUDA_PATH = mkIf cfg.nvidia.enable "${pkgs.cudatoolkit}";
      HIP_PATH = mkIf cfg.amd.enable "${pkgs.rocmPackages.hip}";
    };
  };
}
