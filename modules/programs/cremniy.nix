{ config, lib, pkgs, ... }:

let
  cfg = config.modules.programs.cremniy;

  cremniy-pkg = pkgs.stdenv.mkDerivation rec {
    pname = "cremniy";
    version = "0.2.0";

    src = pkgs.fetchFromGitHub {
      owner = "igmunv";
      repo = "cremniy";
      rev = "v${version}";
      hash = "sha256-63WnRUlF1cgEfaDXVD9l8e/Ql4sVMn+4XN4Yynym5Ig="; 
    };

    nativeBuildInputs = [ 
      pkgs.cmake 
      pkgs.qt6.wrapQtAppsHook 
      pkgs.qt6.qttools 
    ];
    
    buildInputs = [ 
      pkgs.qt6.qtbase 
      pkgs.qt6.qtsvg 
    ];

    cmakeFlags = [ "-DCMAKE_BUILD_TYPE=Release" ];
    cmakeDir = "../src";

    meta = with lib; {
      description = "Low-level IDE (Hex, Disasm, Code editor)";
      homepage = "https://github.com/igmunv/cremniy";
      license = licenses.gpl3Only;
      platforms = platforms.linux;
    };
  };
in
{
  options.modules.programs.cremniy = {
    enable = lib.mkEnableOption "Cremniy IDE";
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cremniy-pkg ];
  };
}