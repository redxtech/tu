{
  vimUtils,
  src,
}:
vimUtils.buildVimPlugin {
  pname = "wt.nvim";
  version = src.shortRev or src.lastModifiedDate or "unstable";
  inherit src;

  meta = {
    description = "Neovim plugin for the Worktrunk git worktree manager";
    homepage = "https://github.com/emeren/wt.nvim";
  };
}
