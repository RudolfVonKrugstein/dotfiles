
# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

# NixOS-WSL specific options are documented on the NixOS-WSL repository:
# https://github.com/nix-community/NixOS-WSL

{ config, lib, pkgs, ... }:
let
  unstable = import <nixpkgs-unstable> { config = { allowUnfree = true; }; };
in {
  imports = [
    ../package-overrides.nix
    ../general.nix
  ];

  # packages
  environment.packages = import ../system-packages-list.nix pkgs;

  # user settings
  user.shell = "${pkgs.zsh}/bin/zsh";
  home-manager.useGlobalPkgs = true;
  home-manager.config = {
    imports = [ ../home-manager/nathan.nix ];
    installBundles.playwright = false;
    # background of "@host" in the prompt (oh-my-posh.yaml)
    home.sessionVariables.PROMPT_HOST_COLOR = "#00706b";
  };

  # font
  terminal.font = "${pkgs.jetbrains-mono}/share/fonts/truetype/JetBrainsMono-Regular.ttf";

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It's perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.05"; # Did you read the comment?
}
