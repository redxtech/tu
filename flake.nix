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
        imports = [ nix-wrapper-modules.flakeModules.wrappers ];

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

              tu-pack-layout =
                pkgs.runCommand "tu-pack-layout-check" { nativeBuildInputs = [ pkgs.findutils ]; }
                  ''
                    TU_PACKAGE=${config.packages.tu} TU_BINARY=tu ${pkgs.bash}/bin/bash ${./tests/pack-layout.sh}
                    TU_PACKAGE=${config.packages.tu-dev} TU_BINARY=tu-dev ${pkgs.bash}/bin/bash ${./tests/pack-layout.sh}
                    touch "$out"
                  '';

              tu-plugin-load =
                pkgs.runCommand "tu-plugin-load-check" { nativeBuildInputs = [ pkgs.coreutils ]; }
                  ''
                    while IFS='|' read -r plugin modules commands dependencies; do
                      case "$plugin" in
                        ""|'#'*) continue ;;
                      esac
                      safe_name=$(printf '%s' "$plugin" | tr -c 'A-Za-z0-9._-' '_')
                      export HOME="$TMPDIR/home/$safe_name"
                      export XDG_CONFIG_HOME="$HOME/.config"
                      export XDG_CACHE_HOME="$HOME/.cache"
                      export XDG_STATE_HOME="$HOME/.local/state"
                      export XDG_DATA_HOME="$HOME/.local/share"
                      mkdir -p "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME" "$XDG_STATE_HOME" "$XDG_DATA_HOME/tu"
                      echo "isolated plugin load: $plugin"
                      TU_TEST_PLUGIN="$plugin" \
                      TU_EXPECT_MODULES="$modules" \
                      TU_EXPECT_COMMANDS="$commands" \
                      TU_EXPECT_DEPENDENCIES="$dependencies" \
                        timeout 30 ${config.packages.tu}/bin/tu \
                          --cmd "luafile ${./tests/pre-init.lua}" \
                          --headless "+luafile ${./tests/plugin-load.lua}"
                    done < ${./tests/plugin-cases.txt}
                    touch "$out"
                  '';

              tu-pi-runtime =
                let
                  fakeClipboard = pkgs.writeShellScriptBin "wl-paste" ''
                    printf %s fake-png-bytes
                  '';
                in
                pkgs.runCommand "tu-pi-runtime-check" { } ''
                  home="$TMPDIR/home"
                  mkdir -p \
                    "$home/.config" \
                    "$home/.cache" \
                    "$home/.local/state" \
                    "$home/.pi/agent"
                  ${pkgs.coreutils}/bin/timeout 30 \
                    ${pkgs.coreutils}/bin/env -i \
                      HOME="$home" \
                      XDG_CONFIG_HOME="$home/.config" \
                      XDG_CACHE_HOME="$home/.cache" \
                      XDG_STATE_HOME="$home/.local/state" \
                      PI_CODING_AGENT_DIR="$home/.pi/agent" \
                      WAYLAND_DISPLAY=tu-test \
                      PATH=${fakeClipboard}/bin:${pkgs.bash}/bin \
                      ${config.packages.tu}/bin/tu \
                        --cmd "luafile ${./tests/pre-init.lua}" \
                        --headless "+luafile ${./tests/pi-runtime-smoke.lua}"
                  touch "$out"
                '';

              tu-triggers = pkgs.runCommand "tu-trigger-check" { nativeBuildInputs = [ pkgs.coreutils ]; } ''
                export HOME="$TMPDIR/home"
                export XDG_CONFIG_HOME="$HOME/.config"
                export XDG_CACHE_HOME="$HOME/.cache"
                export XDG_STATE_HOME="$HOME/.local/state"
                export XDG_DATA_HOME="$HOME/.local/share"
                export TU_TRIGGER_DIR="$TMPDIR/triggers"
                mkdir -p \
                  "$XDG_CONFIG_HOME" \
                  "$XDG_CACHE_HOME" \
                  "$XDG_STATE_HOME" \
                  "$XDG_DATA_HOME/tu" \
                  "$TU_TRIGGER_DIR/templates"
                printf '%s\n' '[package]' 'name = "trigger-smoke"' 'version = "0.1.0"' > "$TU_TRIGGER_DIR/Cargo.toml"
                printf '%s\n' '[dependencies]' > "$TU_TRIGGER_DIR/sample.toml"
                printf '%s\n' 'local value = 1' 'return value' > "$TU_TRIGGER_DIR/sample.lua"
                printf '%s\n' 'body { color: #ff79c6; }' > "$TU_TRIGGER_DIR/sample.css"
                printf '%s\n' 'apiVersion: v1' 'kind: ConfigMap' > "$TU_TRIGGER_DIR/templates/deployment.yaml"
                timeout 30 ${config.packages.tu}/bin/tu \
                  --cmd "luafile ${./tests/pre-init.lua}" \
                  --headless "+luafile ${./tests/trigger-smoke.lua}"
                touch "$out"
              '';

              tu-startup = pkgs.runCommand "tu-startup-check" { } ''
                export HOME="$TMPDIR/home"
                export XDG_CONFIG_HOME="$HOME/.config"
                export XDG_DATA_HOME="$HOME/.local/share"
                mkdir -p "$XDG_CONFIG_HOME" "$XDG_DATA_HOME/tu"
                ${config.packages.tu}/bin/tu --cmd "luafile ${./tests/pre-init.lua}" --headless \
                  "+luafile ${./tests/smoke.lua}" \
                  "+sleep 100m"
                touch "$out"
              '';

              tu-session-restore =
                pkgs.runCommand "tu-session-restore-check" { nativeBuildInputs = [ pkgs.findutils ]; }
                  ''
                    TU_PACKAGE=${config.packages.tu} \
                    TU_SESSION_RESTORE_TEST=${./tests/session-restore.lua} \
                      ${pkgs.bash}/bin/bash ${./tests/session-restore.sh}
                    touch "$out"
                  '';

              tu-dev-fallback = pkgs.runCommand "tu-dev-fallback-check" { } ''
                export HOME="$TMPDIR/home"
                export XDG_CONFIG_HOME="$HOME/.config"
                export XDG_DATA_HOME="$HOME/.local/share"
                mkdir -p "$XDG_CONFIG_HOME" "$XDG_DATA_HOME/tu"
                ${config.packages.tu-dev}/bin/tu-dev --cmd "luafile ${./tests/pre-init.lua}" --headless \
                  "+luafile ${./tests/smoke.lua}" \
                  "+sleep 100m"
                touch "$out"
              '';

              tu-lsp = pkgs.runCommand "tu-lsp-check" { } ''
                export HOME="$TMPDIR/home"
                export XDG_CONFIG_HOME="$HOME/.config"
                export XDG_CACHE_HOME="$HOME/.cache"
                export XDG_STATE_HOME="$HOME/.local/state"
                export TU_LSP_SMOKE_DIR="$TMPDIR/lsp-smoke"
                mkdir -p "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME" "$XDG_STATE_HOME" "$TU_LSP_SMOKE_DIR"
                printf '%s\n' 'local value = 1' 'return value' > "$TU_LSP_SMOKE_DIR/smoke.lua"
                printf '%s\n' '{ value = 1; }' > "$TU_LSP_SMOKE_DIR/smoke.nix"
                ${config.packages.tu}/bin/tu --headless \
                  "+luafile ${./tests/lsp-smoke.lua}"
                touch "$out"
              '';

              tu-language-matrix =
                pkgs.runCommand "tu-language-matrix-check" { nativeBuildInputs = [ pkgs.coreutils ]; }
                  ''
                    root="$TMPDIR/languages"
                    mkdir -p \
                      "$root/python" \
                      "$root/go" \
                      "$root/typescript" \
                      "$root/shell" \
                      "$root/terraform/.git" \
                      "$root/yaml/.git" \
                      "$root/rust/src"
                    printf '%s\n' '[project]' 'name = "language-smoke"' 'version = "0.1.0"' > "$root/python/pyproject.toml"
                    printf '%s\n' 'value: int = 42' > "$root/python/main.py"
                    printf '%s\n' 'module example.com/language-smoke' 'go 1.22' > "$root/go/go.mod"
                    printf '%s\n' 'package main' 'func main() {}' > "$root/go/main.go"
                    printf '%s\n' '{"private":true,"type":"module"}' > "$root/typescript/package.json"
                    printf '%s\n' '{"compilerOptions":{"strict":true}}' > "$root/typescript/tsconfig.json"
                    printf '%s\n' 'export const value: number = 42' > "$root/typescript/index.ts"
                    printf '%s\n' '#!/usr/bin/env bash' 'value=42' > "$root/shell/script.sh"
                    printf '%s\n' 'terraform { required_version = ">= 1.0" }' > "$root/terraform/main.tf"
                    printf '%s\n' 'value: 42' > "$root/yaml/config.yaml"
                    printf '%s\n' '[package]' 'name = "language-smoke"' 'version = "0.1.0"' 'edition = "2021"' > "$root/rust/Cargo.toml"
                    printf '%s\n' 'fn main() {}' > "$root/rust/src/main.rs"

                    while IFS='|' read -r label file filetype servers user_event; do
                      case "$label" in
                        ""|'#'*) continue ;;
                      esac
                      project="''${file%%/*}"
                      export HOME="$TMPDIR/home/$label"
                      export XDG_CONFIG_HOME="$HOME/.config"
                      export XDG_CACHE_HOME="$HOME/.cache"
                      export XDG_STATE_HOME="$HOME/.local/state"
                      export XDG_DATA_HOME="$HOME/.local/share"
                      mkdir -p "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME" "$XDG_STATE_HOME" "$XDG_DATA_HOME/tu"
                      echo "language workflow: $label ($servers)"
                      (
                        cd "$root/$project"
                        TU_LANGUAGE_LABEL="$label" \
                        TU_LANGUAGE_FILETYPE="$filetype" \
                        TU_LANGUAGE_SERVERS="$servers" \
                        TU_LANGUAGE_USER_EVENT="$user_event" \
                          timeout 45 ${config.packages.tu}/bin/tu \
                            --cmd "luafile ${./tests/pre-init.lua}" \
                            --headless "$root/$file" "+luafile ${./tests/language-smoke.lua}"
                      )
                    done < ${./tests/language-cases.txt}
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
