# Shared, OS-agnostic config. Global tools live here; project-specific
# toolchains (exact Node/Go versions, databases, ...) belong in each
# project's devenv.nix, which direnv loads automatically on `cd`.
{ config, pkgs, ... }:

{
  home.stateVersion = "25.11";
  programs.home-manager.enable = true;
  # nixpkgs-unstable + HM master are routinely a release apart; that's fine.
  home.enableNixpkgsReleaseCheck = false;
  news.display = "silent";

  home.packages = with pkgs; [
    # --- core CLI
    coreutils
    curl
    wget
    tree
    ripgrep
    fd
    jq
    yq-go
    moreutils
    pv
    htop
    unzip
    gnumake
    go-task

    # --- git
    git-lfs
    ghq
    git-spice

    # --- editors
    helix
    neovim

    # --- Go
    go
    gopls
    gotools # goimports, etc.
    golangci-lint
    delve
    air
    templ
    sqlc
    goose

    # --- TypeScript / Node
    nodejs_24 # active LTS; projects pin their own via devenv
    pnpm # honours "packageManager" and fetches the pinned version
    yarn-berry
    bun
    typescript
    typescript-language-server
    vscode-langservers-extracted

    # --- infra
    devenv
    kubectl
    kubernetes-helm
    opentofu
    flyctl

    # --- AI
    claude-code
  ];

  home.sessionVariables = {
    EDITOR = "hx";
    VISUAL = "hx";
    GOPATH = "${config.home.homeDirectory}/go";
    GOPRIVATE = "github.com/flexisoftorg/*";
    # Nix store is read-only, so global installs go to the home dir.
    NPM_CONFIG_PREFIX = "${config.home.homeDirectory}/.npm-global";
    PNPM_HOME = "${config.home.homeDirectory}/.local/share/pnpm";
  };

  home.sessionPath = [
    "${config.home.homeDirectory}/go/bin"
    "${config.home.homeDirectory}/.npm-global/bin"
    "${config.home.homeDirectory}/.local/share/pnpm"
    "${config.home.homeDirectory}/.local/bin"
  ];

  # --- shell: same feel as the Mac (oh-my-zsh, robbyrussell, git plugin)
  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    history = {
      size = 100000;
      save = 100000;
      share = true;
      ignoreDups = true;
    };
    oh-my-zsh = {
      enable = true;
      theme = "robbyrussell";
      plugins = [ "git" ];
    };
    shellAliases = {
      l = "ls -l";
      c = "clear";
      r = "cd $(ghq root)/github.com";
      gb = "git checkout -b";
      git-unpushed = "git log --branches --not --remotes --no-walk --decorate --oneline";
      git-undo = "git reset --soft HEAD~1";
      git-clean-branches = "git for-each-ref --format '%(refname:short)' refs/heads | grep -v 'master\\|main' | xargs git branch -D";
      hms = "home-manager switch --flake ~/env#$USER@$(hostname -s)";
    };
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    config.global.hide_env_diff = true;
  };

  programs.fzf.enable = true;
  programs.zoxide.enable = true;
  programs.bat.enable = true;

  programs.tmux = {
    enable = true;
    mouse = true;
    historyLimit = 50000;
    terminal = "tmux-256color";
    escapeTime = 10;
  };

  # --- git: ported from ~/.gitconfig on the Mac
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Brage Sekse Aarset";
        email = "brage@bjerk.io";
      };
      github.user = "braaar";
      init.defaultBranch = "main";
      apply.whitespace = "fix";
      color = {
        ui = "auto";
        branch = { current = "yellow reverse"; local = "yellow"; remote = "green"; };
        diff = { meta = "yellow bold"; frag = "magenta bold"; old = "red"; new = "green"; };
        status = { added = "yellow"; changed = "green"; untracked = "cyan"; };
      };
      diff.renames = "copies";
      help.autocorrect = 1;
      merge.log = true;
      pull.rebase = true;
      push.autoSetupRemote = true;
      ghq.root = "~/ghq";
      url."ssh://git@sokkel.dev/".insteadOf = "https://sokkel.dev/";
    };
  };

  programs.gh = {
    enable = true;
    settings.git_protocol = "ssh";
  };
}
