{ config, pkgs, ... }:

{
  programs.starship = {
    enable = true;
    enableZshIntegration = true;

    settings = {
      add_newline = false;
      scan_timeout = 100;
      format = "$directory$git_branch$git_status$python$cmd_duration$line_break$character";

      character = {
        success_symbol = "[❯](purple)";
        error_symbol = "[❯](red)";
      };

      cmd_duration = {
        format = "[$duration]($style) ";
      };

      python = {
        style = "bold yellow";
        disabled = false;
        format = ''[(\($virtualenv\)) ]($style)'';
      };
    };
  };
}
