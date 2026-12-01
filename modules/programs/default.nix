{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./ai-nvidia.nix
    ./ai-rocm.nix
    ./blender.nix
    ./browsers.nix
    ./cremniy.nix
    ./codeEditors.nix
    ./incy.nix
    ./games.nix
    ./git.nix
    ./lang.nix
    ./kicad.nix
  ];

  modules.programs = {
    incy.enable = false;
    cremniy.enable = false;
    games.enable = true;
    browsers.enable = true;
    ai-nvidia.enable = false;
    ai-rocm.enable = true;
    git.enable = true;
    codeEditors.enable = true;
    lang.enable = true;
    kicad.enable = true;
  };
  custom.blender = {
    enable = true;
    nvidia = {
      enable = false;
      optix = false;
    };
    amd.enable = true;
  };
}
