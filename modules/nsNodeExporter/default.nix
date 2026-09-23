{
  lib,
  config,
  ...
}:
with lib; let
  cfg = config.nsModules.nsNodeExporter;
in {
  options.nsModules.nsNodeExporter = {
    enable = options.mkEnableOption "Node Exporter";
  };

  config = mkIf cfg.enable {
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
