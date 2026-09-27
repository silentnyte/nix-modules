# nsRestic Module

Deploys and configures the nsRestic module.

## Overview

This module is configured using `nsModules.nsRestic` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/configuration.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

```nix
nsModules.nsRestic = {
  enable = true;
  repositories = {
    "entry-name" = {
      credentialsFile = config.sops.secrets."nsRestic/credentials_file".path;
      passwordFile = config.sops.secrets."nsRestic/password_file".path;
      repository = "value";
      tags = [ ];
      timerConfig = {
          # settings
        };
    };
  };
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `repositories` | `attrsOf submodule` | `{ }` | Attribute set of Restic backup target locations and credentials. |
| `repositories.<name>.credentialsFile` | `null or path` | `null` | Path to sops secret file containing cloud storage credentials (S3/B2). |
| `repositories.<name>.passwordFile` | `path` | `None` | Path to sops secret file containing Restic repository password. |
| `repositories.<name>.repository` | `str` | `None` | Target repository path or URL (e.g. /mnt/backup/restic or s3:https://...). |
| `repositories.<name>.tags` | `listOf str` | `[ ]` | Additional Restic tags for snapshots. |
| `repositories.<name>.timerConfig` | `attribute set` | `{ OnCalendar = "03:30:00"; Persistent = true; }` | Systemd timer schedule for this backup job. |

