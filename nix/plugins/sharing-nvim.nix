{
  vimUtils,
  src,
}:
vimUtils.buildVimPlugin {
  pname = "sharing.nvim";
  version = src.shortRev or src.lastModifiedDate or "unstable";
  inherit src;

  meta = {
    description = "Small quality-of-life helpers for collaborative Neovim sessions";
    homepage = "https://github.com/redxtech/sharing.nvim";
  };
}
