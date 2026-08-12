# twu

A portable, fully configured Neovim environment built with
[`flake-parts`](https://github.com/hercules-ci/flake-parts) and
[`nix-wrapper-modules`](https://github.com/BirdeeHub/nix-wrapper-modules).
Plugins and their configuration are bundled into the package; no plugin manager
performs network access at runtime. [`lze`](https://github.com/BirdeeHub/lze)
only controls when bundled plugins are loaded.

## Run

```console
nix run .
```

The flake exports:

- `packages.x86_64-linux.tu` — the main `tu` executable with immutable bundled
  configuration.
- `packages.<system>.tu-dev` — a `tu-dev` executable with the same bundled
  plugins that reads configuration from `~/.config/twu`.
- `packages.<system>.default` — an alias of `tu`.

Build or install explicitly with:

```console
nix build .#tu
nix build .#tu-dev
nix profile install .#tu
```

## Development configuration

`tu-dev` looks for `~/.config/twu/init.lua` (or `init.vim`). A convenient setup
for changing this checkout's Lua without rebuilding is:

```console
mkdir -p ~/.config
ln -s "$PWD/config" ~/.config/twu
nix run .#tu-dev
```

If the development init file is absent, `tu-dev` shows a warning and falls back
to the immutable bundled configuration. It never loads `~/.config/nvim`.

## Home Manager

```nix
{
  imports = [ inputs.twu.homeManagerModules.default ];

  wrappers.tu.enable = true;
}
```

The module installs `tu` into `home.packages` and sets `EDITOR` and `MANPAGER`.
The named module is also available as `homeManagerModules.tu`.

### Neovim nightly

The default is `pkgs.neovim-unwrapped` from nixpkgs-unstable. The nightly overlay
is already an input, and the wrapper exposes a single switch:

```nix
{
  wrappers.tu = {
    enable = true;
    twu.neovim.useNightly = true;
  };
}
```

Downstream flakes can make the same choice while wrapping the exported wrapper:

```nix
inputs.twu.wrappers.tu.wrap {
  inherit pkgs;
  twu.neovim.useNightly = true;
}
```

To make this repository's `packages.*.tu` nightly by default, set
`twu.neovim.useNightly = true` in `nix/tu.nix`.

## Included configuration

This flake ports the enabled configuration from
[`redxtech/tu`](https://github.com/redxtech/tu) at revision
`49aa4fa5b1b7ee1c2b936ef3c26ae3348beeb442` while replacing nixCats and
Lazy.nvim with `nix-wrapper-modules`, `lze`, and `lzextras`.

Highlights include:

- Blink completion, snippets, pairs, indentation, character toggles, and file
  tree.
- In-editor pi coding-agent sessions with image attachments, plus Supermaven
  inline suggestions.
- Telescope with native fzy matching, smart-open history, repository search,
  and zoxide integration.
- Native LSP configuration, live rename, code-action pickers, Navbuddy,
  diagnostics through Trouble/diagflow/lsp_lines, and asynchronous formatting
  through EFM and lsp-format.
- Treesitter parsers bundled for all grammars, Treesj structural joining,
  Spectre workspace replacement, Mini text objects/surround/buffer removal,
  and Flash/Spider movement.
- Dracula UI with dashboard, bufferline, lualine/Navic, Incline, Edgy, Noice,
  Fidget, notifications, scrollbar, TODO highlighting, color previews, and
  which-key.
- Neogit, Diffview, Gitsigns, and Gitlinker integration.
- Projects and sessions, Oil, ToggleTerm, Overseer, UFO folds, URL opening,
  Nix shell/revision helpers, code screenshots, collaboration, and screen-key
  display.
- `nvim-dap` plus bundled GDB, LLDB, and debugpy. The upstream configuration
  currently leaves Debugmaster disabled and adapter selection to each project.

Language tooling is bundled for Lua, Nix, shell, Elixir, Go, Markdown, Python,
Rust, Terraform, TOML, YAML/Kubernetes/Helm, and web projects including
JavaScript, TypeScript, JSON, HTML, CSS, GraphQL, Svelte, Tailwind, and Vue.
The closure includes the configured language servers, formatters, linters, Rust
and Go toolchains, Terraform tools, and every Treesitter grammar; installation
is therefore substantially larger than a minimal Neovim package, but it does
not depend on Mason or runtime downloads.

Configuration remains divided by concern under `config/lua/twu/`: `core`,
`bufferline`, `statusline`, `git`, `langs`, `utils`, `debug`, and `ai`.

## Plugin sources

Plugin selection is centralized in `nix/plugins/default.nix`:

1. [NixNeovimPlugins](https://github.com/NixNeovim/NixNeovimPlugins) is the
   primary source.
2. `pkgs.vimPlugins` is the fallback.
3. Plugins with useful upstream flakes use those flakes where requested:
   `blink.cmp`, `blink.pairs`, `blink.nvim`, `lzextras`, and the Dracula fork.
4. `sharing.nvim`, which is in neither collection and has no flake, is packaged
   locally in `nix/plugins/sharing-nvim.nix`.
5. `alex35mil/pi.nvim` is packaged locally from a source input because the
   `vimPlugins.pi-nvim` attribute refers to a different project.

The Supermaven agent is fetched reproducibly by Nix and the plugin is patched to
use the immutable store path instead of downloading an executable at runtime.
The bundled `pi` executable comes from the `pi` package exported by
[`numtide/llm-agents.nix`](https://github.com/numtide/llm-agents.nix).
The four `moveline.nvim` mappings are implemented with native Neovim commands:
both available package sets expose only unbuilt Rust source without a lockfile,
so the native mappings avoid an unreproducible runtime Cargo build.

## External services and applications

Supermaven starts automatically on `InsertEnter` and transmits editor context to
Supermaven's external service to provide suggestions. `pi.nvim` starts the bundled
`pi` executable only when a Pi command is invoked; its network activity depends
on the configured pi model provider. The `<leader>Y` visual-mode paste mapping
uploads only the selected text to `paste.super.fish`, and only when the mapping
is invoked. Collaboration features
(`instant.nvim` and `sharing.nvim`) and Git-link features use external/network
applications when their commands or mappings are invoked. `nix-reaver.nvim`
queries GitHub and Nix when explicitly invoked. URL-opening and Git-link
mappings launch the configured external browser, while Silicon runs the bundled
local screenshot tool. ToggleTerm and Overseer execute shells or project tasks
only after their mappings or commands are used.

## Development and checks

```console
nix develop
nix fmt
nix flake check -L --accept-flake-config
```

The checks build both packages, launch `tu` and `tu-dev` headlessly, and verify
that an empty home makes `tu-dev` use the bundled fallback. They also:

- reject duplicate plugin names across `pack/start` and `pack/opt`;
- load every offline-safe plugin first in an isolated Neovim process, checking
  its modules, surviving commands, dependency edges, and deferred errors;
- exercise real key, command, event, and filetype triggers;
- exercise natural `lzextras` LSP activation for Lua (`emmylua_ls`) and Nix
  (`nil_ls`); and
- open minimal Python, Go, TypeScript, shell, Terraform, YAML, and Rust projects,
  then require the expected language servers, capabilities, and buffer-local
  mappings.

External services are not contacted by the test suite.

Only x86_64 Linux is currently exposed. The locked nixpkgs-unstable 26.11 has
removed x86_64 Darwin support; Darwin can be re-added to `systems` if upstream
support returns, without changing the wrapper or Lua layout.

## Cachix and CI

The flake declares the public `gabedunn`, `nix-community`, and Numtide caches.
Nix can substitute from them only when you accept the flake configuration (for example,
with `--accept-flake-config`) or trust the same settings in your Nix
configuration. To use the `gabedunn` cache manually:

```console
nix run nixpkgs#cachix -- use gabedunn
```

`.github/workflows/ci.yml` runs the flake checks on x86_64 Linux. Configure a
repository secret named `CACHIX_AUTH_TOKEN` with write access to the `gabedunn`
cache; `cachix/cachix-action` will push outputs produced by the job.
