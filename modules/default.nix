{
  config,
  lib,
  ...
}:
with lib; {
  imports = [
    ./nsBtrbkSnapshots # NOTE: Unused module
    ./nsCrowdsecFirewallBouncer
    ./nsDockerRootless # NOTE: Unused module
    ./nsNodeExporter
    ./nsPersistence
    ./nsPodman
    ./nsQuadletNix # NOTE: Unused module
    ./nsRestic # NOTE: Unused module
    ./nsTailscale
    ./nsTemplate # NOTE: Unused module
    ./nsTestQuadlet # NOTE: Unused module
    ./nsVscodeServer
    ./nsWireguardHost # NOTE: Unused module
  ];

  # Unified IPv4 forwarding rule: automatically enabled if any container or VPN networking module is active
  config = mkIf (
    (config.nsModules.nsPodman.enable or false)
    || (config.nsModules.nsTailscale.enable or false)
    || (config.nsModules.nsWireguardHost.enable or false)
    || (config.nsModules.nsDockerRootless.enable or false)
  ) {
    boot.kernel.sysctl."net.ipv4.ip_forward" = mkDefault 1;
  };
}
