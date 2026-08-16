{ ... }:
{
  perSystem =
    { config, pkgs, ... }:
    {
      checks = {
        tu-package = config.packages.tu;
        tu-dev-package = config.packages.tu-dev;

        tu-pack-layout =
          pkgs.runCommand "tu-pack-layout-check" { nativeBuildInputs = [ pkgs.findutils ]; }
            ''
              TU_PACKAGE=${config.packages.tu} TU_BINARY=tu ${pkgs.bash}/bin/bash ${../tests/pack-layout.sh}
              TU_PACKAGE=${config.packages.tu-dev} TU_BINARY=tu-dev ${pkgs.bash}/bin/bash ${../tests/pack-layout.sh}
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
                    --cmd "luafile ${../tests/pre-init.lua}" \
                    --headless "+luafile ${../tests/plugin-load.lua}"
              done < ${../tests/plugin-cases.txt}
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
                  --cmd "luafile ${../tests/pre-init.lua}" \
                  --headless "+luafile ${../tests/pi-runtime-smoke.lua}"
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
            --cmd "luafile ${../tests/pre-init.lua}" \
            --headless "+luafile ${../tests/trigger-smoke.lua}"
          touch "$out"
        '';

        tu-startup = pkgs.runCommand "tu-startup-check" { } ''
          export HOME="$TMPDIR/home"
          export XDG_CONFIG_HOME="$HOME/.config"
          export XDG_DATA_HOME="$HOME/.local/share"
          mkdir -p "$XDG_CONFIG_HOME" "$XDG_DATA_HOME/tu"
          ${config.packages.tu}/bin/tu --cmd "luafile ${../tests/pre-init.lua}" --headless \
            "+luafile ${../tests/smoke.lua}" \
            "+sleep 100m"
          touch "$out"
        '';

        tu-session-restore =
          pkgs.runCommand "tu-session-restore-check" { nativeBuildInputs = [ pkgs.findutils ]; }
            ''
              TU_PACKAGE=${config.packages.tu} \
              TU_SESSION_RESTORE_TEST=${../tests/session-restore.lua} \
                ${pkgs.bash}/bin/bash ${../tests/session-restore.sh}
              touch "$out"
            '';

        tu-session-post-load = pkgs.runCommand "tu-session-post-load-check" { } ''
          export HOME="$TMPDIR/home"
          export XDG_CONFIG_HOME="$HOME/.config"
          export XDG_CACHE_HOME="$HOME/.cache"
          export XDG_STATE_HOME="$HOME/.local/state"
          export XDG_DATA_HOME="$HOME/.local/share"
          export TU_SESSION_POST_LOAD_FILE="$TMPDIR/session.md"
          mkdir -p "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME" "$XDG_STATE_HOME" "$XDG_DATA_HOME/tu"
          printf '# Session\n' > "$TU_SESSION_POST_LOAD_FILE"
          ${config.packages.tu}/bin/tu --headless "$TU_SESSION_POST_LOAD_FILE" \
            "+luafile ${../tests/session-post-load.lua}"
          touch "$out"
        '';

        tu-blink-tree-ui =
          let
            python = pkgs.python3.withPackages (pythonPackages: [ pythonPackages.pynvim ]);
          in
          pkgs.runCommand "tu-blink-tree-ui-check" { nativeBuildInputs = [ pkgs.coreutils ]; } ''
            TU_PACKAGE=${config.packages.tu} \
            TU_BLINK_TREE_UI_TEST=${../tests/blink-tree-ui.py} \
            TU_PYTHON_HOST=${python}/bin/python \
              ${pkgs.bash}/bin/bash ${../tests/blink-tree-ui.sh}
            touch "$out"
          '';

        tu-dev-fallback = pkgs.runCommand "tu-dev-fallback-check" { } ''
          export HOME="$TMPDIR/home"
          export XDG_CONFIG_HOME="$HOME/.config"
          export XDG_DATA_HOME="$HOME/.local/share"
          mkdir -p "$XDG_CONFIG_HOME" "$XDG_DATA_HOME/tu"
          ${config.packages.tu-dev}/bin/tu-dev --cmd "luafile ${../tests/pre-init.lua}" --headless \
            "+luafile ${../tests/smoke.lua}" \
            "+sleep 100m"
          touch "$out"
        '';

        tu-format-on-save = pkgs.runCommand "tu-format-on-save-check" { } ''
          export HOME="$TMPDIR/home"
          export XDG_CONFIG_HOME="$HOME/.config"
          export XDG_CACHE_HOME="$HOME/.cache"
          export XDG_STATE_HOME="$HOME/.local/state"
          export XDG_DATA_HOME="$HOME/.local/share"
          export TU_FORMAT_ON_SAVE_FILE="$TMPDIR/project/format-on-save.lua"
          mkdir -p "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME" "$XDG_STATE_HOME" "$XDG_DATA_HOME/tu" "$TMPDIR/project"
          printf '{}\n' > "$TMPDIR/project/.luarc.json"
          printf '%s\n' 'local value = 1' 'return value' > "$TU_FORMAT_ON_SAVE_FILE"
          ${config.packages.tu}/bin/tu --headless "$TU_FORMAT_ON_SAVE_FILE" \
            "+luafile ${../tests/format-on-save.lua}"
          touch "$out"
        '';

        tu-indentation = pkgs.runCommand "tu-indentation-check" { } ''
          run_case() {
            name="$1"
            expected="$2"
            project="$TMPDIR/$name"
            home="$TMPDIR/home-$name"

            mkdir -p \
              "$home/.config" \
              "$home/.cache" \
              "$home/.local/state" \
              "$home/.local/share/tu" \
              "$project/.git"
            printf '%s\n' 'function example() {' 'return 1' '}' > "$project/target.js"

            HOME="$home" \
            XDG_CONFIG_HOME="$home/.config" \
            XDG_CACHE_HOME="$home/.cache" \
            XDG_STATE_HOME="$home/.local/state" \
            XDG_DATA_HOME="$home/.local/share" \
            TU_INDENTATION_FILE="$project/target.js" \
            TU_EXPECT_INDENTATION="$expected" \
              ${config.packages.tu}/bin/tu --headless "$project/target.js" \
                "+luafile ${../tests/indentation.lua}"
          }

          mkdir -p "$TMPDIR/tabs" "$TMPDIR/spaces" "$TMPDIR/editorconfig"
          printf '%s\n' 'function neighbor() {' $'\treturn 1' '}' > "$TMPDIR/tabs/neighbor.js"
          printf '%s\n' 'function neighbor() {' '  return 1' '}' > "$TMPDIR/spaces/neighbor.js"
          printf '%s\n' 'root = true' "" '[*.js]' 'indent_style = space' 'indent_size = 2' \
            > "$TMPDIR/editorconfig/.editorconfig"

          run_case tabs tabs
          run_case spaces spaces
          run_case editorconfig spaces
          run_case fallback tabs
          touch "$out"
        '';

        tu-lsp = pkgs.runCommand "tu-lsp-check" { } ''
          export HOME="$TMPDIR/home"
          export XDG_CONFIG_HOME="$HOME/.config"
          export XDG_CACHE_HOME="$HOME/.cache"
          export XDG_STATE_HOME="$HOME/.local/state"
          export XDG_DATA_HOME="$HOME/.local/share"
          export TU_LSP_SMOKE_DIR="$TMPDIR/lsp-smoke"
          mkdir -p "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME" "$XDG_STATE_HOME" "$XDG_DATA_HOME/tu" "$TU_LSP_SMOKE_DIR"
          cp ${../.emmyrc.json} "$TU_LSP_SMOKE_DIR/.emmyrc.json"
          printf '%s\n' 'vim.g.tu_lsp_smoke = true' 'print(TU_LSP_UNKNOWN_GLOBAL)' > "$TU_LSP_SMOKE_DIR/smoke.lua"
          printf '%s\n' '{ value = 1; }' > "$TU_LSP_SMOKE_DIR/smoke.nix"
          ${config.packages.tu}/bin/tu --headless \
            "+luafile ${../tests/lsp-smoke.lua}"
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
                  TU_LANGUAGE_FILE="$root/$file" \
                  TU_LANGUAGE_FILETYPE="$filetype" \
                  TU_LANGUAGE_SERVERS="$servers" \
                  TU_LANGUAGE_USER_EVENT="$user_event" \
                    timeout 45 ${config.packages.tu}/bin/tu \
                      --cmd "luafile ${../tests/pre-init.lua}" \
                      --headless "$root/$file" "+luafile ${../tests/language-smoke.lua}"
                )
              done < ${../tests/language-cases.txt}
              touch "$out"
            '';
      };
    };
}
