# nix-system-modules

Reusable NixOS system-level modules in the `nix-platform` ecosystem. These modules manage host packages, kernel parameters, hardware daemons, system services, and rootless virtualization pre-configurations under the `nsModules.*` namespace.

See the [nix-platform README](../README.md) for overall architecture and [AGENTS.md §3](../AGENTS.md#3-module-isolation) for boundary rules.

---

## Repository Role & Relationships

- **Depends on**:
    - `nixpkgs` (stable NixOS channel).
    - [impermanence](https://github.com/nix-community/impermanence) (ephemeral root filesystem persistence).
    - [quadlet-nix](https://github.com/SEIAROTg/quadlet-nix) (system-level Quadlet configuration).
    - [nixos-vscode-server](https://github.com/nix-community/nixos-vscode-server) (system-level VS Code server service).
- **Depended on by**:
    - [nix-system-config](../nix-system-config/README.md) imports this repository as a flake input (`inputs.nix-system-modules.nixosModules.default`).

---

## Available Modules (`modules/`)

All active modules are statically exported via `modules/default.nix` under the `nsModules.*` namespace. This list is kept in sync automatically by `/nix-platform-documenter`:

<!-- BEGIN:AUTO_LIST -->

| Module                                                                       | Namespace                             | Purpose & Scope                                           |
| :--------------------------------------------------------------------------- | :------------------------------------ | :-------------------------------------------------------- |
| **[nsCrowdsecFirewallBouncer](modules/nsCrowdsecFirewallBouncer/README.md)** | `nsModules.nsCrowdsecFirewallBouncer` | CrowdSec firewall bouncer for nftables threat blocking.   |
| **[nsNodeExporter](modules/nsNodeExporter/README.md)**                       | `nsModules.nsNodeExporter`            | Prometheus Node Exporter host metrics collection service. |
| **[nsPersistence](modules/nsPersistence/README.md)**                         | `nsModules.nsPersistence`             | Universal Quadlet and system impermanence mapping.        |
| **[nsPodman](modules/nsPodman/README.md)**                                   | `nsModules.nsPodman`                  | Rootless Podman engine.                                   |
| **[nsTailscale](modules/nsTailscale/README.md)**                             | `nsModules.nsTailscale`               | Tailscale mesh networking daemon.                         |
| **[nsVscodeServer](modules/nsVscodeServer/README.md)**                       | `nsModules.nsVscodeServer`            | VS Code Server and nix-ld support.                        |

### Dormant & Reference Modules

- [`nsDockerRootless`](modules/nsDockerRootless/README.md): Rootless Docker daemon.
- `nsTemplate`: Canonical starter template for authoring new modules (validated in CI).
- [`nsTestQuadlet`](modules/nsTestQuadlet/README.md): Test Quadlet container definition.
- [`nsWireguardHost`](modules/nsWireguardHost/README.md): Host-level WireGuard VPN Interface.

<!-- END:AUTO_LIST -->

---

## Usage

Enable and configure modules directly within a host's `configuration.nix`:

```nix
{
  # Enable required host-level system modules
  nsModules.nsPodman.enable = true;
  nsModules.nsNodeExporter.enable = true;
  nsModules.nsTailscale.enable = true;
}
```

Every module exposes typed options documented in its respective directory.

---

## Documentation Policy

Individual module `README.md` files and the module list above are generated automatically. Never manually edit module READMEs — see [AGENTS.md §6](../AGENTS.md#6-automated-documentation) and `/nix-platform-documenter`.
