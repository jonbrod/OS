{
  pkgs,
  ...
}:
{
  home.packages = [
    (pkgs.symlinkJoin {
      name = "qcad-wrapped";
      paths = [ pkgs.qcad ];
      buildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/qcad \
          --set QT_QPA_PLATFORM xcb
      '';
    })
  ];
}
