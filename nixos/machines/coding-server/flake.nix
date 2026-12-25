{
  description = "Coding server (Hetzner Cloud) NixOS Flake config";

  inputs = {
    # NixOS official package source, using the nixos-26.11 branch here
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable"; # NixOS unstable channel
    # nixos-hardware
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    # NUR
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # declarative disk partitioning, used by nixos-anywhere for the install
    disko = {
      # not `latest` (1.13.0): it cannot build disk images with nixpkgs 26.11
      url = "github:nix-community/disko/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # neovim nightly
    neovim-nightly-overlay.url = "github:nix-community/neovim-nightly-overlay";
    # Home manager
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # agenix
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      nixos-hardware,
      neovim-nightly-overlay,
      home-manager,
      disko,
      agenix,
      nur,
      ...
    }@inputs:
    let
      inherit (self) outputs;
    in
    {
      nixosConfigurations.coding-server = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs outputs; };
        system = "x86_64-linux";
        modules = [
          { nix.registry.nixpkgs.flake = nixpkgs; }
          { nixpkgs.overlays = [ nur.overlays.default ]; }
          ./configuration.nix
          disko.nixosModules.disko
          home-manager.nixosModules.home-manager
          agenix.nixosModules.default
        ];
      };
    };
}
