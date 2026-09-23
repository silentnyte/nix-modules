{
  lib,
  config,
  ...
}:
with lib; let
  cfg = config.nsModules.nsVscodeServer;
in {
  options.nsModules.nsVscodeServer = {
    enable = options.mkEnableOption "VS Code Server and nix-ld support";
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
  };
}
