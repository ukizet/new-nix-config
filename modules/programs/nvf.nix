{
  self,
  inputs,
  pkgs,
  ...
}: {
  flake.nixosModules.nvf = {
    home-manager.users.${self.user}.imports = [
      {
        imports = [inputs.nvf.homeManagerModules.default];

        home.sessionVariables = {
          MANPAGER = "nvim +Man!";
        };

        programs.neovim = {
          enable = true;
          defaultEditor = true;
        };

        programs.nvf = {
          enable = true;
          settings.vim = {
            # extraPackages = with pkgs; [
            #   fd
            #   ripgrep
            # ];
            theme = {
              enable = true;
              name = "catppuccin";
              style = "mocha";
              transparent = true;
            };
            viAlias = false;
            vimAlias = true;
            options = {
              shiftwidth = 2;
              tabstop = 2;
            };
            lsp = {
              enable = true;
              formatOnSave = true;
              inlayHints.enable = true;
              trouble.enable = true;
            };
            languages = {
              enableFormat = true;
              enableTreesitter = true;
              nix = {
                enable = true;
                extraDiagnostics.enable = true;
                lsp.enable = true;
              };
              # rust.enable = true;
              python.enable = true;
              markdown.enable = true;
              # ts = {
              #   enable = true;
              #   format.type = "biome";
              # };
              html.enable = true;
              # css.enable = true;
              # tailwind.enable = true;
              dart = {
                enable = true;
                # lsp.enable = true;
                # flutter-tools = {
                #   enable = true;
                #   color.enable = true;
                # };
              };
              yaml.enable = true;
              toml.enable = true;
            };
            statusline.lualine.enable = true;
            telescope = {
              enable = true;
              setupOpts = {
                pickers = {
                  find_files = {
                    hidden = true;
                    find_command = ["rg" "--files" "--hidden" "--glob" "!**/.git/*"];
                  };
                  live_grep = {
                    additional_args = ["--hidden"];
                  };
                };
              };
            };
            autopairs.nvim-autopairs.enable = true;
            autocomplete.nvim-cmp.enable = true;
            fzf-lua.enable = true;
            utility.oil-nvim = {
              enable = true;
              setupOpts = {
                view_options = {
                  show_hidden = true;
                };
              };
            };
            keymaps = [
              {
                key = "<leader>e";
                mode = ["n"];
                action = "<cmd>Oil<CR>";
                desc = "Toggle Oil (explorer)";
                silent = true;
              }
            ];
          };
        };
      }
    ];
  };
}
