{
  config,
  pkgs,
  lib,
  ...
}:

with lib;

let
  cfg = config.modules.programs.kicad;
in
{
  # 1. Объявляем опции модуля (интерфейс включения)
  options.modules.programs.kicad = {
    enable = mkEnableOption "Красивый KiCad с поддержкой SPICE-симуляции";
  };

  # 2. Описываем системную конфигурацию, которая применится при enable = true;
  config = mkIf cfg.enable {

    # Установка пакетов: KiCad и движок симуляции + темы для красивого интерфейса
    environment.systemPackages = with pkgs; [
      kicad # Сам KiCad со всеми библиотеками схем и 3D-моделей
      ngspice # Движок симулятора (Multisim/Proteus style)
      orchis-theme # Современная темная тема GTK для самого приложения
      qogir-icon-theme # Стильные системные иконки
    ];

    # Необходимый демон для применения настроек GTK-интерфейса
    programs.dconf.enable = true;

    # Переменные окружения для связывания визуального стиля и симулятора
    environment.variables = {
      GTK_THEME = "Orchis-Dark"; # Принудительный темный режим
      SPICE_LIB_DIR = "${pkgs.ngspice}/share/ngspice"; # Путь к симулятору в Nix-store
    };

    # Настройка аппаратного ускорения (необходимо для плавной работы 3D-просмотрщика плат)
    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };

    # Эстетичные шрифты для схем, плат и самого интерфейса KiCad
    fonts = {
      enableDefaultPackages = true;
      packages = with pkgs; [
        inter # Красивый шрифт для элементов интерфейса
        jetbrains-mono # Моноширинный шрифт для номиналов деталей и маркировок
      ];

      fontconfig.defaultFonts = {
        sansSerif = [ "Inter" ];
        monospace = [ "JetBrains Mono" ];
      };
    };
  };
}
