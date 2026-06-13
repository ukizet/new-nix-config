{self, ...}: {
  flake.nixosModules.alacritty = {
    config,
    lib,
    ...
  }: {
    options = {
    };

    config = {
      home-manager.users.${self.user} = {
        programs.alacritty = {
          enable = true;
          font = {
            name = "${self.font.mono}";
            size = 13;
          };
        };
      };
    };
  };
}
