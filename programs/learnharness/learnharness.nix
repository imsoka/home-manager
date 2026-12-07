{ pkgs, learnharnessRelease, ... }:

# LearnHarness (https://github.com/amosblomqvist/learnharness): AppImage de la
# última release de GitHub, empaquetado al estilo nixpkgs en ./package.nix.
{
  home.packages = [ (pkgs.callPackage ./package.nix { inherit learnharnessRelease; }) ];

  # Mantiene vivo en el store el latest-linux.yml fijado en flake.lock: así un
  # `nix-collect-garbage` no obliga a volver a descargarlo (si entretanto ha salido
  # otra release, la descarga no cuadraría con el hash del lock).
  xdg.dataFile."learnharness/latest-linux.yml".source = learnharnessRelease;
}
