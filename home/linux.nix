# Non-NixOS Linux (Ubuntu) specifics.
{ ... }:

{
  targets.genericLinux.enable = true;
  targets.genericLinux.gpu.enable = false; # headless VPS

  # Ubuntu's zsh doesn't read the /etc/zshrc the Nix installer patches, so
  # make sure the daemon profile (and thus `nix`) is on PATH in every shell.
  programs.zsh.envExtra = ''
    if [ -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]; then
      . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
    fi
  '';
}
