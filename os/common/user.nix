user:
# see -> https://nix-community.github.io/home-manager/
{ config, pkgs, nixvim, enablePkgs, ... }:
with builtins;

let
  # nixvimPkg = (nixvim.legacyPackages.${pkgs.system}.makeNixvimWithModule {
  #   inherit pkgs;
  #   module = {
  #     config = (import ../common/files/.config/nvim/nixvim.nix) enablePkgs pkgs;
  #   };
  # });
in
rec {
  programs = enablePkgs {
    direnv = {};
    git = {
      settings = {
        user = {
          name = user.gitUsername or user.name;
          email = user.email;
        };
        init = {
          defaultBranch = "main";
        };
        safe = {
          directory = user.flakeRepo;
        };
        pull.ff = "only";
      };
    };
    bat = {
      config = {
        style = "plain";
      };
    };
    eza = { 
    };
    fzf = {
      enableFishIntegration = true;
      enableBashIntegration = true;
    };
    zoxide = { };
    go = {
      env = {
        GOPATH = "go";
      };
    };
    fish = {
      interactiveShellInit = ''
        set fish_greeting
        eval "$(/opt/homebrew/bin/brew shellenv)"
        fish_add_path --prepend $VOLTA_HOME/bin
      '';


      functions = {
        os-rebuild = pkgs.lib.optionalString pkgs.stdenv.isDarwin "sudo "
          +
          "${user.rebuildSysName}-rebuild switch --flake ${user.flakeRepo}#${user.rebuildDeviceName}";

        os-update = ''
          cd ${user.flakeRepo} &&
          nix flake update &&
          os-rebuild
        '';

        os-cleanup = ''
          sudo rm -f "/nix/var/nix/gcroots/auto/*" &&
          sudo nix-collect-garbage -d && 
          os-rebuild
        '';

        set-pac-proxy = ''
          networksetup -setautoproxyurl "Wi-Fi" "http://127.0.0.1:7899/proxy.pac.js"
        '';

        clear-pac-proxy = ''
          networksetup -setautoproxystate "Wi-Fi" off
        '';
      };
    };
    tmux = {
      mouse = true;
      keyMode = "vi";
      plugins = with pkgs; [
        {
          plugin = tmuxPlugins.nord;
          extraConfig = "set -g @plugin 'arcticicestudio/nord-tmux'";
        }
      ];
      extraConfig = ''
        bind-key c command-prompt -p "window name:" "new-window; rename-window '%%'"
      '';
    };
    starship = {
      enableFishIntegration = true;
      enableBashIntegration = true;
    };
    bash = {
      enable = true;
      shellAliases = {
        # keep fish available for interactive use
        fish = "${pkgs.fish}/bin/fish";
      };
      initExtra = ''
        # migrated from fish functions
        os-rebuild() {
          ${pkgs.lib.optionalString pkgs.stdenv.isDarwin "sudo "}${user.rebuildSysName}-rebuild switch --flake ${user.flakeRepo}#${user.rebuildDeviceName}
        }
        os-update() {
          cd ${user.flakeRepo} && nix flake update && os-rebuild
        }
        os-cleanup() {
          sudo rm -f /nix/var/nix/gcroots/auto/* &&
            sudo nix-collect-garbage -d &&
            os-rebuild
        }
        set-pac-proxy() {
          networksetup -setautoproxyurl "Wi-Fi" "http://127.0.0.1:7899/proxy.pac.js"
        }
        clear-pac-proxy() {
          networksetup -setautoproxystate "Wi-Fi" off
        }
      '';
    };
  };

  home.username = user.name;
  home.homeDirectory = user.home;
  home.packages = with pkgs; [
    neovim
    nixpkgs-fmt
    # nixvimPkg

    fd
    gh
    ripgrep
    jless
    as-tree
    yarn
    imagemagick

    # pkgs need manually setup, and not configurable by using home-manager
    ## see -> https://github.com/NixOS/nixpkgs/pull/217233#issuecomment-1487646724
    bun
    volta
    deno

    # overlays
    npm_whistle

    # Rust 开发环境
    rustup
  # rustc
  # cargo
  # rustfmt
  # rust-analyzer
  # pkg-config
  # openssl
  # libiconv

  # # WebAssembly 支持
  # wasm-pack
  # rustc-wasm32

  # # 编译工具
  # # gcc
  # llvmPackages.bintools
    scrcpy
  ];

  home.shellAliases = {
    g = "git";
    v = "nvim";
    # cd = "z";
    # cat = "bat";
    git = "${pkgs.git}/bin/git";
    # fixup 代理（15722，修 finish_reason:""）由 LaunchAgent 常驻
    # （~/Library/LaunchAgents/com.beet.grok-fixup-proxy.plist），开机自启、崩溃自动拉起；
    # poweron 只负责 tt-switch 与 miniserve
    poweron = "tt-switch start && w2 start && miniserve ~/.config/miniserve/hostdir --port 7899";
  };

  home.sessionPath = [
    "$VOLTA_HOME/bin"
    "$HOME/.cargo/bin"
    "$HOME/go/bin"
    "$HOME/.local/bin"
  ];

  home.sessionVariables = {
    # Set XDG Base Directory
    XDG_DATA_HOME = "$HOME/.local/share";
    XDG_CONFIG_HOME = "$HOME/.config";
    XDG_STATE_HOME = "$HOME/.local/state";

    # NPM
    NPM_TOKEN = "";

    EDITOR = "nvim";
    VISUAL = "nvim";

    # VOLTA JS Launcher
    VOLTA_HOME = "$HOME/.volta";
    # NPM_CONFIG_REGISTRY = "https://mirrors.tencent.com/npm/";

    PKG_CONFIG_PATH = "${pkgs.openssl.dev}/lib/pkgconfig:$PKG_CONFIG_PATH";
  };

  home.stateVersion = "23.05";
}

