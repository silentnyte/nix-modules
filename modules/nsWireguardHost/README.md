# nsWireguardHost Module

Host-level WireGuard VPN Interface.

## Example Configuration

*File: `systems/<host>/configuration.nix`*

```nix
nsModules.nsWireguardHost = {
  enable = true;
  peers = {
    "entry-name" = {
      allowedIPs = [ ];
      endpoint = "value";
      persistentKeepalive = 25;
      publicKey = "value";
    };
  };
  privateKey = config.sops.secrets."nsWireguardHost/private_key".path;
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `peers` | `listOf submodule` | `[ ]` | List of WireGuard peers to connect to this host. |
| `peers.*.allowedIPs` | `listOf str` | `[ ]` | The list of IP addresses/subnets routed to this peer. |
| `peers.*.endpoint` | `null or str` | `null` | The peer's endpoint address (host:port). |
| `peers.*.persistentKeepalive` | `null or signed integer` | `null` | Interval in seconds between keepalive packets. |
| `peers.*.publicKey` | `str` | `None` | The base64 public key of the peer. |
| `privateKey` | `path` | `None` | Path to the sops-managed secret file containing the WireGuard private key. |

