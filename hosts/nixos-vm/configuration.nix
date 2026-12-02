{ config, pkgs, inputs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # Bootloader (UEFI)
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Networking
  networking.hostName = "nixos-vm";
  networking.networkmanager.enable = true;
  networking.firewall.trustedInterfaces = [ "tailscale0" ];

  # Nix settings (Flakes + automatic store optimisation)
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
  };

  # Allow standard dynamically-linked Linux binaries (e.g. agy) to run natively
  programs.nix-ld.enable = true;

  # Timezone & locale
  time.timeZone = "America/Phoenix";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # GNOME Desktop Environment
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # Keymap
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Printing
  services.printing.enable = true;

  # Audio (PipeWire)
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # VMware Guest Tools (desktop build: clipboard, auto-resize, drag-and-drop)
  virtualisation.vmware.guest = {
    enable = true;
    headless = false;
  };

  # Remote access (OpenSSH + Tailscale)
  services.openssh.enable = true;
  services.tailscale.enable = true;

  # Zsh as default login shell
  programs.zsh.enable = true;

  # Fonts (Nerd Font for WezTerm + Starship glyphs)
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  # User account
  users.users.cisco = {
    isNormalUser = true;
    description = "cisco";
    shell = pkgs.zsh;
    extraGroups = [ "networkmanager" "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICK0uILwlU+S7AvIqakXonyKni9lN4T7wJq2tyPnfyKW cisco@wsl-ubuntu-firstmate"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDu5WXNwUn6AwJ6hPi4qbYrtfEFGUQiB18fc7MwE2E4g ciscocarr22@gmail.com"
    ];
  };

  # Home Manager (integrated as a NixOS module)
  home-manager = {
    extraSpecialArgs = { inherit inputs; };
    useGlobalPkgs = true;
    useUserPackages = true;
    users.cisco = import ./home.nix;
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Programs & lean system packages
  programs.firefox.enable = true;

  environment.systemPackages = with pkgs; [
    git
    curl
    ripgrep
    fd
    tailscale
  ];

  # Do NOT change unless you understand the NixOS stateVersion semantics
  system.stateVersion = "26.05";
}
