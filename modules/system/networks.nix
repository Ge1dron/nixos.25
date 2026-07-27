{ config, lib, pkgs, ... }:

let
  cfg = config.modules.system.networks;
in

{
  options.modules.system.networks = {
    enable = lib.mkEnableOption "networks configuration";
  };

  config = lib.mkIf cfg.enable {
    networking.networkmanager = {
      enable = true;
      ensureProfiles = {
        # Указываем путь к безопасному файлу
        environmentFiles = [ "/etc/nixos/secrets.env" ];
        profiles = {
          "Home-WiFi" = {
            connection = { id = "Home-WiFi"; type = "wifi"; };
            wifi = { 
              ssid = "TP-Link_3A00_5G"; 
            };
            wifi-security = { 
              key-mgmt = "wpa-psk"; 
              psk = "$HOME_WIFI_PASS"; # Берется из secrets.env
            };
          };
          "hacaton" = {
            connection = { id = "hacaton-WiFi"; type = "wifi"; };
            wifi = { 
              ssid = "Aqua_conference_5Ghz"; 
            };
            wifi-security = { 
              key-mgmt = "wpa-psk"; 
              psk = "$WORK_WIFI_PASS"; # Берется из secrets.env
            };
          };
        };
      };
    };

    networking.firewall = {
      enable = false;
    };

    # ==== proxy client ====
    programs = {
      throne.enable = true;
      throne.tunMode.enable = true;
    };

    # Решаем конфликт интерфейсов: 
    # заставляем throne стартовать только после того, как NM подключится к Wi-Fi.
    systemd.services.throne = {
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
    };

    services.resolved.enable = true;
    
    environment.systemPackages = with pkgs;  [
      throne
    ];
  };
}