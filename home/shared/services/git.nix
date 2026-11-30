{ config, pkgs, ... }:
{
  # Git configuration and related tools
  home.packages = with pkgs; [
    meld
    git-interactive-rebase-tool
    gnupg
  ];

  home.shellAliases = {
    g = "git";
    gs = "git status";
    ga = "git add";
    gc = "git commit";
    gp = "git push";
    gl = "git log --oneline --graph --decorate --all";
  };

  programs.git = {
    enable = true;
    lfs.enable = true;
    settings = {
      user.name = "Quentin Boileau";
      alias = {
        fall = "fetch -a";
        pr = "pull --rebase";
        co = "checkout";
        cotrack = "checkout --track";
        ci = "commit";
        st = "status";
        br = "branch";
        save = "stash";
        load = "stash pop";
        hist = "log --pretty=format:\"%h %ad | %s%d [%an]\" --graph --date=short";
        ll = "log --pretty=format:\"%h %ad | %s%d [%an]\" --graph --date=short";
      };
      core = {
        autocrlf = "input";
      };
      init = {
        defaultBranch = "main";
      };
      push = {
        default = "simple";
      };
      merge = {
        tool = "meld";
      };
      sequence = {
        editor = "interactive-rebase-tool";
      };
      credential = {
        helper = "libsecret";
      };
      program = {
        pgp = "gpg";
      };
    };

    includes = [
      {
        path = "${config.home.homeDirectory}/.config/git/personal";
        condition = "gitdir:${config.home.homeDirectory}/.setup/";
      }
      {
        path = "${config.home.homeDirectory}/.config/git/personal";
        condition = "gitdir:${config.home.homeDirectory}/projects/perso/";
      }
      {
        path = "${config.home.homeDirectory}/.config/git/personal";
        condition = "hasconfig:remote.*.url:git@github.com:qboileau/**";
      }
      {
        path = "${config.home.homeDirectory}/.config/git/work";
        condition = "gitdir:${config.home.homeDirectory}/projects/work/";
      }
      {
        path = "${config.home.homeDirectory}/.config/git/conduktor";
        condition = "gitdir:${config.home.homeDirectory}/projects/conduktor/";
      }
      {
        path = "${config.home.homeDirectory}/.config/git/conduktor";
        condition = "hasconfig:remote.*.url:git@github.com:conduktor/**";
      }
      {
        path = "${config.home.homeDirectory}/.config/git/conduktor";
        condition = "hasconfig:remote.*.url:https://github.com/conduktor/**";
      }
    ];
  };

  programs.diff-so-fancy.enable = true;
  programs.diff-so-fancy.enableGitIntegration = true;
  programs.diff-so-fancy.pagerOpts = [
    "--tabs=4"
    "-RFX"
  ];

  # Git identity configs are managed by agenix (encrypted secrets)
  # They are decrypted at activation to ~/.config/git/personal, work, conduktor

  home.file."projects/perso/.placeholder".text = "#placeholder";
  home.file."projects/work/.placeholder".text = "#placeholder";
  home.file."projects/conduktor/.placeholder".text = "#placeholder";
}
