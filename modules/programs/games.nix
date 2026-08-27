{ config, lib, pkgs, ... }: 

let
  cfg = config.modules.programs.games;
in

{
  options.modules.programs.games = {
    enable = lib.mkEnableOption "games and gaming platforms installation and configuration";
  };

  config = lib.mkIf cfg.enable {
    users.groups.input.members = [ "qemu-libvirtd" ];

    virtualisation.libvirtd = {
      enable = true;
      qemu.verbatimConfig = ''
        cgroup_device_acl = [
          "/dev/null", "/dev/full", "/dev/zero",
          "/dev/random", "/dev/urandom",
          "/dev/ptmx", "/dev/kvm", "/dev/kqemu",
          "/dev/rtc", "/dev/hpet", "/dev/sev",
          # Твоя клавиатура ASUS
          "/dev/input/by-id/usb-ASUSTeK_ROG_STRIX_SCOPE_RX-event-kbd",
          # Твоя оптическая мышь
          "/dev/input/by-id/usb-30fa_USB_Optical_Mouse-event-mouse"
        ]
      '';
    };
    
    environment.systemPackages = with pkgs; [
      (prismlauncher.override {
        jdks = [
          temurin-bin-25
          temurin-bin-21
          temurin-bin-17
          temurin-bin-8
        ];
      })
      
      # Пакеты Steam и Wine (Убрали gamescope и steam отсюда)
      gamescope-wsi

      # wine
      wineWow64Packages.stable
      wine64
      libkrb5
      winetricks
      wineWow64Packages.waylandFull
    ];

    # === Настройки игровых программ ===
    programs = {
      steam = {
        enable = true;
        gamescopeSession.enable = true;      
        remotePlay.openFirewall = true;
        dedicatedServer.openFirewall = true;
        extraCompatPackages = with pkgs; [
          proton-ge-bin
          vpl-gpu-rt
        ];
      };

      gamemode.enable = true;

      gamescope = {
        enable = false;
        capSysNice = true;
      };
    };

    # === Переменные окружения ===
    environment.sessionVariables = {
      DOTNET_ROOT = "${pkgs.dotnet-sdk}/share/dotnet";

      XKB_DEFAULT_LAYOUT = "us,ru";
      XKB_DEFAULT_OPTIONS = "grp:alt_shift_toggle";  
    };
  };
}
