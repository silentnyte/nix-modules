{
  lib,
  config,
  systemInfo,
  ...
}:
with lib; let
  cfg = config.nsModules.nsNodeExporter;
in {
  options.nsModules.nsNodeExporter = {
    enable = mkEnableOption "Prometheus Node Exporter host metrics collection service";
    openFirewall = mkOption {
      type = types.bool;
      # Rootless Podman (Alloy) scrapes host.containers.internal:9100 via lo, which is already trusted
      default = false;
      description = "Whether to open the Node Exporter port in the firewall for internalAllowedRanges. Disabled by default since rootless Podman containers (e.g. Alloy) scrape over host loopback (lo).";
    };
    internalAllowedRanges = mkOption {
      type = types.listOf types.str;
      default =
        [
          "127.0.0.0/8"
          "::1/128"
          "172.16.0.0/12" # Local container bridge fallback
          # "${systemInfo.ipv4Prefix}.10.0/24" # Internal LAN
          # "${systemInfo.ulaPrefix}:10::/64" # Internal LAN ULA IPv6
          # "${systemInfo.wgSubnet}.0/24" # Wireguard
          # "${systemInfo.ulaPrefix}:100::/64" # Wireguard ULA IPv6
          # "100.64.0.0/10" # Tailscale
          # "fd7a:115c:a1e0::/48" # Tailscale
        ]
        ++ lib.optional (systemInfo ? containerSubnet && systemInfo.containerSubnet != null)
        "${systemInfo.containerSubnet}.0/24"; # Local container subnet
      description = "Internal CIDR ranges permitted to access the Node Exporter port.";
    };
  };

  config = mkIf cfg.enable {
    networking.firewall = mkIf (cfg.openFirewall && cfg.internalAllowedRanges != []) (
      let
        port = toString config.services.prometheus.exporters.node.port;
        isV6 = s: hasInfix ":" s;
        v4Ranges = filter (s: !isV6 s) cfg.internalAllowedRanges;
        v6Ranges = filter isV6 cfg.internalAllowedRanges;
      in {
        extraCommands = mkIf (config.networking.firewall.backend == "iptables") (
          let
            v4Rules = map (range: "iptables -A nixos-fw -p tcp --dport ${port} -s ${range} -m comment --comment \"node-exporter-internal\" -j nixos-fw-accept") v4Ranges;
            v6Rules = map (range: "ip6tables -A nixos-fw -p tcp --dport ${port} -s ${range} -m comment --comment \"node-exporter-internal\" -j nixos-fw-accept") v6Ranges;
          in
            concatStringsSep "\n" (v4Rules ++ v6Rules) + "\n"
        );

        extraInputRules = mkIf (config.networking.firewall.backend == "nftables") (
          let
            v4Rules = map (range: ''ip saddr ${range} tcp dport ${port} accept comment "node-exporter-internal"'') v4Ranges;
            v6Rules = map (range: ''ip6 saddr ${range} tcp dport ${port} accept comment "node-exporter-internal"'') v6Ranges;
          in
            concatStringsSep "\n" (v4Rules ++ v6Rules)
        );
      }
    );
    services.prometheus.exporters.node = {
      enable = true;
      port = 9100;
      enabledCollectors = [
        "processes"
        "systemd"
      ];
      disabledCollectors = [
        # "arp"
        "bcache"
        "bonding"
        # "btrfs"
        # "boottime"
        # "conntrack"
        # "cpu"
        # "cpufreq"
        # "diskstats"
        # "dmi"
        # "edac"
        # "entropy"
        # "exec"
        # "fibrechannel"
        # "filefd"
        # "filesystem"
        # "hwmon"
        "infiniband"
        # "ipvs"
        # "loadavg"
        # "mdadm"
        # "meminfo"
        # "netclass"
        # "netdev"
        # "netisr"
        # "netstat"
        "nfs"
        "nfsd"
        # "nvme"
        # "os"
        # "powersupplyclass"
        # "pressure"
        # "rapl"
        # "schedstat"
        # "selinux"
        "sockstat"
        # "softnet"
        # "stat"
        # "tapestats"
        "textfile"
        # "thermal"
        # "thermal_zone"
        "time"
        "timex"
        # "udp_queues"
        # "uname"
        # "vmstat"
        # "watchdog"
        "xfs"
        # "zfs"
      ];
    };
  };
}
