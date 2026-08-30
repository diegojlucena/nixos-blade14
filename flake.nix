{
  description = "Razer Blade 14 (2023): NixOS 26.05 + Hyprland + Noctalia v5";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Intentionally uses Noctalia's own pinned nixpkgs. This keeps the host on
    # NixOS stable while allowing Noctalia v5 to use its current dependencies.
    noctalia.url = "github:noctalia-dev/noctalia";
  };

  outputs = inputs@{ nixpkgs, home-manager, noctalia, ... }: {
    nixosConfigurations.blade14 = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        ./configuration.nix
        home-manager.nixosModules.home-manager
        noctalia.nixosModules.default
      ];
    };
  };
}
