{self, ...}: {
  flake.nixosModules.noctalia-niri-colors = {pkgs, ...}: let
    noctalia-niri-colors = pkgs.writeShellScriptBin "noctalia-niri-colors" ''
      JQ=${pkgs.jq}/bin/jq
      NIRI_MSG=${pkgs.niri}/bin/niri
      COLORS_JSON="$HOME/.config/noctalia/colors.json"
      OUTPUT="$HOME/.config/niri/colors.kdl"

      if [[ ! -f "$COLORS_JSON" ]]; then
        exit 0
      fi

      mPrimary=$($JQ -r '.mPrimary // "#ffffff"' "$COLORS_JSON")
      mOutline=$($JQ -r '.mOutline // "#888888"' "$COLORS_JSON")
      mError=$($JQ -r '.mError // "#ff0000"' "$COLORS_JSON")
      mShadow=$($JQ -r '.mShadow // "#000000"' "$COLORS_JSON")

      cat > "$OUTPUT" <<- EOF
      layout {
          gaps 8
          always-center-single-column
          background-color "transparent"
          center-focused-column "never"

          preset-column-widths {
              proportion 0.33333
              proportion 0.5
              proportion 0.66667
          }

          default-column-width { proportion 0.5; }

          focus-ring {
              width 3
              active-color "''${mPrimary}"
              inactive-color "''${mOutline}"
              urgent-color   "''${mError}"
          }

          border {
              active-color   "''${mPrimary}"
              inactive-color "''${mOutline}"
              urgent-color   "''${mError}"
              width 3
          }

          shadow {
              softness 30
              spread 5
              offset x=0 y=5
              color "''${mShadow}70"
          }

          struts { }

          tab-indicator {
              active-color   "''${mPrimary}"
              inactive-color "''${mOutline}"
              urgent-color   "''${mError}"
          }

          insert-hint {
              color "''${mPrimary}80"
          }
      }
      EOF

      $NIRI_MSG action load-config-file 2>/dev/null || true
    '';
  in {
    home-manager.users.${self.user} = {
      home.packages = [noctalia-niri-colors];

      # Run the script on every home-manager activation (sets initial colors)
      home.activation.noctalia-niri-colors = ''
        $DRY_RUN_CMD ${noctalia-niri-colors}/bin/noctalia-niri-colors
      '';

      # Systemd path unit: watch Noctalia's colors.json for changes
      systemd.user.services.noctalia-niri-colors = {
        Unit = {
          Description = "Sync Noctalia colors to niri";
          After = ["graphical-session.target"];
          PartOf = ["graphical-session.target"];
        };
        Service = {
          Type = "oneshot";
          ExecStart = "${noctalia-niri-colors}/bin/noctalia-niri-colors";
        };
      };

      systemd.user.paths.noctalia-niri-colors = {
        Unit = {
          Description = "Watch Noctalia colors.json for niri sync";
          After = ["graphical-session.target"];
          PartOf = ["graphical-session.target"];
        };
        Path = {
          PathModified = "%h/.config/noctalia/colors.json";
          Unit = "noctalia-niri-colors.service";
        };
        Install = {
          WantedBy = ["graphical-session.target"];
        };
      };
    };
  };
}
