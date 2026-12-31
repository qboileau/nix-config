{pkgs, config, lib, ...} :
let
  cfg = config.services.cloudSync;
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
      services.dropbox.enable = true;
    })
    
    (lib.mkIf cfg.synology.enable {
      home.packages = with pkgs; [ 
        synology-drive-client
      ];

      systemd.user.services.synology-drive = {
        Unit = {
          Description = "Synology Drive client";
          PartOf = [ "graphical-session.target" ];
          After = [ "graphical-session.target" "tray.target" ];
        };
        Service = {
          # The launcher script backgrounds the app and exits: track the whole cgroup, not a guessed PID.
          Type = "forking";
          GuessMainPID = false;
          ExecStart = "${lib.getExe' pkgs.synology-drive-client "synology-drive"} start";
        };
        Install.WantedBy = [ "graphical-session.target" ];
      };
    })
    
    (lib.mkIf cfg.tailscale.enable {
      home.packages = with pkgs; [ 
        unstable.tail-tray
      ];
    })
  ];
}
