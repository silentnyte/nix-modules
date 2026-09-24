{pkgs, ...}: let
  dummySecretFile = pkgs.writeText "dummy-secret" "dummy_secret_value";
in {
  # Base system requirements for minimal NixOS evaluation
  boot.loader.grub.enable = false;
  boot.loader.systemd-boot.enable = true;
  fileSystems."/" = {
    device = "/dev/dummy";
    fsType = "ext4";
  };
  system.stateVersion = "25.11";

  # Enable modules requiring dummy secrets
  nsWireguardHost = {
    enable = true;
    ips = ["10.0.0.1/24"];
    listenPort = 51820;
    privateKeyFile = dummySecretFile;
  };

  nsTailscale = {
    enable = true;
    authKey = dummySecretFile;
  };

  nsRestic = {
    enable = true;
    repository = "s3:https://s3.example.com/repo";
    passwordFile = dummySecretFile;
    credentialsFile = dummySecretFile;
    paths = ["/persist"];
  };

  # Modules without secret requirements
  nsNodeExporter.enable = true;
  nsPodman.enable = true;
  nsQuadletNix.enable = true;
  nsTestQuadlet.enable = true;
}
