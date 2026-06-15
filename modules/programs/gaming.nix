{self, ...}: {
  flake.nixosModules.gaming = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      # prismlauncher
      lutris
    ];

    programs = {
      steam.enable = true;
      gamescope.enable = true;
    };
  };
}
