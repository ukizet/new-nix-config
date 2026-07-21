{self, ...}: {
  flake.nixosModules.git = {
    home-manager.users.${self.user}.imports = [
      {
        programs.git = {
          enable = true;
          settings = {
            aliases = {
              acp = "!f() { git add . && git commit -m \"$1\" && git push; }; f";
            };
            user = {
              name = "ukizet";
              email = "ukikatuki@gmail.com";
            };
            core = {
              editor = "nvim";
            };
          };
        };
      }
    ];
  };
}
