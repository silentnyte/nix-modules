# nix-system-modules

Custom NixOS system-level modules (systemd services, node metrics, partition tools, virtualization) in the `nix-platform` ecosystem.

See the [nix-platform README](../README.md) for how this fits into the overall system.

---

## Repository Role & Relationships

- **Depends on**:
  - `nixpkgs` (stable NixOS 25.11 channel).
  - [disko](https://github.com/nix-community/disko) (declarative disk partition manager).
  - [impermanence](https://github.com/nix-community/impermanence) (ephemeral root filesystem persistence).
  - [quadlet-nix](https://github.com/SEIAROTg/quadlet-nix) (provides system-level Quadlet configuration).
  - [nixos-vscode-server](https://github.com/nix-community/nixos-vscode-server) (system-level VS Code server service).
- **Depended on by**:
  - [nix-system-config](../nix-system-config/README.md) imports this repository as a flake input (`nix-system-modules`), importing `nixosModules.default` so that all machines can configure system-level behaviors.

---

## Module Structure

Custom NixOS modules are located under `modules/` and exported via `nixosModules.default`:

- **nsBtrbkSnapshots**: Automated Btrfs snapshots and retention policy management via `btrbk`.
- **nsDockerRootless**: System-level configuration for running rootless Docker.
- **nsNodeExporter**: Prometheus Node Exporter configuration (metrics logging).
- **nsPersistence**: Ephemeral root filesystem persistence using `impermanence`.
- **nsPodman**: Host-level configurations for rootless Podman execution (UID/GID mappings, setuid helper packages, memory overrides).
- **nsQuadletNix**: System-level quadlet configuration.
- **nsRestic**: Declarative encrypted system and application backups using Restic.
- **nsTailscale**: Declarative Tailscale mesh networking with routing and auth key management.
- **nsVscodeServer**: System-level VS Code server deployment.
- **nsWireguardHost**: Host-level WireGuard interface and network configuration.
- **nsTemplate**: A baseline template for writing new system-level NixOS modules.
- **nsTestQuadlet**: Test configuration for checking Quadlet.

---

## Usage

In your host's NixOS `configuration.nix`, enable these modules:

```nix
{
  nsModules = lib.myLib.enableModules [
    "nsPodman"
    "nsNodeExporter"
  ];
}
```
Each module is disabled by default and exposes options to customize behavior (see `modules/<name>/default.nix`).
