{pkgs, config, lib, ...} :
let
  cfg = config.services.cloudSync;

  # Both launchers background the app and exit: track the whole cgroup, not a guessed PID.
  trayApp = description: service: {
    Unit = {
      Description = description;
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" "tray.target" ];
    };
    Service = {
      Type = "forking";
      GuessMainPID = false;
    } // service;
    Install.WantedBy = [ "graphical-session.target" ];
  };
in {
  options = {
    services.cloudSync = {
      dropbox = {
        enable = lib.mkEnableOption "Dropbox cloud storage service";
      };
      synology = {
        enable = lib.mkEnableOption "Synology Drive client";
      };
      tailscale = {
        enable = lib.mkEnableOption "Tailscale VPN tray";
      };
    };
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.dropbox.enable {
      home.packages = [ pkgs.dropbox-cli ];

      # Not home-manager's services.dropbox: it hard-codes HOME=~/.dropbox-hm and hides the tray icon.
      systemd.user.services.dropbox = trayApp "Dropbox" {
        ExecStart = "${lib.getExe pkgs.dropbox-cli} start -i";
        ExecStop = "${lib.getExe pkgs.dropbox-cli} stop";
      };
    })
    
    (lib.mkIf cfg.synology.enable {
      home.packages = with pkgs; [ 
        synology-drive-client
      ];

      systemd.user.services.synology-drive = trayApp "Synology Drive client" {
        ExecStart = "${lib.getExe' pkgs.synology-drive-client "synology-drive"} start";
      };
    })
    
    (lib.mkIf cfg.tailscale.enable {
      home.packages = with pkgs; [ 
        unstable.tail-tray
      ];
    })
  ];
}
