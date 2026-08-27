{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.modules.programs.codeEditors;

  # 1. Пишем настройки VS Code в виде Nix-кода
  vscodeSettings = {
    # Панель слева
    "workbench.sideBar.location" = "left";

    # Твоя темная тема (нужно будет установить её ниже)
    "workbench.colorTheme" = "Galaxy"; # Укажи точное название темы из маркетплейса

    # Настройки плагина GlassIt для прозрачности (от 1 до 255, где 255 — непрозрачный)
    "glassit.alpha" = 220;

    # Прочие удобства
    "editor.formatOnSave" = true;
    "window.menuBarVisibility" = "toggle";
  };

  # 2. Генерируем JSON для VS Code
  vscodeSettingsJson = pkgs.writeText "vscode-settings.json" (builtins.toJSON vscodeSettings);
in

{
  options.modules.programs.codeEditors = {
    enable = lib.mkEnableOption "Code editors configuration file";
  };

  config = lib.mkIf cfg.enable {
    # ==== arduino ====
    /*
      programs.firejail = {
        enable = true;
        wrappedBinaries = {
        arduino-ide = {
            executable = "${pkgs.arduino-ide}/bin/arduino-ide";
            extraArgs = [ "--net=none" ];
          };
        };
      };

      programs.firejail.wrappedBinaries = {
        arduino-ide = {
        executable = "${pkgs.arduino-ide}/bin/arduino-ide";
          extraArgs = [
              "--net=none"
              "--ignore=noroot"           # Критично для bwrap
              "--unprivileged-userns"     # Позволяет создавать user namespaces
              "--dbus-user=filter"        # Часто нужно для Electron
          ];
        };
      };
    */

    # # ==== Vim ====
    # programs.neovim = {
    #   enable = true;
    #   defaultEditor = true;
    #   viAlias = true;
    #   vimAlias = true;

    #   # 2. Настройка плагинов и конфигурации
    #   configure = {
    #     packages.myVimPackage = with pkgs.vimPlugins; {
    #       # Список плагинов
    #       start = [
    #         dracula-nvim
    #         nvim-lspconfig
    #         telescope-nvim
    #         nvim-cmp
    #         cmp-nvim-lsp
    #         which-key-nvim
    #         (nvim-treesitter.withPlugins (
    #           plugins: with plugins; [
    #             c
    #             cpp
    #             bash
    #             nix
    #             go
    #             ruby
    #             html
    #             css
    #             javascript
    #             markdown
    #             asm
    #           ]
    #         ))
    #       ];
    #     };

    #     # 3. Выполнение Lua-кода
    #     customRC = ''
    #       lua << EOF
    #       -- Основные настройки
    #       vim.opt.shiftwidth = 4
    #       vim.cmd[[colorscheme dracula]]

    #       -- Настройка клавиши <leader> (пробел)
    #       vim.g.mapleader = " "

    #       -- Настройка Telescope
    #       local builtin = require('telescope.builtin')
    #       vim.keymap.set('n', '<leader>f', builtin.find_files, { desc = "Поиск по файлам" })
    #       vim.keymap.set('n', '<leader>/', builtin.live_grep, { desc = "Поиск по содержимому" })
    #       vim.keymap.set('n', '<leader>b', builtin.buffers, { desc = "Список вкладок" })
    #       vim.keymap.set('n', '<leader>gr', builtin.lsp_references, { desc = "Где используется функция" })

    #       -- Инициализация Which-key
    #       require("which-key").setup {}

    #       -- Настройка LSP и автодополнения
    #       local lspconfig = require('lspconfig')
    #       local cmp = require('cmp')

    #       -- Горячие клавиши для LSP (назначаются только когда LSP запущен)
    #       vim.api.nvim_create_autocmd('LspAttach', {
    #         callback = function(ev)
    #           local opts = { buffer = ev.buf }
    #           vim.keymap.set('n', '<leader>gd', vim.lsp.buf.definition, opts)
    #           vim.keymap.set('n', '<leader>k', vim.lsp.buf.hover, opts)
    #           vim.keymap.set('n', '<leader>r', vim.lsp.buf.rename, opts)
    #         end,
    #       })

    #       -- Подключение языковых серверов
    #       local servers = { 'nixd', 'clangd', 'gopls', 'ruby_lsp', 'asm_lsp', 'tsserver' }
    #       for _, lsp in ipairs(servers) do
    #         lspconfig[lsp].setup {
    #           capabilities = require('cmp_nvim_lsp').default_capabilities()
    #         }
    #       end

    #       -- Инициализация автодополнения (минимальная рабочая конфигурация)
    #       cmp.setup({
    #         mapping = cmp.mapping.preset.insert({
    #           ['<C-Space>'] = cmp.mapping.complete(),
    #           ['<CR>'] = cmp.mapping.confirm({ select = true }),
    #         }),
    #         sources = cmp.config.sources({
    #           { name = 'nvim_lsp' },
    #         })
    #       })
    #       EOF
    #     '';
    #   };
    # };

    # ==== Visual Studio Code ====
    # На системном уровне мы переопределяем сам пакет VS Code, внедряя в него расширения
    environment.systemPackages = with pkgs; [
      (vscode-with-extensions.override {
        vscode = vscode;
        vscodeExtensions =
          with vscode-extensions;
          [
            arcticicestudio.nord-visual-studio-code
            yzhang.markdown-all-in-one
            bbenoist.nix
            github.copilot
            xaver.clang-format
            fortran-lang.linter-gfortran
            bierner.github-markdown-preview
            ms-vscode.hexeditor
            ms-vscode.cpptools
            jnoortheen.nix-ide
          ]
          ++ vscode-utils.extensionsFromVscodeMarketplace [
            {
              name = "language-gas-x86";
              publisher = "basdp";
              version = "0.0.2";
              sha256 = "PbXhOsoR0/5wXuFrzwCcauM1uGgfQoSRTj0gPVVZ4Kg=";
            }
            {
              name = "vscode-ollama";
              publisher = "warm3snow";
              version = "1.2.1";
              sha256 = "rp7F0KU17BG1e18oB1/law0hnnxAn2MxqB3fvYcYXMA=";
            }
          ];
      })
      # for vim
      # nixd
      # clang-tools
      # gopls
      # ruby-lsp
      # asm-lsp
      # nodePackages.typescript-language-server
      # ripgrep
      # fd
    ];

    # 3. Копируем настройки в домашнюю папку при сборке системы
    system.activationScripts.vscodeConfig = ''
      # Создаем директорию для настроек VS Code, если её нет
      mkdir -p /home/leshii/.config/Code/User

      # Копируем наш сгенерированный JSON
      cp -f ${vscodeSettingsJson} /home/leshii/.config/Code/User/settings.json

      # Отдаем права тебе (потому что скрипт выполняется от root)
      chown -R leshii:users /home/leshii/.config/Code/User
      chmod 644 /home/leshii/.config/Code/User/settings.json
    '';
  };
}
