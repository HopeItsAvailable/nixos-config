{ config, pkgs, ... }:

{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    history = {
      size = 10000;
      save = 10000;
      ignoreDups = true;
      share = true;
    };

    shellAliases = {
      # General
      reload = "exec zsh";
      ll = "ls -ah";
      l = "ls -h";
      cls = "clear";
      ac = "agy --dangerously-skip-permissions";
      source-py = "source .venv/bin/activate";

      # NixOS flake helpers
      nrs = "sudo nixos-rebuild switch --flake ~/nixos-config#nixos-vm";
      nrt = "sudo nixos-rebuild test --flake ~/nixos-config#nixos-vm";
      nfu = "nix flake update --flake ~/nixos-config";
    };

    initContent = ''
      # Connect to live Firstmate (Herdr in WSL2 on Windows host) over Tailscale
      fm() {
        local ts_host="100.89.102.21"
        local remote_cmd="/home/cisco/.local/bin/fm"
        [[ "$#" -gt 0 ]] && remote_cmd+=" ''${(j: :)''${(@q)@}}"
        if [[ -t 0 && -t 1 ]]; then
          ssh -t -p 2222 -o ConnectTimeout=5 -o ServerAliveInterval=15 -o ServerAliveCountMax=3 "cisco@''${ts_host}" "''${remote_cmd}"
          printf '\e[?1000l\e[?1002l\e[?1003l\e[?1005l\e[?1006l\e[?1015l\e[?1004l'
        else
          ssh -p 2222 -o ConnectTimeout=5 -o ServerAliveInterval=15 -o ServerAliveCountMax=3 "cisco@''${ts_host}" "''${remote_cmd}"
        fi
      }
    '';
  };
}
