{ config, pkgs, ... }:

{
  imports = [
    ./amd-tools.nix
    ./grub.nix
    ./networks.nix
    ./nix-ld.nix
    ./nvidia.nix
  ];
  
  modules.system = {
    amd-tools.enable = true;
    grub.enable = true;
    networks.enable = true;
    nix-ld.enable = true;
    nvidia.enable = false;
  };
}
