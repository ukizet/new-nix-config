# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).
{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.laptop = {pkgs, ...}: {
    # Import NixOS modules.
    imports = [
      self.nixosModules.laptopHardware

      self.nixosModules.base
      self.nixosModules.gaming

      self.nixosModules.fastfetch
      self.nixosModules.home-manager

      # self.nixosModules.cinnamon
      # self.nixosModules.gnome
      # self.nixosModules.hyprland
      self.nixosModules.niri-wrapped
      # self.nixosModules.plasma
    ];

    # Use the systemd-boot EFI boot loader.
    boot = {
      loader = {
        systemd-boot.enable = true;
        efi.canTouchEfiVariables = true;
        timeout = 1;
      };
      kernelPackages = pkgs.linuxPackages_latest;
    };

    # Use the GRUB EFI boot loader.
    # boot.loader = {
    #   grub = {
    #     enable = true;
    #     device = "nodev"; # "nodev" is used for UEFI
    #     efiSupport = true;
    #     useOSProber = true;
    #   };
    #   efi.canTouchEfiVariables = true;
    # };

    # Enable flakes.
    nix.settings.experimental-features = ["nix-command" "flakes"];
    nix.settings.trusted-users = ["root" "sas"];

    # Enable store optimization on every rebuild.
    # nix.settings.auto-optimise-store = true;

    # Enable automatic garbace collection.
    # nix.gc = {
    #   automatic = true;
    #   dates = "weekly";
    #   options = "--delete-older-than 7d";
    # };

    networking.hostName = "nixos"; # Define your hostname.
    networking.firewall = {
      enable = true;
      trustedInterfaces = ["tailscale0"];
      # allowedUDPPorts = [config.services.tailscale.port];
      allowedTCPPorts = [22];
    };

    # Configure network connections interactively with nmcli or nmtui.
    networking.networkmanager.enable = true;

    # Set your time zone.
    time.timeZone = "Europe/Oslo";

    i18n = {
      defaultLocale = "en_US.UTF-8";
      extraLocaleSettings = {
        LC_ADDRESS = "nb_NO.UTF-8";
        LC_IDENTIFICATION = "nb_NO.UTF-8";
        LC_MEASUREMENT = "nb_NO.UTF-8";
        LC_MONETARY = "nb_NO.UTF-8";
        LC_NAME = "nb_NO.UTF-8";
        LC_NUMERIC = "nb_NO.UTF-8";
        LC_PAPER = "nb_NO.UTF-8";
        LC_TELEPHONE = "nb_NO.UTF-8";
        LC_TIME = "nb_NO.UTF-8";
      };
    };

    # Enable bluetooth.
    hardware.bluetooth.enable = true;

    services = {
      pulseaudio.enable = false;
      pipewire = {
        enable = true;
        alsa = {
          enable = true;
          support32Bit = true;
        };
        pulse.enable = true;
        jack.enable = true;
      };
    };

    # Enable TLP.
    services.tlp = {
      enable = true;
      settings = {
        CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";
        PLATFORM_PROFILE_ON_BAT = "balanced";
        CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
        PLATFORM_PROFILE_ON_AC = "performance";
      };
    };

    # Enable OpenCL support.
    hardware.graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = let
        pkgs = import inputs.nixpkgs-c5ae371f1 {
          system = "x86_64-linux";
          config.allowUnfree = true;
        };
      in
        with pkgs; [
          intel-compute-runtime-legacy1 # Use the latest driver commit that worked with DaVinci Resolve.
          # amdvlk # AMD Vulkan driver
        ];
    };

    # Prefer the AMD Radeon R5 M445 discrete GPU over Intel integrated graphics.
    environment.sessionVariables = {
      # DRI_PRIME = "1"; # Make all GL apps use the AMD GPU by default
    };

    users = {
      mutableUsers = false;
      users.sas = {
        hashedPassword = "$6$xTJiC6pPGBqUiUHe$XNM9CHPjlR4m.JMMdIAGME.A.A1XRzVA3siqZzChlTlRIjUyhVdnzDqS5y6Q3mYpGG1akPIj7D4HMuYQAhTcv0";
        openssh.authorizedKeys.keys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAD8QmN5irwr+2VFYj4GefgtE9oKAJIPZFyozvpn+yLT termux"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIL7EPTeDmb+56P51DJQEB40w09RSr2mLQEX0en2FXTtH windows-laptop"
        ];
        isNormalUser = true;
        description = "sas";
        extraGroups = [
          "networkmanager"
          "wheel"
          "docker"
          "realtime"
          "audio"
          "jackuser"
          "kvm"
        ];
      };
      defaultUserShell = pkgs.zsh;
    };

    # Allow unfree packages.
    nixpkgs.config.allowUnfree = true;

    zramSwap.enable = true;

    system.stateVersion = "25.11"; # Did you read the comment?
  };
}
