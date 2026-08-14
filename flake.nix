{
  description = "A portable, fully configured Neovim environment";

  nixConfig = {
    extra-substituters = [
      "https://gabedunn.cachix.org"
      "https://nix-community.cachix.org"
      "https://cache.numtide.com"
    ];
    extra-trusted-public-keys = [
      "gabedunn.cachix.org-1:wLWTKadNjpr2Op3rBnDZMUmUEPPIoKG87oY4PmBP8qU="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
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

    llm-agents.url = "github:numtide/llm-agents.nix";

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

    dracula-src = {
      url = "github:redxtech/dracula.nvim/add-more-support";
      flake = false;
    };

    sharing-src = {
      url = "github:redxtech/sharing.nvim";
      flake = false;
    };

    pi-nvim-src = {
      url = "github:alex35mil/pi.nvim";
      flake = false;
    };

    wt-nvim-src = {
      url = "github:emeren/wt.nvim";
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
        imports = [
          nix-wrapper-modules.flakeModules.wrappers
          ./nix/checks.nix
        ];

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
