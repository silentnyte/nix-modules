{
  config,
  lib,
  pkgs,
  ...
}: let
  dummySecretFile = "${pkgs.writeText "dummy-secret" "dummy_secret_value"}";

  # Automatically discover all system modules under modules/ (ignoring nsTemplate)
  allDiscoveredModules =
    lib.filter (name: name != "nsTemplate" && builtins.pathExists (../modules + "/${name}/default.nix"))
    (builtins.attrNames (builtins.readDir ../modules));

  # Auto-enable all discovered system modules (overrideable with mkDefault)
  autoEnabledModules = lib.genAttrs allDiscoveredModules (_: {enable = lib.mkDefault true;});

  # Optional list of system modules to exclude from test assertion during debugging
  excludedModules = [];
  untestedModules = lib.filter (name: !(lib.elem name excludedModules || (config.nsModules ? ${name} && config.nsModules.${name}.enable))) allDiscoveredModules;
in {
  # Guard: fail CI if any system module in modules/ is not evaluated
  assertions = [
    {
      assertion = untestedModules == [];
      message = "CI coverage failure: The following modules in modules/ are not enabled in tests/ci.nix: ${lib.concatStringsSep ", " untestedModules}";
    }
  ];

  # Base system requirements for minimal NixOS evaluation
  boot.loader.grub.enable = false;
  boot.loader.systemd-boot.enable = true;
  boot.kernel.sysctl."net.ipv4.ip_forward" = 1;
  fileSystems."/" = {
    device = "/dev/dummy";
    fsType = "ext4";
  };
  system.stateVersion = "25.11";

  # Mock dummy mounts for impermanence persistence directories
  fileSystems."/tmp/persist/state" = {
    device = "/dev/dummy1";
    fsType = "ext4";
  };
  fileSystems."/tmp/persist/storage" = {
    device = "/dev/dummy2";
    fsType = "ext4";
  };

  # Mock user for impermanence user mapping
  users.users.ci = {
    isNormalUser = true;
    home = "/home/ci";
    group = "users";
  };

  # Mock systemInfo required by nsRestic and nsPersistence
  _module.args.systemInfo = {
    persistStateDir = "/tmp/persist/state";
    persistStorageDir = "/tmp/persist/storage";
    persistMediaDir = "/tmp/persist/media";
    persistBackupDir = "/tmp/persist/backup";
    homeRootDir = "/home";
    users = ["ci"];
  };

  # All modules are auto-enabled via autoEnabledModules; only modules requiring secrets/options appear below
  nsModules = lib.recursiveUpdate autoEnabledModules {
    nsRestic = {
      repositories.ci-backup = {
        repository = "/tmp/backup";
        passwordFile = dummySecretFile;
        credentialsFile = dummySecretFile;
      };
    };

    nsTailscale = {
      authKeyFile = dummySecretFile;
    };

    nsCrowdsecFirewallBouncer = {
      apiKey = dummySecretFile;
    };

    nsWireguardHost = {
      ips = ["10.0.0.1/24"];
      listenPort = 51820;
      privateKeyFile = dummySecretFile;
    };
  };

  # Avoid collision between podman dockerCompat wrapper and docker daemon
  virtualisation.podman.dockerCompat = false;
}
