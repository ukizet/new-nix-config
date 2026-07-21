{self, ...}: {
  flake.nixosModules.base = {pkgs, ...}: {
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
    environment.systemPackages = with pkgs; [
      # GENERAL
      (python3.withPackages (python-pkgs:
        with python-pkgs; [
          requests
        ]))
      opencode
      ffmpeg
      jq
      peazip
      unrar-free
      unzip
      devenv # dev environment
      obsidian # notes
      duf # disk usage util
      baobab # disk usage util
      hledger
      nil
      alejandra
      btop
      htop
      nvitop
      amdgpu_top
      nix-init # make nixpkgs with ease
      qbittorrent
      ani-cli # anime in terminal
      anki
      yt-dlp
      gnome-clocks
      kdePackages.okular
      kdePackages.partitionmanager
      krita
      # NIXOS RELATED
      appimage-run # workaround for appimages
      # pqiv # image viewer
      # MESSAGING
      ayugram-desktop # telegram client
      # CODING
      wl-clipboard # neovim requiring this
      zed-editor
      wget
      # NOTES RELATED
      # rclone # sync tool
      # WINE RELATED
      wineWow64Packages.stable
    ];

    programs = {
      nh = {
        enable = true;
        clean.extraArgs = "--keep-since 4d --keep 3";
        flake = "/home/sas/new-nix-config";
      };
      localsend.enable = true;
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
