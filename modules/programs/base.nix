{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.base = {pkgs, ...}: let
    unstable = import inputs.nixpkgs-unstable {
      system = pkgs.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    };
    unstablePkgs = with unstable; [
      bubblewrap
      devenv
      obsidian
      deepseek-harness
    ];
  in {
    imports = [
      self.nixosModules.shell
      self.nixosModules.kitty
      self.nixosModules.docker
      self.nixosModules.vpn
      self.nixosModules.zen-browser
      self.nixosModules.nvf
      self.nixosModules.audio_prod
      self.nixosModules.video_prod
      self.nixosModules.git
      self.nixosModules.syncthing
      self.nixosModules.tmux
      self.nixosModules.flatpak
    ];

    # List packages installed in system profile.
    environment.systemPackages =
      (with pkgs; [
        # GENERAL
        (python3.withPackages (python-pkgs:
          with python-pkgs; [
            requests
          ]))
        opencode
        playerctl
        vlc
        vesktop
        ffmpeg
        jq
        peazip
        unrar-free
        unzip
        duf # disk usage util
        gdu # Go disk usage analyzer with browsing
        dua # Rust disk usage analyzer with browsing
        yazi # files manager
        hledger
        nil
        alejandra
        btop
        htop
        nvitop
        amdgpu_top
        nix-init # make nixpkgs with ease
        qbittorrent
        anki
        yt-dlp
        gnome-clocks
        kdePackages.okular
        kdePackages.partitionmanager
        # NIXOS RELATED
        appimage-run # workaround for appimages
        # MESSAGING
        ayugram-desktop # telegram client
        # CODING
        wl-clipboard # neovim requiring this
        zed-editor
        wget
        # NOTES RELATED
        # WINE RELATED
        wineWow64Packages.stable
      ])
      ++ unstablePkgs;

    programs = {
      nh = {
        enable = true;
        clean.extraArgs = "--keep-since 4d --keep 3";
        flake = "/home/sas/new-nix-config";
      };
      localsend.enable = true;
    };
    services.logind.settings.Login = {
      HandleLidSwitch = "ignore";
      HandleLidSwitchExternalPower = "ignore";
      HandleLidSwitchDocked = "ignore";
    };
    services.openssh = {
      enable = true;
      settings.PasswordAuthentication = false;
    };

    # List font packages installed in system profile.
    fonts.packages = with pkgs; [
      ibm-plex
      nerd-fonts.jetbrains-mono
    ];
  };

  flake = {
    user = "sas";
  };
}
