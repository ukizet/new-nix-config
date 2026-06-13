{self, ...}: {
  flake.nixosModules.video_prod = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      # (pkgs.bottles.override {removeWarningPopup = true; })
      # davinci-resolve
      # obs-studio
      # video-trimmer
    ];
  };
}
