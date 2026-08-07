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

  bundledConfig = config.twu.configDirectory;
  bundledConfigLua = lib.generators.toLua { } bundledConfig;
  devConfigLua = lib.generators.mkLuaInline ''
    (function()
      local dev = vim.fn.expand("~/.config/twu")
      if vim.fn.filereadable(dev .. "/init.lua") == 1
          or vim.fn.filereadable(dev .. "/init.vim") == 1 then
        return dev
      end

      vim.schedule(function()
        vim.notify(
          "tu-dev: ~/.config/twu/init.lua was not found; using the bundled configuration",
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

  options.twu = {
    configDirectory = lib.mkOption {
      type = lib.types.path;
      default = ../config;
      description = "Immutable configuration bundled into tu.";
    };

    devMode = lib.mkEnableOption "loading configuration from ~/.config/twu with a bundled fallback";

    neovim.useNightly = lib.mkEnableOption "Neovim from neovim-nightly-overlay instead of nixpkgs";
  };

  config = {
    package =
      if config.twu.neovim.useNightly then
        inputs.neovim-nightly-overlay.packages.${pkgs.stdenv.hostPlatform.system}.neovim
      else
        pkgs.neovim-unwrapped;

    binName = lib.mkDefault "tu";

    settings = {
      config_directory = if config.twu.devMode then devConfigLua else bundledConfig;
      block_normal_config = true;
      dont_link = true;
      aliases = [ ];
    };

    env.NVIM_APPNAME = "twu";

    hosts = {
      python3.nvim-host.enable = false;
      node.nvim-host.enable = false;
      ruby.nvim-host.enable = false;
      perl.nvim-host.enable = false;
      neovide.nvim-host.enable = false;
    };

    specs = {
      loader = {
        data = [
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
        ];
      };

      core = {
        lazy = true;
        data = [
          (optionalPlugin "blink.cmp" plugins.blink-cmp)
          (optionalPlugin "blink.pairs" plugins.blink-pairs)
          (optionalPlugin "blink.nvim" plugins.blink-nvim)
          (optionalPlugin "blink.indent" plugins.blink-indent)
          (optionalPlugin "nvim-lspconfig" plugins.nvim-lspconfig)
          (optionalPlugin "telescope.nvim" plugins.telescope-nvim)
          (optionalPlugin "dracula.nvim" plugins.dracula-nvim)
          (optionalPlugin "neovim-project" plugins.neovim-project)
          (optionalPlugin "neovim-session-manager" plugins.neovim-session-manager)
          (optionalPlugin "instant.nvim" plugins.instant-nvim)
          (optionalPlugin "sharing.nvim" plugins.sharing-nvim)
        ];
      };

      bufferline = optionalPlugin "bufferline.nvim" plugins.bufferline-nvim;
      statusline = optionalPlugin "lualine.nvim" plugins.lualine-nvim;

      git = {
        lazy = true;
        data = [
          (optionalPlugin "neogit" plugins.neogit)
          (optionalPlugin "diffview.nvim" plugins.diffview-nvim)
          (optionalPlugin "gitlinker.nvim" plugins.gitlinker-nvim)
        ];
      };

      ai = optionalPlugin "supermaven-nvim" plugins.supermaven-nvim;
    };

    runtimePkgs =
      (with pkgs; [
        git
        curl
        ripgrep
        fd
        lua-language-server
        stylua
        nixd
        nixfmt
        plugins.supermaven-agent
      ])
      ++ lib.optionals pkgs.stdenv.isLinux (
        with pkgs;
        [
          wl-clipboard
          xclip
          xdg-utils
        ]
      );

    runtimeLibs = [ pkgs.libgit2 ];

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
