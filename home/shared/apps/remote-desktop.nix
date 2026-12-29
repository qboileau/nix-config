{pkgs, config, lib, ...} :
let
  cfg = config.apps.remoteDesktop;
in {
  options = {
    apps.remoteDesktop = {
      rustdesk = {
        # Being controlled under Hyprland also needs a root `rustdesk --service` (NixOS side):
        # RustDesk injects input through uinput there, as xdph has no RemoteDesktop portal.
        enable = lib.mkEnableOption "RustDesk client, to control other machines";
      };
    };
  };

  config = lib.mkIf cfg.rustdesk.enable {
    home.packages = with pkgs; [
      rustdesk-flutter
    ];
  };
}
