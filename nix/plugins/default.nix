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
  inherit supermaven-agent supermaven-nvim;

  lze = fromSources "lze-BirdeeHub" "lze";
  lzextras = inputs.lzextras.packages.${system}.default;

  blink-cmp = inputs.blink-cmp.packages.${system}.default;
  blink-pairs = inputs.blink-pairs.packages.${system}.default;
  blink-nvim = noCheck inputs.blink-nvim.packages.${system}.default;
  blink-indent = fromSources "blink-indent-saghen" "blink-indent";

  dracula-nvim = pkgs.callPackage ./dracula-nvim.nix { src = inputs.dracula-src; };
  sharing-nvim = pkgs.callPackage ./sharing-nvim.nix { src = inputs.sharing-src; };
  # nixpkgs' pi-nvim attribute is a different project.
  pi-nvim = pkgs.callPackage ./pi-nvim.nix { src = inputs.pi-nvim-src; };
  wt-nvim = pkgs.callPackage ./wt-nvim.nix { src = inputs.wt-nvim-src; };

  any-jump-vim = fromSources "any-jump-vim-pechorin" "any-jump-vim";
  better-escape-nvim = fromSources "better-escape-nvim-max397574" "better-escape-nvim";
  bufferline-nvim = fromSources "bufferline-nvim-akinsho" "bufferline-nvim";
  crates-nvim = fromSources "crates-nvim-Saecki" "crates-nvim";
  dashboard-nvim = fromSources "dashboard-nvim-nvimdev" "dashboard-nvim";
  diagflow-nvim = fromSources "diagflow-nvim-dgagn" "diagflow-nvim";
  diffview-nvim = fromSources "diffview-nvim-sindrets" "diffview-nvim";
  dressing-nvim = fromSources "dressing-nvim-stevearc" "dressing-nvim";
  edgy-nvim = fromSources "edgy-nvim-folke" "edgy-nvim";
  efmls-configs-nvim = fromSources "efmls-configs-nvim-creativenull" "efmls-configs-nvim";
  fastaction-nvim = fromSources "fastaction-nvim-Chaitanyabsprip" "fastaction-nvim";
  fidget-nvim = fromSources "fidget-nvim-j-hui" "fidget-nvim";
  filler-begone-nvim = fromSources "filler-begone-nvim-saghen" "filler-begone-nvim";
  flash-nvim = fromSources "flash-nvim-folke" "flash-nvim";
  flatten-nvim = fromSources "flatten-nvim-willothy" "flatten-nvim";
  friendly-snippets = fromSources "friendly-snippets-rafamadriz" "friendly-snippets";
  gitlinker-nvim = fromSources "gitlinker-linrongbin16-linrongbin16" "gitlinker-nvim";
  gitsigns-nvim = fromSources "gitsigns-nvim-lewis6991" "gitsigns-nvim";
  goto-preview = fromSources "goto-preview-rmagatti" "goto-preview";
  helpview-nvim = fromSources "helpview-nvim-OXY2DEV" "helpview-nvim";
  img-clip-nvim = fromSources "img-clip-nvim-HakonHarnes" "img-clip-nvim";
  incline-nvim = fromSources "incline-nvim-b0o" "incline-nvim";
  instant-nvim = fromSources "instant-nvim-jbyuki" "instant-nvim";
  lazydev-nvim = fromSources "lazydev-nvim-folke" "lazydev-nvim";
  live-rename-nvim = fromSources "live-rename-nvim-saecki" "live-rename-nvim";
  lsp-format-nvim = fromSources "lsp-format-nvim-lukas-reineke" "lsp-format-nvim";
  lsp-lines-nvim = fromSources "lsp-lines-nvim-whynothugo" "lsp_lines-nvim";
  lualine-nvim = fromSources "lualine-nvim-nvim-lualine" "lualine-nvim";
  luvit-meta = fromSources "luvit-meta-Bilal2453" "luvit-meta";
  mini-nvim = fromSources "mini-nvim-nvim-mini" "mini-nvim";
  neogit = fromSources "neogit-NeogitOrg" "neogit";
  neovim-project = fromSources "neovim-project-coffebar" "neovim-project";
  neovim-session-manager = fromSources "neovim-session-manager-Shatur" "neovim-session-manager";
  nix-develop-nvim = fromSources "nix-develop-nvim-figsoda" "nix-develop-nvim";
  nix-reaver-nvim = fromSources "nix-reaver-nvim-redxtech" "nix-reaver-nvim";
  noice-nvim = fromSources "noice-nvim-folke" "noice-nvim";
  nui-nvim = fromSources "nui-nvim-MunifTanjim" "nui-nvim";
  numb-nvim = fromSources "numb-nvim-nacro90" "numb-nvim";
  nvim-colorizer = fromSources "nvim-colorizer-catgoose-catgoose" "nvim-colorizer";
  nvim-dap = fromSources "nvim-dap-mfussenegger" "nvim-dap";
  nvim-lightbulb = fromSources "nvim-lightbulb-kosayoda" "nvim-lightbulb";
  nvim-lspconfig = fromSources "nvim-lspconfig-neovim" "nvim-lspconfig";
  nvim-navbuddy = fromSources "nvim-navbuddy-SmiteshP" "nvim-navbuddy";
  nvim-navic = fromSources "nvim-navic-SmiteshP" "nvim-navic";
  nvim-notify = fromSources "nvim-notify-rcarriga" "nvim-notify";
  nvim-numbertoggle = fromSources "nvim-numbertoggle-sitiom" "nvim-numbertoggle";
  nvim-silicon = fromSources "nvim-silicon-krivahtoo" "nvim-silicon";
  nvim-snippets = fromSources "nvim-snippets-garymjr" "nvim-snippets";
  nvim-spectre = fromSources "nvim-spectre-nvim-pack" "nvim-spectre";
  nvim-spider = fromSources "nvim-spider-chrisgrieser" "nvim-spider";
  nvim-treesitter = pkgs.vimPlugins.nvim-treesitter.withAllGrammars;
  nvim-treesitter-textobjects = fromSources "nvim-treesitter-textobjects-nvim-treesitter" "nvim-treesitter-textobjects";
  nvim-ts-autotag = fromSources "nvim-ts-autotag-windwp" "nvim-ts-autotag";
  nvim-ufo = fromSources "nvim-ufo-kevinhwang91" "nvim-ufo";
  nvim-vtsls = fromSources "nvim-vtsls-yioneko" "nvim-vtsls";
  nvim-web-devicons = fromSources "nvim-web-devicons-nvim-tree" "nvim-web-devicons";
  oil-nvim = fromSources "oil-nvim-stevearc" "oil-nvim";
  overseer-nvim = fromSources "overseer-nvim-stevearc" "overseer-nvim";
  plenary-nvim = fromSources "plenary-nvim-nvim-lua" "plenary-nvim";
  promise-async = fromSources "promise-async-kevinhwang91" "promise-async";
  rustaceanvim = fromSources "rustaceanvim-mrcjkb" "rustaceanvim";
  satellite-nvim = fromSources "satellite-nvim-lewis6991" "satellite-nvim";
  screenkey-nvim = fromSources "screenkey-nvim-NStefan002" "screenkey-nvim";
  scrollofffraction-nvim = fromSources "scrollofffraction-nvim-nkakouros-original" "scrollofffraction-nvim";
  guess-indent-nvim = fromSources "guess-indent-nvim-NMAC427" "guess-indent-nvim";
  smart-open-nvim = fromSources "smart-open-nvim-danielfalk" "smart-open-nvim";
  sort-nvim = fromSources "sort-nvim-sQVe" "sort-nvim";
  sqlite-lua = fromSources "sqlite-lua-kkharji" "sqlite-lua";
  tabs-vs-spaces-nvim = fromSources "tabs-vs-spaces-nvim-tenxsoydev" "tabs-vs-spaces-nvim";
  # NNP omits the compiled fzy-lua-native dependency. The nixpkgs build carries
  # it inside the plugin, but its metadata also propagates a second Telescope
  # package into pack/start. Drop only that redundant dependency so lze can
  # source our NNP-backed optional Telescope package and retain its command.
  telescope-fzy-native-nvim = pkgs.vimPlugins.telescope-fzy-native-nvim.overrideAttrs (_: {
    dependencies = [ ];
  });
  telescope-nvim = fromSources "telescope-nvim-nvim-telescope" "telescope-nvim";
  telescope-repo-nvim = fromSources "telescope-repo-nvim-cljoly" "telescope-repo-nvim";
  telescope-zoxide = fromSources "telescope-zoxide-jvgrootveld" "telescope-zoxide";
  tiny-code-action-nvim = fromSources "tiny-code-action-nvim-rachartier" "tiny-code-action-nvim";
  tiny-devicons-auto-colors-nvim = fromSources "tiny-devicons-auto-colors-nvim-rachartier" "tiny-devicons-auto-colors-nvim";
  todo-comments-nvim = fromSources "todo-comments-nvim-folke" "todo-comments-nvim";
  toggleterm-nvim = fromSources "toggleterm-nvim-akinsho" "toggleterm-nvim";
  treesj = fromSources "treesj-Wansmer" "treesj";
  trouble-nvim = fromSources "trouble-nvim-folke" "trouble-nvim";
  tsc-nvim = fromSources "tsc-nvim-dmmulroy" "tsc-nvim";
  url-open = fromSources "url-open-sontungexpt" "url-open";
  venv-selector-nvim = fromSources "venv-selector-nvim-linux-cultist" "venv-selector-nvim";
  vim-helm = fromSources "vim-helm-towolf" "vim-helm";
  which-key-nvim = fromSources "which-key-nvim-folke" "which-key-nvim";
}
