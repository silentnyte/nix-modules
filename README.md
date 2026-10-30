# nix-system-modules

Reusable NixOS system-level modules in the `nix-platform` ecosystem. These modules manage host packages, kernel parameters, hardware daemons, system services, and rootless virtualization pre-configurations under the `nsModules.*` namespace.

See the [nix-platform README](../README.md) for overall architecture and [.agents/rules/module-isolation.md](../.agents/rules/module-isolation.md) for boundary rules.

---

## Repository Role & Relationships

- **Depends on**:
  - `nixpkgs` (stable NixOS 25.11 channel).
  - [impermanence](https://github.com/nix-community/impermanence) (ephemeral root filesystem persistence).
  - [quadlet-nix](https://github.com/SEIAROTg/quadlet-nix) (system-level Quadlet configuration).
  - [nixos-vscode-server](https://github.com/nix-community/nixos-vscode-server) (system-level VS Code server service).
- **Depended on by**:
  - [nix-system-config](../nix-system-config/README.md) imports this repository as a flake input (`inputs.nix-system-modules.nixosModules.default`).

---

## Available Modules (`modules/`)

All active modules are statically exported via `modules/default.nix` under the `nsModules.*` namespace:

| Module | Namespace | Purpose & Scope |
| :--- | :--- | :--- |
| **nsCrowdsecFirewallBouncer** | `nsModules.nsCrowdsecFirewallBouncer` | Host firewall bouncer integrating CrowdSec remediation with `nftables`. |
| **nsNodeExporter** | `nsModules.nsNodeExporter` | Prometheus Node Exporter service for host hardware and OS telemetry. |
| **nsPersistence** | `nsModules.nsPersistence` | Declarative root filesystem persistence on ZFS/Btrfs using `impermanence`. |
| **nsPodman** | `nsModules.nsPodman` | Host pre-configuration for rootless Podman (UID/GID subuid maps, setuid helpers, systemd limits). |
| **nsTailscale** | `nsModules.nsTailscale` | Declarative Tailscale daemon management, routing options, and auth key handling. |
| **nsVscodeServer** | `nsModules.nsVscodeServer` | Host-level Visual Studio Code remote server integration. |

### Dormant & Reference Modules
- **`nsBtrbkSnapshots`**: Automated Btrfs snapshot retention policy management.
- **`nsDockerRootless`**: System-level rootless Docker configuration.
- **`nsQuadletNix`**: System-level Quadlet package registration.
- **`nsRestic`**: Declarative encrypted host-level backup runner.
- **`nsWireguardHost`**: Native WireGuard network interface configuration.
- **`nsTemplate`**: Canonical starter template for authoring new system modules.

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

Individual module `README.md` files are generated automatically. **Never manually edit module READMEs**. Run the documenter tool when adding or modifying options:
```fish
python3 /persist/storage/nix-platform/.agents/skills/nix-platform-documenter/scripts/generate_readmes.py nix-system-modules [module_name ...]
```
For complete documentation rules, see [.agents/rules/documentation.md](../.agents/rules/documentation.md).
