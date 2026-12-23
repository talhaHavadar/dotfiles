{
  pkgs,
  modulesPath,
  ...
}:
{
  imports = [
    ./zen-browser
    ./neovim
    ./ghostty
    ./kitty
    ./zed-editor
    ./handy
    ./hammerspoon
  ];
}
