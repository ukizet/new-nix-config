{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.flatpak = {
    imports = [inputs.nix-flatpak.nixosModules.nix-flatpak];

    services.flatpak = {
      enable = true;
      update.auto = {
        enable = true;
        onCalendar = "monthly";
      };
      overrides = {
        global = {
          Context.sockets = ["wayland"];
          Environment = {
            XCURSOR_PATH = "/run/host/user-share/icons:/run/host/share/icons";
            GTK_THEME = "Adwaita:dark";
          };
        };
      };
      packages = ["org.d3cod3.Mosaic" "com.github.tchx84.Flatseal"];
    };
  };
}
