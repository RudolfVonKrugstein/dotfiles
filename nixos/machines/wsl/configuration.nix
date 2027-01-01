# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

# NixOS-WSL specific options are documented on the NixOS-WSL repository:
# https://github.com/nix-community/NixOS-WSL

{
  config,
  lib,
  pkgs,
  ...
}:
let
  unstable = import <nixos-unstable> {
    config = {
      allowUnfree = true;
    };
  };
in
{
  imports = [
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

  wsl.enable = true;
  wsl.defaultUser = "nathan";

  home-manager.users.nathan.installBundles.wsl = true;
  home-manager.users.nathan.installBundles.hetzner = true;
  home-manager.users.nathan.installBundles.pdftools = true;
  # background of "@host" in the prompt (oh-my-posh.yaml)
  home-manager.users.nathan.home.sessionVariables.PROMPT_HOST_COLOR = "#005f87";

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It's perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.11"; # Did you read the comment?
}
