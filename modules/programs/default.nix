{ config, lib, pkgs, ... }: {
  imports = [
    ./ai.nix
    ./blender.nix
    ./browsers.nix
    ./cremniy.nix
    ./codeEditors.nix
    ./games.nix
    ./git.nix
    ./lang.nix
  ];
    
  modules.programs = {
    cremniy.enable = false;
    games.enable = true;
    browsers.enable = true;
    ai.enable = true;
    git.enable = true;
    codeEditors.enable = true;
    lang.enable = true;
  };
  custom.blender = {
    enable = true;
    nvidia = {
      enable = true;
      optix = true;  
    };
    amd.enable = false;  
  };
}
