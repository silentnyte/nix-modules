{
  lib,
  config,
  pkgs,
  ...
}:
with lib; let
  cfg = config.nsModules.nsVscodeServer;
in {
  options.nsModules.nsVscodeServer = {
    enable = mkEnableOption "VS Code Server and nix-ld support";
  };

  config = mkIf cfg.enable {
    programs.nix-ld.enable = true;
    services.vscode-server = {
      enable = true;
      installPath = [
        "$HOME/.vscode-server"
        "$HOME/.vscode-server-insiders"
        "$HOME/.antigravity-ide-server"
      ];
    };

    systemd.user.services.auto-fix-vscode-server = {
      # Skip system accounts (e.g., borg) and high-UID service accounts with non-writable homes (/var/empty)
      unitConfig.ConditionUser = "!@system";
      serviceConfig.ExecCondition = "${lib.getExe' pkgs.coreutils "test"} -w %h";
    };
  };
}
