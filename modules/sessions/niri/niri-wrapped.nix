{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.niri-wrapped = {
    pkgs,
    lib,
    ...
  }: let
    mkMenu = menu: let
      configFile =
        pkgs.writeText "config.yaml"
        (pkgs.lib.generators.toYAML {} {
          anchor = "bottom-right";
          # ...
          inherit menu;
        });
    in
      pkgs.writeShellScriptBin "my-menu" ''
        exec ${pkgs.lib.getExe pkgs.wlr-which-key} ${configFile}
      '';
    wrappedNiri =
      (inputs.wrappers.wrapperModules.niri.apply {
        inherit pkgs;

        # 1. Read the static file and append dynamic Nix variables
        "config.kdl".content = ''
          include "/home/${self.user}/.config/niri/colors.kdl"
          include "/home/${self.user}/.config/niri/config-nix.kdl"
          ${builtins.readFile ./config.kdl}
          binds {
            ${builtins.readFile ./binds.kdl}
            Mod+d { spawn-sh "${pkgs.lib.getExe (mkMenu [
            {
              key = "t";
              desc = "Terminal: Kitty";
              cmd = "kitty";
            }
            {
              key = "b";
              desc = "Browser: Zen";
              cmd = "zen";
            }
            {
              key = "e";
              desc = "Explorer: Nautilus";
              cmd = "nautilus";
            }
            {
              key = "o";
              desc = "Obsidian";
              cmd = "obsidian";
            }
            {
              key = "v";
              desc = "Video Editor: Kdenlive";
              cmd = "kdenlive";
            }
          ])}"; }
          }
        '';
      }).wrapper;
  in {
    imports = [
      self.nixosModules.dolphin
      self.nixosModules.labwc
      self.nixosModules.ly
      self.nixosModules.matugen
      self.nixosModules.noctalia
      self.nixosModules.noctalia-niri-colors
      self.nixosModules.theming
    ];

    programs.niri = {
      enable = true;
      package = wrappedNiri;
    };
    services.udisks2.enable = true; # Removable media.
    services.gvfs.enable = true; # Nautilus mount and trash support.

    environment.systemPackages = with pkgs; [
      brightnessctl
      btop
      eog
      gnome-themes-extra
      kdePackages.breeze
      kdePackages.breeze-icons
      kdePackages.kcalc
      mpv
      nautilus
      wl-clipboard
      xwayland-satellite
      xwayland
    ];

    home-manager.users.${self.user} = {config, ...}: {
      services.polkit-gnome.enable = true; # Enable Gnome polkit.
      systemd.user.services.polkit-gnome = {
        Service = {
          Restart = "on-failure";
          RestartSec = 1;
        };
        Unit = {
          StartLimitIntervalSec = 30;
          StartLimitBurst = 10;
        };
      };

      # Write custom config file.
      xdg.configFile."niri/config-nix.kdl".text =
        /*
        kdl
        */
        ''
          window-rule {
              geometry-corner-radius ${self.border.main}
          }
        '';

      # Set default applications.
      xdg.mimeApps = {
        enable = true;
        defaultApplications = let
          imageViewer = "org.gnome.eog.desktop";
          documentViewer = "org.kde.okular.desktop";
          videoViewer = "mpv.desktop";
        in {
          "image/png" = imageViewer;
          "image/jpg" = imageViewer;
          "image/jpeg" = imageViewer;
          "document/pdf" = documentViewer;
          "video/mp4" = videoViewer;
          "video/webm" = videoViewer;
        };
      };
    };
  };
}
