# Headless coding server on Hetzner Cloud (x86_64). Same tools as the `wsl`
# machine, but reached via ssh.
#
# Install (wipes the server!), with the server running any Linux or the
# Hetzner rescue system and reachable as root via ssh:
#   nix run github:nix-community/nixos-anywhere -- \
#     --flake .#coding-server --target-host root@<ip>
#
# Or build a disk image and upload it as a snapshot, to create servers from:
#   nix build .#nixosConfigurations.coding-server.config.system.build.diskoImages
#   hcloud-upload-image upload --architecture x86 --compression zstd \
#     --description coding-server --image-path result/coding-server.raw.zst
# (needs HCLOUD_TOKEN; starts a temporary server, which costs a little)
#
# The first boot clones the dotfiles to ~/dotfiles, see below.
#
# Update, on the server:
#   sudo nixos-rebuild switch --flake ~/dotfiles/nixos/machines/coding-server
{
  lib,
  pkgs,
  modulesPath,
  ...
}:
{
  imports = [
    (modulesPath + "/profiles/qemu-guest.nix")
    ./disk-config.nix
    ../../overlays.nix
    ../../nix-ld.nix
    ../../users.nix
    ../../package-overrides.nix
    ../../packages.nix
    ../../general.nix
    ../../podman.nix
    ../../mlocate.nix
    ../../ollama.nix
    ../../jev-mcp.nix
  ];

  # Boots with both BIOS and UEFI; disko sets the grub device.
  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    efiInstallAsRemovable = true;
  };

  # A server created from the image has a larger disk than the image.
  boot.growPartition = true;
  fileSystems."/".autoResize = true;

  disko = {
    memSize = 4096; # of the VM that builds the image
    imageBuilder.extraPostVM = ''
      ${pkgs.zstd}/bin/zstd -T0 --rm "$out/coding-server.raw"
    '';
  };

  # The disk is small (40 GB): delete generations older than a week, and
  # hard-link identical files in the store.
  nix.gc = {
    automatic = true;
    dates = "Sun 03:00";
    options = "--delete-older-than 7d";
  };
  nix.optimise = {
    automatic = true;
    dates = [ "Sun 05:00" ];
  };

  # /home is a separate Hetzner volume, found by its label. Prepare a new one,
  # attached to the server, with (this erases it!):
  #   sudo mkfs.ext4 -L home /dev/disk/by-id/scsi-0HC_Volume_<id>
  # and reboot. `nofail`: without the volume the server still boots and can be
  # reached via ssh, only the home-manager setup does not run.
  fileSystems."/home" = {
    device = "/dev/disk/by-label/home";
    fsType = "ext4";
    options = [
      "nofail"
      "x-systemd.device-timeout=30s"
    ];
  };

  # IPv4 comes via DHCP. Hetzner does not announce IPv6 addresses; to use IPv6,
  # configure the server's address statically.
  networking.hostName = "coding-server";

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  # The only way in: add the keys of all machines you connect from.
  users.users.nathan.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPlDZ/kp7YMsq2fPSluXbp9Xo/JMF+AnSN6RSESdH7oG nixos@nixos"
  ];

  # nathan has no password, so sudo cannot ask for one (same as on WSL).
  security.sudo.wheelNeedsPassword = false;

  # zsh is the login shell; this sets up the system environment for it.
  programs.zsh.enable = true;

  # The home-manager activation downloads things (zellij plugins, uv and cargo
  # tools). On first boot it runs as a service: wait for the network, and give
  # it more time than the default 5 minutes.
  systemd.services.home-manager-nathan = {
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    unitConfig.RequiresMountsFor = [ "/home" ];
    serviceConfig = {
      TimeoutStartSec = lib.mkForce "30m";
      # A new volume is empty: NixOS creates the home directory before /home is
      # mounted. `+` runs this as root.
      ExecStartPre = "+${pkgs.coreutils}/bin/install -d -m 0700 -o nathan -g users /home/nathan";
    };
  };

  home-manager.users.nathan = { lib, ... }: {
    # background of "@host" in the prompt (oh-my-posh.yaml)
    home.sessionVariables.PROMPT_HOST_COLOR = "#870087";

    # The configs in ~/.config link into ~/dotfiles, and the zellij activation
    # fails without it. https, because a new server has no ssh key for github.
    home.activation.cloneDotfiles = lib.hm.dag.entryBetween [ "zellijConfig" ] [ "writeBoundary" ] ''
      if [ ! -e "$HOME/dotfiles" ]; then
        $DRY_RUN_CMD ${pkgs.git}/bin/git clone https://github.com/RudolfVonKrugstein/dotfiles.git "$HOME/dotfiles"
      fi
    '';

    installBundles = {
      hetzner = true;
      pdftools = true;
      # no sound card or keyboards to flash on a server
      audio = false;
      qmk = false;
      # keep the image small: no emacs and no rarely used languages
      emacs = false;
      ocaml = false;
      nim = false;
      zig = false;
    };
    # Commits from this server are marked as such, and signed with its ssh key
    # instead of the gpg key. Create it with `ssh-keygen -t ed25519`, and add it
    # to github as a signing key.
    programs.git = {
      signing = {
        format = "ssh";
        key = lib.mkForce "~/.ssh/id_ed25519.pub";
      };
      settings.user.name = lib.mkForce "coder";
    };

    # ask for the gpg passphrase in the terminal
    services.gpg-agent.pinentry.package = pkgs.pinentry-curses;
  };

  # NixOS release of the first install. Do not change it later.
  system.stateVersion = "26.11";
}
