{
  description = "Python venv mit C++ Bibliotheken";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = {nixpkgs, ...}: let
    system = "x86_64-linux";
    pkgs = import nixpkgs {inherit system;};
    runtimeLibs = with pkgs; [
      stdenv.cc.cc.lib
      zlib
      libGL
      libxkbcommon
      fontconfig
      freetype
      dbus
      glib
      nss
      nspr
      xorg.libX11
      xorg.libXext
      xorg.libXrender
      xorg.libXi
      xorg.libXrandr
      xorg.libxcb
      xorg.xcbutilwm
      xorg.xcbutilimage
      xorg.xcbutilkeysyms
      xorg.xcbutilrenderutil
      xorg.xcbutilcursor
      wayland
    ];
  in {
    devShells.${system}.default = pkgs.mkShell {
      packages = with pkgs;
        [
          python3
        ]
        ++ runtimeLibs;

      shellHook = ''
        export LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath runtimeLibs}:$LD_LIBRARY_PATH"
        export QT_QPA_PLATFORM="wayland;xcb"

        if [ ! -d ".venv" ]; then
          python3 -m venv .venv
        fi

        source .venv/bin/activate
        if [ -f "requirements.txt" ]; then
          if [ ! -f ".venv/.reqs_installed" ] || [ "requirements.txt" -nt ".venv/.reqs_installed" ]; then
            echo "Aktualisiere Python-Abhängigkeiten..."
            pip install -r requirements.txt && touch .venv/.reqs_installed
          fi
        fi
      '';
    };
  };
}
