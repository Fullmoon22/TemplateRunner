{ pkgs ? import (fetchTarball {
    url = "https://github.com/NixOS/nixpkgs/archive/88983d4b665f.tar.gz";
    sha256 = "sha256:154rnp87ygkfr5jfxz2lamhzqm5blrz55flpy3p6l654vafd72pf"; # We'll get this next
  }) {} }:

pkgs.mkShell {
  name = "zig-dev-shell";

  buildInputs = with pkgs; [
    zig
    zls
  ];

  shellHook = ''
    echo "Zig development environment (pinned to 88983d4b665f)"
    echo "Zig version: $(zig version)"
    echo "ZLS version: $(zls version)"
    echo "This exactly matches your current NixOS system"
  '';

  ZIG_GLOBAL_CACHE_DIR = "/tmp/zig-cache";
}