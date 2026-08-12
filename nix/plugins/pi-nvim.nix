{
  vimUtils,
  src,
}:
vimUtils.buildVimPlugin {
  pname = "pi.nvim";
  version = src.shortRev or src.lastModifiedDate or "unstable";
  inherit src;

  meta = {
    description = "Neovim interface for the pi coding agent";
    homepage = "https://github.com/alex35mil/pi.nvim";
  };
}
