# nsPersistence Module

Two-tier system, user, and container stack persistence mapping.

## Example Configuration

*File: `systems/<host>/configuration.nix`*

```nix
nsModules.nsPersistence = {
  enable = true;
  bindMounts = {
    "entry-name" = {
      group = "users";
      mode = "0755";
      owner = "root";
      source = "value";
      tier = "storage";
    };
  };
  enableImpermanence = true;
  media = {
    dir = "${config.nsModules.nsPersistence.storage.dir}/media";
    enable = false;
    mountAtRoot = true;
    owner = "value";
  };
  stacks = {
    users = [ ];
  };
  state = {
    dir = "/persist/state";
    directories = [ ];
    files = [ ];
    users = {
      "entry-name" = {
        directories = [ ];
        files = [ ];
      };
    };
  };
  storage = {
    dir = "/persist/storage";
    directories = [ ];
    files = [ ];
    users = {
      "entry-name" = {
        directories = [ ];
        files = [ ];
      };
    };
  };
  users = [ ];
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `bindMounts` | `attrsOf submodule` | `{ }` | Generic bind mounts from persistence tiers into host paths (works even when enableImpermanence is false). |
| `bindMounts.<name>.group` | `str` | `"users"` | Owner group for the backing directory tmpfiles rule. |
| `bindMounts.<name>.mode` | `str` | `"0755"` | Permission mode for the backing directory tmpfiles rule. |
| `bindMounts.<name>.owner` | `str` | `"root"` | Owner user for the backing directory tmpfiles rule. |
| `bindMounts.<name>.source` | `str` | `None` | Backing directory path (relative to the tier root, or absolute). |
| `bindMounts.<name>.tier` | `one of "state", "storage"` | `"storage"` | Persistence tier backing this bind mount. |
| `enableImpermanence` | `bool` | `true` | Enable NixOS impermanence for system files and user home directories. |
| `media.dir` | `str` | `"${config.nsModules.nsPersistence.storage.dir}/media"` | Backing directory for persistent media libraries. |
| `media.enable` | `bool` | `false` | Whether to enable Persistent media directory and bind mounts. |
| `media.mountAtRoot` | `bool` | `true` | Also bind-mount media.dir at /media for convenience. |
| `media.owner` | `str` | `if config.nsModules.nsPersistence.stacks.users != [] then head config.nsModules.nsPersistence.stacks.users else "root"` | Owner user for the persistent media directory. |
| `stacks.users` | `listOf str` | `[ ]` | Users with rootless container stacks requiring ~/stacks/{data,config} (and ~/stacks/media when media.enable is true) bind mounts and container state persistence. |
| `state.dir` | `str` | `"/persist/state"` | Root directory for the persistent state tier. |
| `state.directories` | `listOf (str or (attribute set))` | `[ ]` | System directories (strings or impermanence attrsets with user/group/mode) persisted under the state tier. |
| `state.files` | `listOf (str or (attribute set))` | `[ ]` | System files (strings or impermanence attrsets) persisted under the state tier. |
| `state.users` | `attrsOf submodule` | `{ }` | Per-user directories and files persisted under the state tier. |
| `state.users.<name>.directories` | `listOf (str or (attribute set))` | `[ ]` | User directories relative to home to persist. |
| `state.users.<name>.files` | `listOf (str or (attribute set))` | `[ ]` | User files relative to home to persist. |
| `storage.dir` | `str` | `"/persist/storage"` | Root directory for the persistent storage tier. |
| `storage.directories` | `listOf (str or (attribute set))` | `[ ]` | System directories (strings or impermanence attrsets with user/group/mode) persisted under the storage tier. |
| `storage.files` | `listOf (str or (attribute set))` | `[ ]` | System files (strings or impermanence attrsets) persisted under the storage tier. |
| `storage.users` | `attrsOf submodule` | `{ }` | Per-user directories and files persisted under the storage tier. |
| `storage.users.<name>.directories` | `listOf (str or (attribute set))` | `[ ]` | User directories relative to home to persist. |
| `storage.users.<name>.files` | `listOf (str or (attribute set))` | `[ ]` | User files relative to home to persist. |
| `users` | `listOf str` | `[ ]` | Users whose home directories and .ssh folders are managed by persistence rules. |

