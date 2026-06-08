{self, ...}: {
  flake.nixosModules.git = {
    home-manager.users.${self.user}.imports = [
      {
        programs.git = {
          enable = true;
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
