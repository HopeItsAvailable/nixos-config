{ config, pkgs, inputs, ... }:

{
  home.username = "cisco";
  home.homeDirectory = "/home/cisco";

  # User-level packages
  home.packages = with pkgs; [
    fzf
    bat
    eza
    jq
  ];

  # Git configuration
  programs.git = {
    enable = true;
    settings = {
      user.name = "Francisco Carranza";
      user.email = "ciscocarr22@gmail.com";
      init.defaultBranch = "main";
    };
  };

  # Neovim
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
  };

  # Bash with handy NixOS rebuild aliases
  programs.bash = {
    enable = true;
    shellAliases = {
      nrs = "sudo nixos-rebuild switch --flake ~/nixos-config#nixos-vm";
      nrt = "sudo nixos-rebuild test --flake ~/nixos-config#nixos-vm";
      nfu = "nix flake update --flake ~/nixos-config";
    };
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  # Do NOT change without checking Home Manager release notes
  home.stateVersion = "26.05";
}
