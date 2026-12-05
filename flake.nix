{
  description = "MojoTUI development environment";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    { self, nixpkgs }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
    in
    {
      devShells = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
          commonPackages = with pkgs; [
            pixi
            git
            bash
            coreutils
            curl
            gnumake
            pkg-config
            python3
            ripgrep
          ];
          linuxPackages = with pkgs; [
            clang
            ncurses
            libffi
            zlib
          ];
          darwinPackages = with pkgs; [
            libiconv
            darwin.apple_sdk.frameworks.Security
            darwin.apple_sdk.frameworks.SystemConfiguration
          ];
        in
        {
          default = pkgs.mkShell {
            packages =
              commonPackages
              ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux linuxPackages
              ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isDarwin darwinPackages;

            shellHook = ''
              echo "MojoTUI Nix development shell"
              echo "Next: pixi install --locked"
              echo "Run checks with: pixi run --locked check"
            '';
          };
        }
      );

      formatter = forAllSystems (system: (import nixpkgs { inherit system; }).nixfmt-tree);
    };
}
