{ config, lib, pkgs, ... }: 

let
  cfg = config.modules.programs.browsers;
in

{
  options.modules.programs.browsers = {
    enable = lib.mkEnableOption "browsers installation and configuration";
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      firefox
      chromium
    ];

    programs = {
      chromium = {
        enable = true;
        
        homepageLocation = "https://nixos.org";

        extensions = [
          "cjpalhdlnbpafiamejdnhcphjbkeiagm" # uBlock Origin
          "eimadpbcbfnmbkopoojfekhnkhdbieeh" # Dark Reader
          "ocfbfclgfffbclmbfbfennoafhbogmfb" # TWP - Translate Web Pages
          "dbepclidomcomjjcjiconbcojgoaocid" # Vimium 
        ];

        extraOpts = {
          "BrowserSignin" = 1; 

          "RestoreOnStartup" = 4; 
          "RestoreOnStartupURLs" = [ "https://duckduckgo.com" ];

          "SyncDisabled" = 1;
          "PasswordManagerEnabled" = 0;
          "SpellcheckEnabled" = 1;
          "SpellcheckLanguage" = [ "ru" "en-US" ];
        };
      };
    };
  };
}
