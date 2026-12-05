{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    weathr.url = "github:Veirt/weathr";
    thyx.url = "github:rccyx/thyx";

    # nix-vscode-extensions = {
    #   url = "github:nix-community/nix-vscode-extensions";
    # };
  };

  outputs = {self, nixpkgs, nixpkgs-unstable, home-manager, weathr, thyx, ...} @ inputs: let #, nix-matlab, nix-vscode-extensions, ...} @ inputs: let
    stdenv.hostPlatform.system = "x86_64-linux";
    
    unstable = import nixpkgs-unstable {
      system = "x86_64-linux";
      config = {
        allowUnfree = true;
      };
    };
    
    user = "andromeda";
    inherit (self) outputs;
    
  in {
    nixosConfigurations.laniakea = nixpkgs.lib.nixosSystem {
      specialArgs = {
        inherit inputs user outputs nixpkgs-unstable;
      };

      modules = [
        # make home-manager as a module of nixos
        # so that home-manager configuration will be deployed automatically when executing `nixos-rebuild switch`
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.extraSpecialArgs = {
            inherit unstable user stdenv inputs outputs;
          };
          home-manager.users.${user} = import ./home.nix;
        }
        thyx.nixosModules.default
        {
          services.displayManager.sddm.thyx.enable = true;
          services.displayManager.sddm.wayland.enable = true;
        }
        ./configuration.nix
      ];
    };
  };
}
