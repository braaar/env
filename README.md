# env

My dev environment as code: Nix + [Home Manager](https://github.com/nix-community/home-manager)
for dotfiles and global tools, [devenv](https://devenv.sh) for per-project toolchains.

```
flake.nix              # homeConfigurations + devenv template
home/common.nix        # shell, git, global packages (OS-agnostic)
home/linux.nix         # non-NixOS Linux bits
bootstrap/ubuntu.sh    # one-time root setup for an Ubuntu VPS
templates/devenv/      # starter devenv for TS/Go projects
```

## Layers

| Layer | Where | What |
|---|---|---|
| System | `bootstrap/ubuntu.sh` (Ubuntu + apt) | user, Docker, Nix daemon, GC timer |
| User | Home Manager (`home/`) | zsh/oh-my-zsh, git, gh, editors, default Node/Go/pnpm/yarn |
| Project | `devenv.nix` in each repo | exact Node/Go versions, Postgres/Redis, git hooks |

## New machine (Ubuntu)

```bash
# as root
DEV_USER=brage bash bootstrap/ubuntu.sh

# as brage
git clone git@github.com:braaar/env.git ~/env
nix run home-manager/master -- switch --flake ~/env#brage@dev01
```

After that, `hms` (alias) re-applies changes from `~/env`.

## Day to day

- Add a global tool: edit `home/common.nix`, run `hms`.
- Update everything: `nix flake update --flake ~/env && hms`.
- Start a project env: `cd repo && nix flake init -t ~/env#devenv && direnv allow`.
- Global npm/pnpm installs go to `~/.npm-global` / `~/.local/share/pnpm`.
- Clone with `ghq get <repo>` → `~/ghq/github.com/...`; `r` jumps there.
