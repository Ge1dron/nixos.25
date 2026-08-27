{ config, lib, pkgs, ... }:

let
  cfg = config.modules.programs.lang;
in

{
  options.modules.programs.lang = {
    enable = lib.mkEnableOption "install programming languages ​​here";
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs;  [
      nodejs_24
      ruby
    
      # Компиляторы и среды для матана
      gfortran13
      octave
      octaveFull
    
      # Компиляторы для низкого уровня программирования
      gdb
      gcc
      gnumake
      cmake
      pkg-config
      
      avra
      arduino-ide
      arduino-cli
      avrdude      
      
      # Веб разработка
      hugo
      go
      caddy
    ];
  };
}