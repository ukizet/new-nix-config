{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.niri = {
    pkgs,
    lib,
    config,
    ...
  }: let
    # 1. Define your helper function
    mkMenu = menu: let
      configFile =
        pkgs.writeText "config.yaml"
        (pkgs.lib.generators.toYAML {} {
          anchor = "bottom-right";
          inherit menu;
        });
    in
      pkgs.writeShellScriptBin "my-menu" ''
        exec ${pkgs.lib.getExe pkgs.wlr-which-key} ${configFile}
      '';
    # 2. Define your custom Niri wrapper
  in {
    imports = [
      inputs.niri-flake.nixosModules.niri
      self.nixosModules.dolphin
      self.nixosModules.labwc
      self.nixosModules.ly
      self.nixosModules.matugen
      self.nixosModules.noctalia
      self.nixosModules.pywal
      self.nixosModules.theming
    ];

    nixpkgs.overlays = [inputs.niri-flake.overlays.niri];

    kitty.wal.enable = true;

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
    ];

    programs.niri.enable = true;
    home-manager.users.${self.user} = {config, ...}: {
      # 3. Enable Niri and assign your custom wrapper!
      # programs.niri.enable = true;
      programs.niri.settings = {
        input = {
          keyboard = {
            xkb = {
              layout = "us,ru";
              options = "grp:caps_toggle";
            };
            repeat-delay = 250;
            repeat-rate = 25;
          };
          touchpad = {
            tap = true;
            natural-scroll = true;
          };
          mouse = {
            accel-profile = "flat";
          };
          trackpoint = {
            accel-profile = "flat";
          };
          warp-mouse-to-focus = true;
          focus-follows-mouse = {
            max-scroll-amount = "95%";
          };
        };
        outputs = {
          eDP-1 = {
            mode = {
              width = 1920;
              height = 1080;
              refresh = 60.0;
            };
            scale = 1;
          };
        };
        layout = {
          gaps = 8.0;
          always-center-single-column = true;
          background-color = "transparent";
          center-focused-column = "never";
          preset-column-widths = [
            {
              proportion = 0.33333;
            }
            {
              proportion = 0.5;
            }
            {
              proportion = 0.66667;
            }
          ];
          default-column-width = {
            proportion = 0.5;
          };
          focus-ring = {
            width = 2.0;
          };
          border = {
            enable = true;
            width = 2.0;
          };
          shadow = {
            softness = 30.0;
            spread = 5.0;
            offset = {
              x = 0.0;
              y = 5.0;
            };
          };
          # struts = true;
        };
        spawn-at-startup = [
          {
            argv = [
              "noctalia-shell"
            ];
          }
        ];
        hotkey-overlay = {
          skip-at-startup = true;
        };
        # prefer-no-csd = {};
        screenshot-path = "~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png";
        animations = {};
        # layer-rules = [
        #   {
        #     matches = [
        #       {
        #         namespace = "^noctalia-overview*";
        #       }
        #     ];
        #     place-within-backdrop = true;
        #   }
        #   {
        #     matches = [
        #       {
        #         namespace = "^noctalia-(background|launcher-overlay|dock)-.*$";
        #       }
        #     ];
        #     background-effect = {
        #       xray = false;
        #     };
        #   }
        # ];
        # window-rules = [
        #   {
        #     clip-to-geometry = true;
        #     draw-border-with-background = false;
        #     background-effect = {
        #       blur = true;
        #     };
        #   }
        #   {
        #     matches = [
        #       {
        #         app-id = "^org\\.wezfurlong\\.wezterm$";
        #       }
        #     ];
        #     default-column-width = true;
        #   }
        #   {
        #     matches = [
        #       {
        #         app-id = "firefox$";
        #         title = "^Picture-in-Picture$";
        #       }
        #     ];
        #     open-floating = true;
        #   }
        # ];
        debug = {
          honor-xdg-activation-with-invalid-serial = true;
        };
        binds = {
          "Mod+d" = {
            action.spawn-sh = pkgs.lib.getExe (mkMenu [
              {
                key = "f";
                desc = "Firefox";
                cmd = "firefox";
              }
            ]);
          };
          "Mod+Shift+Slash" = {
            action = {
              show-hotkey-overlay = [];
            };
          };
          "Mod+Alt+O" = {
            hotkey-overlay = {
              title = "Obsidian";
            };
            action = {
              spawn = "obsidian";
            };
          };
          "Mod+Alt+B" = {
            hotkey-overlay = {
              title = "Browser: zen";
            };
            action = {
              spawn-sh = "zen";
            };
          };
          "Mod+Alt+T" = {
            hotkey-overlay = {
              title = "Terminal: kitty";
            };
            action = {
              spawn = "kitty";
            };
          };
          "Mod+Alt+D" = {
            hotkey-overlay = {
              title = "labwc";
            };
            action = {
              spawn-sh = "labwc -s sfwbar";
            };
          };
          "Mod+Alt+E" = {
            hotkey-overlay = {
              title = "Explorer: nautilus";
            };
            action = {
              spawn = "nautilus";
            };
          };
          "Mod+P" = {
            hotkey-overlay = {
              title = "Launcher: noctalia-shell";
            };
            action = {
              spawn-sh = "noctalia-shell ipc call launcher toggle";
            };
          };
          "Mod+S" = {
            hotkey-overlay = {
              title = "Settings: noctalia-shell";
            };
            action = {
              spawn-sh = "noctalia-shell ipc call settings toggle";
            };
          };
          "XF86AudioRaiseVolume" = {
            allow-when-locked = true;
            action = {
              spawn-sh = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.05+ -l 1.0";
            };
          };
          "XF86AudioLowerVolume" = {
            allow-when-locked = true;
            action = {
              spawn-sh = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.05-";
            };
          };
          "XF86AudioMute" = {
            allow-when-locked = true;
            action = {
              spawn-sh = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
            };
          };
          "XF86AudioMicMute" = {
            allow-when-locked = true;
            action = {
              spawn-sh = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
            };
          };
          "XF86AudioPlay" = {
            allow-when-locked = true;
            action = {
              spawn-sh = "playerctl play-pause";
            };
          };
          "XF86AudioStop" = {
            allow-when-locked = true;
            action = {
              spawn-sh = "playerctl stop";
            };
          };
          "XF86AudioPrev" = {
            allow-when-locked = true;
            action = {
              spawn-sh = "playerctl previous";
            };
          };
          "XF86AudioNext" = {
            allow-when-locked = true;
            action = {
              spawn-sh = "playerctl next";
            };
          };
          "XF86MonBrightnessUp" = {
            allow-when-locked = true;
            action = {
              spawn = [
                "brightnessctl"
                "--class=backlight"
                "set"
                "+5%"
              ];
            };
          };
          "XF86MonBrightnessDown" = {
            allow-when-locked = true;
            action = {
              spawn = [
                "brightnessctl"
                "--class=backlight"
                "set"
                "5%-"
              ];
            };
          };
          "Mod+O" = {
            repeat = false;
            action = {
              toggle-overview = [];
            };
          };
          "Mod+Q" = {
            hotkey-overlay = {
              title = "Close window";
            };
            repeat = false;
            action = {
              close-window = [];
            };
          };
          "Mod+Left" = {
            action = {
              focus-column-left = [];
            };
          };
          "Mod+Down" = {
            action = {
              focus-window-down = [];
            };
          };
          "Mod+Up" = {
            action = {
              focus-window-up = [];
            };
          };
          "Mod+Right" = {
            action = {
              focus-column-right = [];
            };
          };
          "Mod+H" = {
            action = {
              focus-column-left = [];
            };
          };
          "Mod+J" = {
            action = {
              focus-window-down = [];
            };
          };
          "Mod+K" = {
            action = {
              focus-window-up = [];
            };
          };
          "Mod+L" = {
            action = {
              focus-column-right = [];
            };
          };
          "Mod+Shift+Left" = {
            action = {
              move-column-left = [];
            };
          };
          "Mod+Shift+Down" = {
            action = {
              move-window-down = [];
            };
          };
          "Mod+Shift+Up" = {
            action = {
              move-window-up = [];
            };
          };
          "Mod+Shift+Right" = {
            action = {
              move-column-right = [];
            };
          };
          "Mod+Shift+H" = {
            action = {
              move-column-left = [];
            };
          };
          "Mod+Shift+J" = {
            action = {
              move-window-down = [];
            };
          };
          "Mod+Shift+K" = {
            action = {
              move-window-up = [];
            };
          };
          "Mod+Shift+L" = {
            action = {
              move-column-right = [];
            };
          };
          "Mod+Home" = {
            action = {
              focus-column-first = [];
            };
          };
          "Mod+End" = {
            action = {
              focus-column-last = [];
            };
          };
          "Mod+Ctrl+Home" = {
            action = {
              move-column-to-first = [];
            };
          };
          "Mod+Ctrl+End" = {
            action = {
              move-column-to-last = [];
            };
          };
          "Mod+Ctrl+Left" = {
            action = {
              focus-monitor-left = [];
            };
          };
          "Mod+Ctrl+Down" = {
            action = {
              focus-monitor-down = [];
            };
          };
          "Mod+Ctrl+Up" = {
            action = {
              focus-monitor-up = [];
            };
          };
          "Mod+Ctrl+Right" = {
            action = {
              focus-monitor-right = [];
            };
          };
          "Mod+Shift+Ctrl+Left" = {
            action = {
              move-column-to-monitor-left = [];
            };
          };
          "Mod+Shift+Ctrl+Down" = {
            action = {
              move-column-to-monitor-down = [];
            };
          };
          "Mod+Shift+Ctrl+Up" = {
            action = {
              move-column-to-monitor-up = [];
            };
          };
          "Mod+Shift+Ctrl+Right" = {
            action = {
              move-column-to-monitor-right = [];
            };
          };
          "Mod+Page_Down" = {
            action = {
              focus-workspace-down = [];
            };
          };
          "Mod+Page_Up" = {
            action = {
              focus-workspace-up = [];
            };
          };
          "Mod+U" = {
            action = {
              focus-workspace-down = [];
            };
          };
          "Mod+I" = {
            action = {
              focus-workspace-up = [];
            };
          };
          "Mod+Ctrl+Page_Down" = {
            action = {
              move-column-to-workspace-down = [];
            };
          };
          "Mod+Ctrl+Page_Up" = {
            action = {
              move-column-to-workspace-up = [];
            };
          };
          "Mod+Ctrl+U" = {
            action = {
              move-column-to-workspace-down = [];
            };
          };
          "Mod+Ctrl+I" = {
            action = {
              move-column-to-workspace-up = [];
            };
          };
          "Mod+Shift+Page_Down" = {
            action = {
              move-workspace-down = [];
            };
          };
          "Mod+Shift+Page_Up" = {
            action = {
              move-workspace-up = [];
            };
          };
          "Mod+Shift+U" = {
            action = {
              move-workspace-down = [];
            };
          };
          "Mod+Shift+I" = {
            action = {
              move-workspace-up = [];
            };
          };
          # "Mod+WheelScrollDown" = {
          #   cooldown-ms = 50.0;
          #   action = {
          #     focus-workspace-down = [];
          #   };
          # };
          # "Mod+WheelScrollUp" = {
          #   cooldown-ms = 50.0;
          #   action = {
          #     focus-workspace-up = [];
          #   };
          # };
          # "Mod+Ctrl+WheelScrollDown" = {
          #   cooldown-ms = 50.0;
          #   action = {
          #     move-column-to-workspace-down = [];
          #   };
          # };
          # "Mod+Ctrl+WheelScrollUp" = {
          #   cooldown-ms = 50.0;
          #   action = {
          #     move-column-to-workspace-up = [];
          #   };
          # };
          # "Mod+WheelScrollRight" = {
          #   action = {
          #     focus-column-right = [];
          #   };
          # };
          # "Mod+WheelScrollLeft" = {
          #   action = {
          #     focus-column-left = [];
          #   };
          # };
          # "Mod+Ctrl+WheelScrollRight" = {
          #   action = {
          #     move-column-right = [];
          #   };
          # };
          # "Mod+Ctrl+WheelScrollLeft" = {
          #   action = {
          #     move-column-left = [];
          #   };
          # };
          # "Mod+Shift+WheelScrollDown" = {
          #   action = {
          #     focus-column-right = [];
          #   };
          # };
          # "Mod+Shift+WheelScrollUp" = {
          #   action = {
          #     focus-column-left = [];
          #   };
          # };
          # "Mod+Ctrl+Shift+WheelScrollDown" = {
          #   action = {
          #     move-column-right = [];
          #   };
          # };
          # "Mod+Ctrl+Shift+WheelScrollUp" = {
          #   action = {
          #     move-column-left = [];
          #   };
          # };
          "Mod+1" = {
            action = {
              focus-workspace = 1.0;
            };
          };
          "Mod+2" = {
            action = {
              focus-workspace = 2.0;
            };
          };
          "Mod+3" = {
            action = {
              focus-workspace = 3.0;
            };
          };
          "Mod+4" = {
            action = {
              focus-workspace = 4.0;
            };
          };
          "Mod+5" = {
            action = {
              focus-workspace = 5.0;
            };
          };
          "Mod+6" = {
            action = {
              focus-workspace = 6.0;
            };
          };
          "Mod+7" = {
            action = {
              focus-workspace = 7.0;
            };
          };
          "Mod+8" = {
            action = {
              focus-workspace = 8.0;
            };
          };
          "Mod+9" = {
            action = {
              focus-workspace = 9.0;
            };
          };
          "Mod+Shift+1" = {
            action = {
              move-column-to-workspace = 1.0;
            };
          };
          "Mod+Shift+2" = {
            action = {
              move-column-to-workspace = 2.0;
            };
          };
          "Mod+Shift+3" = {
            action = {
              move-column-to-workspace = 3.0;
            };
          };
          "Mod+Shift+4" = {
            action = {
              move-column-to-workspace = 4.0;
            };
          };
          "Mod+Shift+5" = {
            action = {
              move-column-to-workspace = 5.0;
            };
          };
          "Mod+Shift+6" = {
            action = {
              move-column-to-workspace = 6.0;
            };
          };
          "Mod+Shift+7" = {
            action = {
              move-column-to-workspace = 7.0;
            };
          };
          "Mod+Shift+8" = {
            action = {
              move-column-to-workspace = 8.0;
            };
          };
          "Mod+Shift+9" = {
            action = {
              move-column-to-workspace = 9.0;
            };
          };
          "Mod+Comma" = {
            action = {
              consume-or-expel-window-left = [];
            };
          };
          "Mod+Period" = {
            action = {
              consume-or-expel-window-right = [];
            };
          };
          "Mod+Shift+Comma" = {
            action = {
              consume-window-into-column = [];
            };
          };
          "Mod+Shift+Period" = {
            action = {
              expel-window-from-column = [];
            };
          };
          "Mod+Ctrl+W" = {
            hotkey-overlay = {
              title = "Switch window width";
            };
            action = {
              switch-preset-column-width = [];
            };
          };
          "Mod+Ctrl+H" = {
            hotkey-overlay = {
              title = "Switch window height";
            };
            action = {
              switch-preset-window-height = [];
            };
          };
          "Mod+Ctrl+Shift+H" = {
            hotkey-overlay = {
              title = "Reset window height";
            };
            action = {
              reset-window-height = [];
            };
          };
          "Mod+F" = {
            hotkey-overlay = {
              title = "Maximize window";
            };
            action = {
              maximize-column = [];
            };
          };
          "Mod+Ctrl+F" = {
            hotkey-overlay = {
              title = "Borderless Fullscreen";
            };
            action = {
              fullscreen-window = [];
            };
          };
          "Mod+Ctrl+C" = {
            action = {
              center-column = [];
            };
          };
          "Mod+Alt+C" = {
            action = {
              center-visible-columns = [];
            };
          };
          "Mod+Minus" = {
            action = {
              set-column-width = "-10%";
            };
          };
          "Mod+Equal" = {
            action = {
              set-column-width = "+10%";
            };
          };
          "Mod+Shift+Minus" = {
            action = {
              set-window-height = "-10%";
            };
          };
          "Mod+Shift+Equal" = {
            action = {
              set-window-height = "+10%";
            };
          };
          "Mod+V" = {
            action = {
              toggle-window-floating = [];
            };
          };
          "Mod+Shift+V" = {
            action = {
              switch-focus-between-floating-and-tiling = [];
            };
          };
          Print = {
            action = {
              screenshot = [];
            };
          };
          "Ctrl+Print" = {
            action = {
              screenshot-screen = [];
            };
          };
          "Alt+Print" = {
            action = {
              screenshot-window = [];
            };
          };
          "Mod+Escape" = {
            allow-inhibiting = false;
            action = {
              toggle-keyboard-shortcuts-inhibit = [];
            };
          };
          "Ctrl+Alt+Delete" = {
            action = {
              quit = [];
            };
          };
          "Mod+Shift+M" = {
            action = {
              spawn-sh = "noctalia-shell ipc call sessionMenu toggle";
            };
          };
          "Mod+Shift+P" = {
            action = {
              power-off-monitors = [];
            };
          };
        };
      };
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

      xdg = {
        mimeApps = {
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
  };
}
