{ inputs
, config
, lib
, pkgs
, username
, platform
, ...
}:
let
  pyp = pkgs.python312Packages;
  mkOutOfStoreSymlink = config.lib.file.mkOutOfStoreSymlink;
in
{
  imports = [
    ./users.nix
    ./tmux.nix
    ./home/${platform}.nix # platform specific configuration [ nixos, non-nixos, macos ]
  ];
  home.file = {
    ".local/bin/git-stack-pr".source = mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/dotfiles/dot/bin/git-stack-pr";
    ".local/bin/git-fpush".source = mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/dotfiles/dot/bin/git-fpush";
    ".local/bin/git-fixup".source = mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/dotfiles/dot/bin/git-fixup";
    ".local/bin/git-wapply".source = mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/dotfiles/dot/bin/git-wapply";
    ".local/bin/git-lp-clone".source = mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/dotfiles/dot/bin/git-lp-clone.sh";
    ".local/bin/ghostty-stream".source = mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/dotfiles/dot/bin/ghostty-stream";
    ".config/starship.toml".source = mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/dotfiles/dot/starship.toml";
    ".complete_alias".source = mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/dotfiles/dot/complete_alias";
    ".tmux-completion".source = mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/dotfiles/dot/tmux-completion";
    ".config/nvim".source = mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/dotfiles/dot/nvim";
  };

  home.activation = {
    fzf = lib.hm.dag.entryAfter [ "installPackages" ] ''
      $DRY_RUN_CMD mkdir -p ~/.local/share/bash-completion/completions
      PATH="${pkgs.fzf}/bin:$HOME/.local/bin:$PATH" $DRY_RUN_CMD \
          fzf --bash > ~/.local/share/bash-completion/completions/fzf
    '';
    pipx-poetry = lib.hm.dag.entryAfter [ "installPackages" ] ''
      $DRY_RUN_CMD mkdir -p ~/.local/share/bash-completion/completions
      PATH="${pkgs.pipx}/bin:$HOME/.local/bin:$PATH" $DRY_RUN_CMD pipx install poetry
      PATH="${pkgs.pipx}/bin:$HOME/.local/bin:$PATH" $DRY_RUN_CMD poetry completions \
        bash > ~/.local/share/bash-completion/completions/poetry
    '';
    pipx-pre-commit = lib.hm.dag.entryAfter [ "installPackages" ] ''
      PATH="${pkgs.pipx}/bin:$HOME/.local/bin:$PATH" $DRY_RUN_CMD pipx install pre-commit
    '';
  };

  home.packages = with pkgs; [
    inputs.sparse.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.sdwire-cli.packages.${pkgs.stdenv.hostPlatform.system}.default
    tmux
    fzf
    tio
    pyp.pipx
    sd-mux-ctrl
  ];
}
