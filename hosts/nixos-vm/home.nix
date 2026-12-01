{ config, pkgs, inputs, ... }:

{
  imports = [
    ../../modules/home-manager/zsh.nix
    ../../modules/home-manager/starship.nix
    ../../modules/home-manager/wezterm.nix
    ../../modules/home-manager/herdr.nix
  ];

  home.username = "cisco";
  home.homeDirectory = "/home/cisco";

  # Ensure ~/.local/bin (for herdr, agy, etc.) is on PATH
  home.sessionPath = [ "$HOME/.local/bin" ];

  # User-level CLI packages
  home.packages = with pkgs; [
    fzf
    bat
    eza
    jq
  ];

  # Git & GitHub CLI
  programs.git = {
    enable = true;
    settings = {
      user.name = "Francisco Carranza";
      user.email = "ciscocarr22@gmail.com";
      init.defaultBranch = "main";
    };
  };

  programs.gh = {
    enable = true;
    settings.git_protocol = "https";
  };

  # Neovim (aliases vi/vim -> nvim)
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
  };

  # Let Home Manager install and manage itself
  programs.home-manager.enable = true;

  # Do NOT change without checking Home Manager release notes
  home.stateVersion = "26.05";
}
