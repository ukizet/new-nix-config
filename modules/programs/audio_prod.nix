{inputs, ...}: {
  flake.nixosModules.audio_prod = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      reaper
      mixxx
    ];
  };
}
