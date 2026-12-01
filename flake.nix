{
  description = "yabai - tiling window manager for macOS, with macOS 27 Golden Gate support";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "aarch64-darwin"
        "x86_64-darwin"
      ];

      mkYabai =
        pkgs:
        pkgs.stdenvNoCC.mkDerivation {
          pname = "yabai";
          version = "7.1.25-macos27";

          src = self;

          nativeBuildInputs = [ pkgs.installShellFiles ];

          dontConfigure = true;

          buildPhase = ''
            runHook preBuild
            unset SDKROOT DEVELOPER_DIR MACOSX_DEPLOYMENT_TARGET
            HOME=$TMPDIR PATH=${pkgs.xxd}/bin:/usr/bin:/bin:/usr/sbin:/sbin make install
            /usr/bin/codesign --force --sign - --identifier com.asmvik.yabai bin/yabai
            runHook postBuild
          '';

          installPhase = ''
            runHook preInstall
            mkdir -p $out/bin
            cp bin/yabai $out/bin/yabai
            installManPage doc/yabai.1
            runHook postInstall
          '';

          meta = {
            description = "A tiling window manager for macOS";
            homepage = "https://github.com/dracarys18/yabai";
            license = pkgs.lib.licenses.mit;
            platforms = pkgs.lib.platforms.darwin;
            mainProgram = "yabai";
          };
        };
    in
    {
      packages = nixpkgs.lib.genAttrs systems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = mkYabai pkgs;
          yabai = mkYabai pkgs;
        }
      );
    };
}
