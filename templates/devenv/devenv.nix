# Per-project toolchain. Copy into a repo (with .envrc + devenv.yaml),
# then `direnv allow`. Delete what you don't need.
{ pkgs, ... }:

{
  languages.javascript = {
    enable = true;
    package = pkgs.nodejs_24;
    pnpm = {
      enable = true;
      install.enable = true; # runs `pnpm install` on shell entry
    };
    # npm.enable = true;
    # yarn.enable = true;
  };

  languages.typescript.enable = true;

  languages.go = {
    enable = true;
    # package = pkgs.go_1_25;
  };

  # services.postgres.enable = true;
  # services.redis.enable = true;

  # git-hooks.hooks.golangci-lint.enable = true;
}
