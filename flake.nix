{
  inputs = {
    clan-core.url = "https://git.clan.lol/clan/clan-core/archive/main.tar.gz";
    flake-parts = {
      inputs.nixpkgs-lib.follows = "clan-core/nixpkgs";
      url = "github:hercules-ci/flake-parts";
    };
    nixpkgs.follows = "clan-core/nixpkgs";
  };

  outputs =
    inputs@{
      flake-parts,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      clan.imports = [ ./clan.nix ];

      imports = [ inputs.clan-core.flakeModules.default ];

      perSystem =
        {
          pkgs,
          inputs',
          ...
        }:
        {
          devShells.default = pkgs.mkShell {
            packages = [
              inputs'.clan-core.packages.clan-cli
              pkgs.age
              pkgs.ssh-to-age
              pkgs.sops
            ];
          };
        };

      systems = [ "x86_64-linux" ];
    };
}
