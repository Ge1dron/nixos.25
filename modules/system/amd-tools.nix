{ config, lib, pkgs, ... }: 

let
  cfg = config.modules.system.amd-tools;
in
{
  options.modules.system.amd-tools = {
    enable = lib.mkEnableOption "AMD GPU and tools configuration";
  };

  config = lib.mkIf cfg.enable {
    hardware.graphics = {
      enable = true;
      enable32Bit = true;
      
      extraPackages = with pkgs; [
        rocmPackages.clr.icd
      ];
      
      # driversi686Linux.amdvlk тоже удален, оставляем пустым или убираем блок, 
      # так как 32-битный RADV подтягивается автоматически через enable32Bit = true.
    };
  
    services.xserver.videoDrivers = [ "amdgpu" ];
  
    boot.initrd.kernelModules = [ "amdgpu" ];

    environment.systemPackages = with pkgs; [
      vulkan-tools
      clinfo
    ];
  };
}