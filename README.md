# nixos-config

Declarative NixOS Flakes + Home Manager configuration.

## Layout

```text
.
├── flake.nix
├── hosts/
│   └── nixos-vm/
│       ├── configuration.nix
│       ├── hardware-configuration.nix
│       └── home.nix
└── modules/
    ├── nixos/
    └── home-manager/
```

## Usage

Rebuild and switch on `nixos-vm`:

```bash
sudo nixos-rebuild switch --flake ~/nixos-config#nixos-vm
```

Or use the shell aliases configured in `home.nix`:
- `nrs` — `nixos-rebuild switch`
- `nrt` — `nixos-rebuild test` (reverts on reboot)
- `nfu` — `nix flake update`
