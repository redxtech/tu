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

## Plugin sources

Plugin selection is centralized in `nix/plugins/default.nix`:

1. [NixNeovimPlugins](https://github.com/NixNeovim/NixNeovimPlugins) is the
   primary source.
2. `pkgs.vimPlugins` is the fallback.
3. Plugins with useful upstream flakes use those flakes where requested:
   `blink.cmp`, `blink.pairs`, `blink.nvim`, `lzextras`, and the Dracula fork.
4. `sharing.nvim`, which is in neither collection and has no flake, is packaged
   locally in `nix/plugins/sharing-nvim.nix`.

The Supermaven agent is fetched reproducibly by Nix and the plugin is patched to
use the immutable store path instead of downloading an executable at runtime.

## External services and applications

Supermaven starts automatically on `InsertEnter` and transmits editor context to
Supermaven's external service to provide suggestions. The
`<leader>Y` visual-mode paste mapping uploads only the selected text to
`paste.super.fish`, and only when the mapping is invoked. Collaboration features
(`instant.nvim` and `sharing.nvim`) and Git-link features use external/network
applications when their commands or mappings are invoked.

Configuration is split under `config/lua/twu/` into `core`, `bufferline`,
`statusline`, `git`, `langs`, and `ai` categories.

## Development and checks

```console
nix develop
nix fmt
nix flake check -L --accept-flake-config
```

The checks build both packages, launch `tu` headlessly, verify that an empty
home makes `tu-dev` use the bundled fallback, and exercise the natural
`lzextras` LSP activation path for both Lua (`lua_ls`) and Nix (`nixd`).

Only x86_64 Linux is currently exposed. The locked nixpkgs-unstable 26.11 has
removed x86_64 Darwin support; Darwin can be re-added to `systems` if upstream
support returns, without changing the wrapper or Lua layout.

## Cachix and CI

The flake declares the public `gabedunn` and `nix-community` caches. Nix can
substitute from them only when you accept the flake configuration (for example,
with `--accept-flake-config`) or trust the same settings in your Nix
configuration. To use the `gabedunn` cache manually:

```console
nix run nixpkgs#cachix -- use gabedunn
```

`.github/workflows/ci.yml` runs the flake checks on x86_64 Linux. Configure a
repository secret named `CACHIX_AUTH_TOKEN` with write access to the `gabedunn`
cache; `cachix/cachix-action` will push outputs produced by the job.
