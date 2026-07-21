{self, ...}: {
  flake.nixosModules.git = {
    home-manager.users.${self.user}.imports = [
      {
        programs.git = {
          enable = true;
          aliases = {
            acp = "!f() { git add . && git commit -m \"$1\" && git push; }; f";
          };
          settings = {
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
