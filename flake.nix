{
  description = "A portable, fully configured Neovim environment";

  nixConfig = {
    extra-substituters = [
      "https://gabedunn.cachix.org"
      "https://nix-community.cachix.org"
    ];
    extra-trusted-public-keys = [
      "gabedunn.cachix.org-1:wLWTKadNjpr2Op3rBnDZMUmUEPPIoKG87oY4PmBP8qU="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    nix-wrapper-modules = {
      url = "github:BirdeeHub/nix-wrapper-modules";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-neovim-plugins = {
      url = "github:NixNeovim/NixNeovimPlugins";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    neovim-nightly-overlay = {
      url = "github:nix-community/neovim-nightly-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    blink-cmp = {
      url = "github:saghen/blink.cmp";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    blink-pairs = {
      url = "github:saghen/blink.pairs";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    blink-nvim = {
      url = "github:saghen/blink.nvim";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    lzextras = {
      url = "github:BirdeeHub/lzextras";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.neovim-nightly-overlay.follows = "neovim-nightly-overlay";
    };

    dracula = {
      url = "github:redxtech/dracula.nvim";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    sharing-src = {
      url = "github:redxtech/sharing.nvim";
      flake = false;
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      flake-parts,
      nix-wrapper-modules,
      ...
    }:
    let
      tuModule = nixpkgs.lib.modules.importApply ./nix/tu.nix inputs;
    in
    flake-parts.lib.mkFlake { inherit inputs; } (
      { config, ... }:
      {
        imports = [ nix-wrapper-modules.flakeModules.wrappers ];

        # nixpkgs-unstable 26.11 dropped x86_64-darwin. Linux is the only
        # required target; re-add Darwin here if upstream support returns.
        systems = [ "x86_64-linux" ];

        flake = {
          wrappers = {
            tu = tuModule;
            tu-dev.imports = [
              tuModule
              ./nix/tu-dev.nix
            ];
          };

          homeManagerModules = {
            tu = config.flake.wrappers.tu.install;
            default = self.homeManagerModules.tu;
          };
        };

        perSystem =
          {
            config,
            pkgs,
            system,
            ...
          }:
          {
            _module.args.pkgs = import nixpkgs {
              inherit system;
              config.allowUnfree = true;
            };

            packages.default = config.packages.tu;

            checks = {
              tu-package = config.packages.tu;
              tu-dev-package = config.packages.tu-dev;

              tu-startup = pkgs.runCommand "tu-startup-check" { } ''
                export HOME="$TMPDIR/home"
                export XDG_CONFIG_HOME="$HOME/.config"
                mkdir -p "$XDG_CONFIG_HOME"
                ${config.packages.tu}/bin/tu --headless \
                  "+luafile ${./tests/smoke.lua}" \
                  "+sleep 100m"
                touch "$out"
              '';

              tu-dev-fallback = pkgs.runCommand "tu-dev-fallback-check" { } ''
                export HOME="$TMPDIR/home"
                export XDG_CONFIG_HOME="$HOME/.config"
                mkdir -p "$XDG_CONFIG_HOME"
                ${config.packages.tu-dev}/bin/tu-dev --headless \
                  "+luafile ${./tests/smoke.lua}" \
                  "+sleep 100m"
                touch "$out"
              '';

              tu-lsp = pkgs.runCommand "tu-lsp-check" { } ''
                export HOME="$TMPDIR/home"
                export XDG_CONFIG_HOME="$HOME/.config"
                export XDG_CACHE_HOME="$HOME/.cache"
                export XDG_STATE_HOME="$HOME/.local/state"
                export TWU_LSP_SMOKE_DIR="$TMPDIR/lsp-smoke"
                mkdir -p "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME" "$XDG_STATE_HOME" "$TWU_LSP_SMOKE_DIR"
                printf '%s\n' 'local value = 1' 'return value' > "$TWU_LSP_SMOKE_DIR/smoke.lua"
                printf '%s\n' '{ value = 1; }' > "$TWU_LSP_SMOKE_DIR/smoke.nix"
                ${config.packages.tu}/bin/tu --headless \
                  "+luafile ${./tests/lsp-smoke.lua}"
                touch "$out"
              '';
            };

            formatter = pkgs.nixfmt-tree;

            devShells.default = pkgs.mkShell {
              packages = with pkgs; [
                nixfmt-tree
                stylua
                lua-language-server
              ];
            };
          };
      }
    );
}
