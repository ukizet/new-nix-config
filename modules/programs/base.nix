{self, ...}: {
  flake.nixosModules.base = {pkgs, ...}: {
    imports = [
      self.nixosModules.bash
      self.nixosModules.kitty
      self.nixosModules.vpn
      self.nixosModules.zen-browser
      self.nixosModules.nvf
      self.nixosModules.audio_prod
      self.nixosModules.video_prod
      self.nixosModules.git
    ];

    # List packages installed in system profile.
    environment.systemPackages = with pkgs; [
      (python3.withPackages (python-pkgs:
        with python-pkgs; [
          requests
        ]))
      yt-dlp
      gnome-clocks
      kdePackages.okular
      kdePackages.partitionmanager
      krita
      # nixos related
      appimage-run # workaround for appimages
      # computer info
      # fastfetch # os info
      # lshw # extended hardware info
      # resources
      htop
      # xwininfo
      # media
      # mpv # media player
      # stremio # movies & anime & shows. And.. now it's uses old qtwebengine.. so I can't use it
      ani-cli # anime in terminal
      # spotube
      # vlc # media player
      pqiv # image viewer
      # messaging
      # element-desktop
      ayugram-desktop # telegram client
      # vesktop # discord client
      # signal-desktop
      # tmpmail
      # coding
      wl-clipboard # neovim requiring this
      # vscodium-fhs
      zed-editor
      wget
      # podman-compose
      # waydroid
      # browsers
      # notes related
      rclone # sync tool
      # games related
      wineWow64Packages.stable
      # wineWow64Packages.fonts
      # steamcmd
      # piper # some shit for mouse
      # libratbag # some shit for mouse
      # protonup-qt
      # antimicrox
      # protontricks
      # pkg-config
      # unsorted
      peazip
      # qbittorrent-enhanced
      unzip
      # rustdesk-flutter # remote desktop
      # sweet
      # bitwarden-desktop # password manager
      # winetricks
      devenv # dev environment
      obsidian # notes
      # hardinfo2
      # inputs.yt-x.packages."${system}".default # youtube in terminal
      duf # disk usage util
      # flutter
      baobab # disk usage util
      hledger
      # hledger-ui
      nil
      alejandra
      rqbit
      # blanket
      # inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
      # nvtopPackages.full
      btop
      # lmstudio
      nix-init # make nixpkgs with ease
      # dua
      # bleachbit
      # zeroclaw
      # vscodium-fhs
      # android-tools
      # gradle
      # javaPackages.compiler.openjdk17
      # rmpc # TUI music player
    ];

    programs = {
      nh = {
        enable = true;
        clean.extraArgs = "--keep-since 4d --keep 3";
        flake = "/home/sas/new-nix-config";
      };
      localsend.enable = true;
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
