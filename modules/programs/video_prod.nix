{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.video_prod = {pkgs, ...}: let
    wrappedKdenlive = inputs.wrappers.lib.wrapPackage {
      inherit pkgs;
      package = pkgs.kdePackages.kdenlive;
      env = {
        QT_STYLE_OVERRIDE = "breeze";

        QT_PLUGIN_PATH = "${pkgs.kdePackages.breeze}/lib/qt-6/plugins:${pkgs.kdePackages.breeze}/lib/qt-5/plugins";
      };

      preHook = ''
        unset QT_QPA_PLATFORMTHEME
        unset QT_QPA_PLATFORMTHEME_NAME
      '';
    };
  in {
    environment.systemPackages = with pkgs; [
      # obs-studio
      # wrappedKdenlive
      blender
      davinci-resolve
      puredata
      gem
    ];
  };
}
