# nsNodeExporter Module

Deploys and configures the nsNodeExporter module.

## Overview

This module is configured using `nsModules.nsNodeExporter` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/configuration.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

```nix
nsModules.nsNodeExporter = {
  enable = true;
  allowedRanges = [ ];
  openFirewall = true;
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `allowedRanges` | `listOf str` | `[ "127.0.0.0/8" "10.0.0.0/8" "172.16.0.0/12" "192.168.0.0/16" "100.64.0.0/10" "::1/128" "fd00::/8" "fe80::/10" ]` | Internal CIDR ranges permitted to access the Node Exporter port. |
| `openFirewall` | `bool` | `true` | Whether to allow internal access to Node Exporter in the firewall. |

