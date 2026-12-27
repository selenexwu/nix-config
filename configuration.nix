# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ lib, config, pkgs, inputs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  environment.pathsToLink = [ 
    "/libexec" # necessary for i3 
    "/share/zsh" # for zsh completion
    "/share/applications" # xdg portal + home manager needs this apparently
    "/share/xdg-desktop-portal" # xdg portal + home manager needs this apparently
  ];

  services.displayManager.defaultSession = "niri";

  # Registers the niri session with the display manager. Uses the same niri
  # package as home-manager so there is only one version installed.
  programs.niri = {
    enable = true;
    package = config.home-manager.users.selene.programs.niri.package;
  };

  services.xserver = {
    # Enable the X11 windowing system.
    enable = true;

    displayManager = {
      lightdm = {
        enable = true;
        extraConfig = "minimum-vt = 7";
      };
    };
    desktopManager = {
      xterm.enable = false;
    };
    windowManager.i3 = {
      enable = true;
      configFile = ./i3-config;
      extraPackages = with pkgs; [
        i3lock
      ];
    };
    # Configure keymap in X11
    xkb = {
      layout = "us";
    };
    videoDrivers = [ "modesetting" ];
  };

  console.keyMap = "us";

  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver # Hardware Acceleration
      vpl-gpu-rt # QSV
      intel-ocl
      intel-compute-runtime-legacy1
    ];
  };
  environment.sessionVariables = { LIBVA_DRIVER_NAME = "iHD"; };

  services.blueman.enable = true;
  programs.nm-applet.enable = true;

  # Previously pulled in by the XFCE module
  services.gvfs.enable = true; # trash, network shares and MTP in file managers
  services.udisks2.enable = true; # mounting removable drives
  services.upower.enable = true;
  services.system-config-printer.enable = true;
  services.gnome.glib-networking.enable = true; # TLS for GTK apps
  services.colord.enable = true;
  programs.gdk-pixbuf.modulePackages = [ pkgs.librsvg ]; # SVG icons in GTK apps

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    git
    vim 
    wget
    xev
    pavucontrol
    xfce4-volumed-pulse
    zathura
    qpdf
    zip
    unzip
    gcc
    gnumake
  ];

  # ZSH
  programs.zsh.enable = true;
  users.defaultUserShell = pkgs.zsh;

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };

  # Chinese input
  # i18n.inputMethod = {
  #   enable = true;
  #   type = "ibus";
  #   ibus.engines = with pkgs.ibus-engines; [ rime m17n ];
  # };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:
  #services.picom.enable = true;

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="backlight", RUN+="${pkgs.coreutils}/bin/chgrp video /sys/class/backlight/intel_backlight/brightness", RUN+="${pkgs.coreutils}/bin/chmod g+w /sys/class/backlight/intel_backlight/brightness"
  '';

  hardware.bluetooth = {
    enable = true;
    settings = {
      General = {
        Enable = "Source,Sink,Media,Socket";
      };
    };
  };

  nix = {
    # This will add each flake input as a registry
    # To make nix3 commands consistent with your flake
    registry = lib.mapAttrs (_: value: { flake = value; }) inputs;

    # This will additionally add your inputs to the system's legacy channels
    # Making legacy nix commands consistent as well, awesome!
    nixPath = lib.mapAttrsToList (key: value: "${key}=${value.to.path}") config.nix.registry;

    settings = {
      # Enable flakes and new 'nix' command
      experimental-features = ["nix-command" "flakes"];
      # Deduplicate and optimize nix store
      auto-optimise-store = true;
    };

    # Automatic garbage collection
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 1w";
    };
  };

  # Bootloader.
  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 10;
  };
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "SeleneLaptop"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
  networking.nameservers = [ "9.9.9.9" "8.8.8.8" "1.1.1.1" ];

  programs.wireshark = {
    enable = true;
  };

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager = {
    enable = true;
    # wifi.backend = "iwd";
    wifi.backend = "wpa_supplicant";
  };

  # wifi card settings to hopefully make it work better
  boot.extraModprobeConfig = ''
    options iwlwifi 11n_disable=8 led_mode=1 power_save=0 bt_coex_active=N
    options iwlmvm power_scheme=1
  '';

  # Set your time zone.
  # time.timeZone = lib.mkDefault "America/New_York";
  services.automatic-timezoned.enable = true;

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };


  # Enable CUPS to print documents.
  services.printing.enable = true;
  # Enable samba for printing over samba
  services.samba.enable = true;

  # Enable sound with pipewire.
  # sound.enable = true;
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.selene = {
    isNormalUser = true;
    description = "Selene";
    extraGroups = [ "networkmanager" "wheel" "video" "docker" "wireshark" ];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  boot.binfmt.registrations.appimage = {
    wrapInterpreterInShell = false;
    interpreter = "${pkgs.appimage-run}/bin/appimage-run";
    recognitionType = "magic";
    offset = 0;
    mask = ''\xff\xff\xff\xff\x00\x00\x00\x00\xff\xff\xff'';
    magicOrExtension = ''\x7fELF....AI\x02'';
  };

   virtualisation.virtualbox.host.enable = true;
   users.extraGroups.vboxusers.members = [ "selene" ];

   virtualisation.docker = {
     # Consider disabling the system wide Docker daemon
     enable = true;
   };

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.05"; # Did you read the comment?

}
