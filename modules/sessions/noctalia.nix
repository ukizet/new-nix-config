{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.noctalia = {pkgs, ...}: {
    services.upower.enable = true;

    # Add ‘input’ for slowbango :3
    users.users.${self.user}.extraGroups = ["input"];

    environment.systemPackages = with pkgs; [
      noctalia-shell
    ];

    home-manager.users.${self.user} = {
      imports = [
        inputs.noctalia.homeModules.default
      ];

      home.packages = with pkgs; [
        kdePackages.breeze
        kdePackages.breeze-icons
      ];

      home.sessionVariables = {
        QS_ICON_THEME = "breeze-dark";
      };
    };
  };
}
