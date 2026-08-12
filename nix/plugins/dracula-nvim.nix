{
  vimUtils,
  src,
}:

vimUtils.buildVimPlugin {
  pname = "dracula.nvim";
  version = src.shortRev or src.lastModifiedDate or "unstable";
  inherit src;

  meta = {
    description = "Dracula colorscheme for Neovim written in Lua";
    homepage = "https://github.com/redxtech/dracula.nvim";
  };
}
