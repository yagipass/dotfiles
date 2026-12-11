{
  description = "MacOS and NixOS-WSL dotfiles";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    llm-agents.url = "github:numtide/llm-agents.nix";
    agent-skills = {
      url = "github:Kyure-A/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mattpocock-skills = {
      url = "github:mattpocock/skills";
      flake = false;
    };
    chrome-devtools-mcp-skills = {
      url = "github:ChromeDevTools/chrome-devtools-mcp";
      flake = false;
    };
    verbatime.url = "github:yagipass/verbatime";
    ajmx.url = "github:yagipass/ajmx";
    nestodo.url = "github:yagipass/nestodo";
    omniwm = {
      url = "github:mst-mkt/omniwm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    git-hooks-nix = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } (
      { withSystem, ... }:
      let
        darwin = rec {
          system = "aarch64-darwin";
          username = "miyagi";
          homeDirectory = "/Users/${username}";
          dotfilesPath = "${homeDirectory}/ghq/github.com/yagipass/dotfiles";
          isDarwin = true;
        };
        wsl = rec {
          system = "x86_64-linux";
          username = "nixos";
          homeDirectory = "/home/${username}";
          dotfilesPath = "${homeDirectory}/ghq/github.com/yagipass/dotfiles";
          isDarwin = false;
        };
        mkHomeSpecialArgs = host: inputs': {
          inherit (host)
            username
            homeDirectory
            dotfilesPath
            isDarwin
            ;
          # The agent-skills module resolves sources.<name>.input from args.inputs.
          inherit inputs;
          agentSkillsModule = inputs.agent-skills.homeManagerModules.default;
          omniwmModule = inputs.omniwm.homeManagerModules.default;
          omniwmLib = inputs.omniwm.lib;
          llmAgents = inputs'.llm-agents.packages;
          inherit (inputs'.verbatime.packages) vbtm;
          inherit (inputs'.ajmx.packages) ajmx;
          inherit (inputs'.nestodo.packages) nestodo nestodo-desktop;
        };
        homeConfiguration = withSystem darwin.system (
          { pkgs, inputs', ... }:
          inputs.home-manager.lib.homeManagerConfiguration {
            inherit pkgs;
            extraSpecialArgs = mkHomeSpecialArgs darwin inputs';
            modules = [ ./modules/home ];
          }
        );
        darwinConfiguration = inputs.nix-darwin.lib.darwinSystem {
          inherit (darwin) system;
          specialArgs = {
            inherit (darwin) username homeDirectory;
          };
          modules = [ ./modules/darwin ];
        };
        wslConfiguration = withSystem wsl.system (
          { inputs', ... }:
          inputs.nixpkgs.lib.nixosSystem {
            inherit (wsl) system;
            specialArgs = {
              inherit (wsl) username dotfilesPath;
              homeSpecialArgs = mkHomeSpecialArgs wsl inputs';
            };
            modules = [
              inputs.nixos-wsl.nixosModules.default
              inputs.home-manager.nixosModules.home-manager
              ./modules/nixos/wsl.nix
            ];
          }
        );
      in
      {
        imports = [
          inputs.treefmt-nix.flakeModule
          inputs.git-hooks-nix.flakeModule
          inputs.home-manager.flakeModules.home-manager
          inputs.nix-darwin.flakeModules.default
        ];

        systems = [
          darwin.system
          wsl.system
        ];

        perSystem =
          {
            self',
            config,
            pkgs,
            system,
            lib,
            ...
          }:
          {
            treefmt.imports = [ ./treefmt.nix ];

            pre-commit.settings.package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (
              pkgs.pre-commit.override {
                dotnetCorePackages.sdk_8_0-source.meta.platforms = [ ];
              }
            );

            pre-commit.settings.hooks = {
              treefmt = {
                enable = true;
                package = config.treefmt.build.wrapper;
              };
              statix.enable = true;
              jactionlint = {
                enable = true;
                files = "^\\.github/workflows/";
                types = [ "yaml" ];
                package = self'.packages.jactionlint;
                entry = lib.getExe self'.packages.jactionlint;
              };
              shellcheck = {
                enable = true;
                excludes = [ "^\\.envrc$" ];
              };
              typos.enable = true;
              gitleaks.enable = true;
            };

            packages = {
              zabrze = pkgs.callPackage ./packages/zabrze/package.nix { };
              gh-infra = pkgs.callPackage ./packages/gh-infra/package.nix { };
              jactionlint = pkgs.callPackage ./packages/jactionlint/package.nix { };
              redmine-cli = pkgs.callPackage ./packages/redmine-cli/package.nix { };
              cccc = pkgs.callPackage ./packages/cccc/package.nix { };
              caddy = pkgs.callPackage ./packages/caddy/package.nix { };
              pnpm = pkgs.callPackage ./packages/pnpm/package.nix { };
            }
            // lib.optionalAttrs (system == darwin.system) {
              inherit (import ./packages/node { inherit pkgs; }) chrome-devtools-mcp;
              launchd-socket-exec = pkgs.callPackage ./packages/launchd-socket-exec/package.nix { };
            };

            devShells.default = pkgs.mkShellNoCC {
              packages = [
                pkgs.just
                pkgs.bun
                pkgs.nodejs
                (pkgs.nix-update.override { nix = pkgs.nixVersions.nix_2_34; })
                pkgs.nix-init
              ]
              ++ config.pre-commit.settings.enabledPackages;
              shellHook = config.pre-commit.shellHook;
            };

            checks = {
              gitleaks =
                pkgs.runCommand "gitleaks"
                  {
                    nativeBuildInputs = [ pkgs.gitleaks ];
                  }
                  ''
                    gitleaks dir ${inputs.self} --no-banner --redact
                    touch $out
                  '';
              inherit (self'.packages)
                zabrze
                gh-infra
                jactionlint
                redmine-cli
                cccc
                pnpm
                ;
            }
            // lib.optionalAttrs (system == darwin.system) {
              inherit (self'.packages) chrome-devtools-mcp caddy launchd-socket-exec;
              home = homeConfiguration.activationPackage;
              darwin = darwinConfiguration.system;
            }
            // lib.optionalAttrs (system == wsl.system) {
              wsl = wslConfiguration.config.system.build.toplevel;
            };
          };

        flake = {
          homeConfigurations.default = homeConfiguration;
          darwinConfigurations.macos = darwinConfiguration;
          nixosConfigurations.wsl = wslConfiguration;
        };
      }
    );
}
