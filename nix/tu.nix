inputs:
{
  config,
  lib,
  pkgs,
  wlib,
  ...
}@top:
let
  plugins = import ./plugins {
    inherit inputs pkgs;
  };

  optionalPlugin = pname: data: {
    inherit pname data;
    lazy = true;
  };

  bundledConfig = config.tu.configDirectory;
  bundledConfigLua = lib.generators.toLua { } bundledConfig;
  devConfigLua = lib.generators.mkLuaInline ''
    (function()
      local dev = vim.fn.expand("~/.config/tu")
      if vim.fn.filereadable(dev .. "/init.lua") == 1
          or vim.fn.filereadable(dev .. "/init.vim") == 1 then
        return dev
      end

      vim.schedule(function()
        vim.notify(
          "tu-dev: ~/.config/tu/init.lua was not found; using the bundled configuration",
          vim.log.levels.WARN,
          { title = "tu-dev" }
        )
      end)
      return ${bundledConfigLua}
    end)()
  '';
in
{
  imports = [ wlib.wrapperModules.neovim ];

  options.tu = {
    configDirectory = lib.mkOption {
      type = lib.types.path;
      default = ../config;
      description = "Immutable configuration bundled into tu.";
    };

    devMode = lib.mkEnableOption "loading configuration from ~/.config/tu with a bundled fallback";

    neovim.useNightly = lib.mkEnableOption "Neovim from neovim-nightly-overlay instead of nixpkgs";
  };

  config = {
    package =
      if config.tu.neovim.useNightly then
        inputs.neovim-nightly-overlay.packages.${pkgs.stdenv.hostPlatform.system}.neovim
      else
        pkgs.neovim-unwrapped;

    binName = lib.mkDefault "tu";

    settings = {
      config_directory = if config.tu.devMode then devConfigLua else bundledConfig;
      block_normal_config = true;
      dont_link = true;
      aliases = [ ];
    };

    env.NVIM_APPNAME = "tu";

    hosts = {
      python3.nvim-host.enable = false;
      node.nvim-host.enable = false;
      ruby.nvim-host.enable = false;
      perl.nvim-host.enable = false;
      neovide.nvim-host.enable = false;
    };

    specs = {
      # Libraries and parser bundles are always available to lazy plugin hooks.
      loader.data = [
        {
          pname = "lze";
          data = plugins.lze;
        }
        {
          pname = "lzextras";
          data = plugins.lzextras;
        }
        {
          pname = "plenary.nvim";
          data = plugins.plenary-nvim;
        }
        {
          pname = "nvim-web-devicons";
          data = plugins.nvim-web-devicons;
        }
        {
          pname = "nui.nvim";
          data = plugins.nui-nvim;
        }
        {
          pname = "dressing.nvim";
          data = plugins.dressing-nvim;
        }
        {
          pname = "promise-async";
          data = plugins.promise-async;
        }
        {
          pname = "sqlite.lua";
          data = plugins.sqlite-lua;
        }
        {
          pname = "friendly-snippets";
          data = plugins.friendly-snippets;
        }
        {
          pname = "luvit-meta";
          data = plugins.luvit-meta;
        }
        {
          pname = "nvim-treesitter";
          data = plugins.nvim-treesitter;
        }
        {
          pname = "nvim-treesitter-textobjects";
          data = plugins.nvim-treesitter-textobjects;
        }
      ];

      core = {
        lazy = true;
        data = [
          (optionalPlugin "any-jump.vim" plugins.any-jump-vim)
          (optionalPlugin "blink.cmp" plugins.blink-cmp)
          (optionalPlugin "blink.pairs" plugins.blink-pairs)
          (optionalPlugin "blink.nvim" plugins.blink-nvim)
          (optionalPlugin "blink.indent" plugins.blink-indent)
          (optionalPlugin "dashboard-nvim" plugins.dashboard-nvim)
          (optionalPlugin "diagflow.nvim" plugins.diagflow-nvim)
          (optionalPlugin "edgy.nvim" plugins.edgy-nvim)
          (optionalPlugin "efmls-configs-nvim" plugins.efmls-configs-nvim)
          (optionalPlugin "fastaction.nvim" plugins.fastaction-nvim)
          (optionalPlugin "fidget.nvim" plugins.fidget-nvim)
          (optionalPlugin "filler-begone.nvim" plugins.filler-begone-nvim)
          (optionalPlugin "flash.nvim" plugins.flash-nvim)
          (optionalPlugin "flatten.nvim" plugins.flatten-nvim)
          (optionalPlugin "goto-preview" plugins.goto-preview)
          (optionalPlugin "helpview.nvim" plugins.helpview-nvim)
          (optionalPlugin "incline.nvim" plugins.incline-nvim)
          (optionalPlugin "instant.nvim" plugins.instant-nvim)
          (optionalPlugin "live-rename.nvim" plugins.live-rename-nvim)
          (optionalPlugin "lsp-format.nvim" plugins.lsp-format-nvim)
          (optionalPlugin "lsp_lines.nvim" plugins.lsp-lines-nvim)
          (optionalPlugin "mini.nvim" plugins.mini-nvim)
          (optionalPlugin "neovim-project" plugins.neovim-project)
          (optionalPlugin "neovim-session-manager" plugins.neovim-session-manager)
          (optionalPlugin "noice.nvim" plugins.noice-nvim)
          (optionalPlugin "nvim-lspconfig" plugins.nvim-lspconfig)
          (optionalPlugin "nvim-navbuddy" plugins.nvim-navbuddy)
          (optionalPlugin "nvim-notify" plugins.nvim-notify)
          (optionalPlugin "nvim-snippets" plugins.nvim-snippets)
          (optionalPlugin "nvim-spectre" plugins.nvim-spectre)
          (optionalPlugin "nvim-spider" plugins.nvim-spider)
          (optionalPlugin "overseer.nvim" plugins.overseer-nvim)
          (optionalPlugin "satellite.nvim" plugins.satellite-nvim)
          (optionalPlugin "sharing.nvim" plugins.sharing-nvim)
          (optionalPlugin "smart-open.nvim" plugins.smart-open-nvim)
          (optionalPlugin "telescope-fzy-native.nvim" plugins.telescope-fzy-native-nvim)
          (optionalPlugin "telescope.nvim" plugins.telescope-nvim)
          (optionalPlugin "telescope-repo.nvim" plugins.telescope-repo-nvim)
          (optionalPlugin "telescope-zoxide" plugins.telescope-zoxide)
          (optionalPlugin "tiny-code-action.nvim" plugins.tiny-code-action-nvim)
          (optionalPlugin "tiny-devicons-auto-colors.nvim" plugins.tiny-devicons-auto-colors-nvim)
          (optionalPlugin "todo-comments.nvim" plugins.todo-comments-nvim)
          (optionalPlugin "toggleterm.nvim" plugins.toggleterm-nvim)
          (optionalPlugin "treesj" plugins.treesj)
          (optionalPlugin "trouble.nvim" plugins.trouble-nvim)
          (optionalPlugin "which-key.nvim" plugins.which-key-nvim)
          (optionalPlugin "dracula.nvim" plugins.dracula-nvim)
        ];
      };

      bufferline = optionalPlugin "bufferline.nvim" plugins.bufferline-nvim;
      statusline = {
        lazy = true;
        data = [
          (optionalPlugin "lualine.nvim" plugins.lualine-nvim)
          (optionalPlugin "nvim-navic" plugins.nvim-navic)
        ];
      };

      git = {
        lazy = true;
        data = [
          (optionalPlugin "neogit" plugins.neogit)
          (optionalPlugin "diffview.nvim" plugins.diffview-nvim)
          (optionalPlugin "gitlinker.nvim" plugins.gitlinker-nvim)
          (optionalPlugin "gitsigns.nvim" plugins.gitsigns-nvim)
          (optionalPlugin "wt.nvim" plugins.wt-nvim)
        ];
      };

      langs = {
        lazy = true;
        data = [
          (optionalPlugin "crates.nvim" plugins.crates-nvim)
          (optionalPlugin "lazydev.nvim" plugins.lazydev-nvim)
          (optionalPlugin "nvim-ts-autotag" plugins.nvim-ts-autotag)
          (optionalPlugin "nvim-vtsls" plugins.nvim-vtsls)
          (optionalPlugin "rustaceanvim" plugins.rustaceanvim)
          (optionalPlugin "tsc.nvim" plugins.tsc-nvim)
          (optionalPlugin "venv-selector.nvim" plugins.venv-selector-nvim)
          (optionalPlugin "vim-helm" plugins.vim-helm)
        ];
      };

      utils = {
        lazy = true;
        data = [
          (optionalPlugin "better-escape.nvim" plugins.better-escape-nvim)
          (optionalPlugin "img-clip.nvim" plugins.img-clip-nvim)
          (optionalPlugin "nix-develop.nvim" plugins.nix-develop-nvim)
          (optionalPlugin "nix-reaver.nvim" plugins.nix-reaver-nvim)
          (optionalPlugin "numb.nvim" plugins.numb-nvim)
          (optionalPlugin "nvim-colorizer.lua" plugins.nvim-colorizer)
          (optionalPlugin "nvim-lightbulb" plugins.nvim-lightbulb)
          (optionalPlugin "nvim-numbertoggle" plugins.nvim-numbertoggle)
          (optionalPlugin "nvim-silicon" plugins.nvim-silicon)
          (optionalPlugin "nvim-ufo" plugins.nvim-ufo)
          (optionalPlugin "oil.nvim" plugins.oil-nvim)
          (optionalPlugin "screenkey.nvim" plugins.screenkey-nvim)
          (optionalPlugin "scrollofffraction.nvim" plugins.scrollofffraction-nvim)
          (optionalPlugin "guess-indent.nvim" plugins.guess-indent-nvim)
          (optionalPlugin "sort.nvim" plugins.sort-nvim)
          (optionalPlugin "tabs-vs-spaces.nvim" plugins.tabs-vs-spaces-nvim)
          (optionalPlugin "url-open" plugins.url-open)
        ];
      };

      debug = optionalPlugin "nvim-dap" plugins.nvim-dap;
      ai = {
        lazy = true;
        data = [
          (optionalPlugin "pi.nvim" plugins.pi-nvim)
          (optionalPlugin "supermaven-nvim" plugins.supermaven-nvim)
        ];
      };
    };

    runtimePkgs =
      (with pkgs; [
        git
        coreutils
        curl
        fd
        fzy
        ripgrep
        gnused
        gnutar
        gnumake
        nix-doc
        nurl
        jq
        sqlite
        trashy
        tree-sitter
        universal-ctags
        worktrunk
        zoxide

        dprint
        efm-langserver
        treefmt
        vscode-langservers-extracted

        beamPackages.elixir
        beamPackages.expert
        go
        gopls
        emmylua-ls
        lua-language-server
        stylua
        markdownlint-cli
        marksman
        proselint
        nil
        nixd
        nixfmt
        basedpyright
        ruff
        python3Packages.debugpy
        cargo
        clippy
        rust-analyzer
        rustc
        rustfmt
        graphviz
        shellcheck
        shellharden
        shfmt
        bash-language-server
        fish
        terraform
        terraform-ls
        tflint
        yaml-language-server
        kubectl
        helm-ls
        biome
        eslint
        eslint_d
        fixjson
        graphql-language-service-cli
        prettier
        svelte-language-server
        typescript-language-server
        prettierd
        tailwindcss-language-server
        typescript
        vue-language-server
        vtsls
        taplo
        buf
        gdb
        lldb
        silicon
        inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.pi
        plugins.supermaven-agent
      ])
      ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux (
        with pkgs;
        [
          wl-clipboard
          xclip
          xdg-utils
        ]
      );

    runtimeLibs = with pkgs; [
      libgit2
      sqlite
      stdenv.cc.cc.lib
    ];

    install.modules.homeManager =
      { config, lib, ... }:
      let
        cfg = top.config.install.getWrapperConfig config;
        executable = lib.getExe cfg.wrapper;
      in
      {
        config.home.sessionVariables = lib.mkIf cfg.enable {
          EDITOR = executable;
          MANPAGER = "${executable} +Man!";
        };
      };
  };
}
