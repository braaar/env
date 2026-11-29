{
  description = "Brage's dev environment (Home Manager dotfiles + toolchain)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, ... }:
    let
      mkHome = { system, username, modules ? [ ] }:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfreePredicate = pkg:
              builtins.elem (nixpkgs.lib.getName pkg) [ "claude-code" ];
          };
          modules = [
            ./home/common.nix
            {
              home.username = username;
              home.homeDirectory =
                if nixpkgs.lib.hasSuffix "darwin" system
                then "/Users/${username}"
                else "/home/${username}";
            }
          ] ++ modules;
        };
    in
    {
      homeConfigurations = {
        # Ubuntu VPS: dev01.tail02daf1.ts.net
        "brage@dev01" = mkHome {
          system = "x86_64-linux";
          username = "brage";
          modules = [ ./home/linux.nix ];
        };
      };

      # `nix flake init -t ~/env#devenv` in a project to get a TS/Go devenv.
      templates.devenv = {
        path = ./templates/devenv;
        description = "devenv with Node/pnpm, TypeScript and Go";
      };
    };
}
