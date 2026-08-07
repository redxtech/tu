{
  inputs,
  pkgs,
}:
let
  system = pkgs.stdenv.hostPlatform.system;
  nnp = inputs.nix-neovim-plugins.packages.${system};

  noCheck = package: package.overrideAttrs { doCheck = false; };

  # NixNeovimPlugins is the primary source. nixpkgs is deliberately only a
  # fallback for plugins that may temporarily disappear from its generated set.
  # NNP packages are generated without dependency metadata, so their isolated
  # require checks can fail even though the complete wrapped runtime is valid.
  fromSources =
    nnpName: nixpkgsName:
    if builtins.hasAttr nnpName nnp then
      noCheck (builtins.getAttr nnpName nnp)
    else
      builtins.getAttr nixpkgsName pkgs.vimPlugins;

  supermaven-agent = pkgs.callPackage ./supermaven-agent.nix { };
  supermaven-unpatched = fromSources "supermaven-nvim-supermaven-inc" "supermaven-nvim";
  supermaven-nvim = supermaven-unpatched.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace lua/supermaven-nvim/binary/binary_fetcher.lua \
        --replace-fail 'return self:local_binary_parent_path() .. "/sm-agent"' \
        'return "${supermaven-agent}/bin/sm-agent"'
    '';
  });
in
{
  inherit supermaven-agent;

  lze = fromSources "lze-BirdeeHub" "lze";
  lzextras = inputs.lzextras.packages.${system}.default;

  blink-cmp = inputs.blink-cmp.packages.${system}.default;
  blink-pairs = inputs.blink-pairs.packages.${system}.default;
  blink-nvim = noCheck inputs.blink-nvim.packages.${system}.default;
  blink-indent = fromSources "blink-indent-saghen" "blink-indent";

  nvim-lspconfig = fromSources "nvim-lspconfig-neovim" "nvim-lspconfig";
  telescope-nvim = fromSources "telescope-nvim-nvim-telescope" "telescope-nvim";
  bufferline-nvim = fromSources "bufferline-nvim-akinsho" "bufferline-nvim";
  lualine-nvim = fromSources "lualine-nvim-nvim-lualine" "lualine-nvim";
  neogit = fromSources "neogit-NeogitOrg" "neogit";

  plenary-nvim = fromSources "plenary-nvim-nvim-lua" "plenary-nvim";
  diffview-nvim = fromSources "diffview-nvim-sindrets" "diffview-nvim";
  nvim-web-devicons = fromSources "nvim-web-devicons-nvim-tree" "nvim-web-devicons";
  nui-nvim = fromSources "nui-nvim-MunifTanjim" "nui-nvim";

  dracula-nvim = inputs.dracula.packages.${system}.default;
  neovim-project = fromSources "neovim-project-coffebar" "neovim-project";
  neovim-session-manager = fromSources "neovim-session-manager-Shatur" "neovim-session-manager";
  instant-nvim = fromSources "instant-nvim-jbyuki" "instant-nvim";
  gitlinker-nvim = fromSources "gitlinker-linrongbin16-linrongbin16" "gitlinker-nvim";
  inherit supermaven-nvim;

  sharing-nvim = pkgs.callPackage ./sharing-nvim.nix {
    src = inputs.sharing-src;
  };
}
