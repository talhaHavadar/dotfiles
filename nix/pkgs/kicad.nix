{ lib
, kicad
, symlinkJoin
, makeWrapper
, python3
, # KiCad's embedded Python finds its stdlib through the first python3 on
  # PATH. Off NixOS that is the distro's python3, and the Nix libpython cannot
  # load its modules, for example Debian's built-in math.
  pythonOnPath ? false
}:
let
  # The interpreter KiCad links libpython from, so the stdlib version matches.
  kicadPython =
    (lib.findFirst (p: p ? pythonModule) { pythonModule = python3; } kicad.base.buildInputs).pythonModule;
in
symlinkJoin {
  name = "kicad-${kicad.version}";
  inherit (kicad) version meta;
  paths = [ kicad ];
  nativeBuildInputs = [ makeWrapper ];
  postBuild = ''
    stock=$(sed -n "s/.*NIX_KICAD10_STOCK_DATA_PATH-'\([^']*\)'.*/\1/p" ${kicad}/bin/kicad | head -n1)
    [ -d "$stock" ] || { echo "kicad: stock data path not found in wrapper" >&2; exit 1; }

    data=$out/share/kicad-stock-data
    mkdir -p $data
    for d in "$stock"/*; do
      [ "$(basename "$d")" = scripting ] || ln -s "$(readlink -f "$d")" "$data/$(basename "$d")"
    done
    cp -rL --no-preserve=mode "$stock/scripting" $data/scripting

    # wxPython 4.3 moved FACES from the editwindow module onto EditWindow.
    # KiCad 10 reads the module attribute when the desktop theme is dark.
    substituteInPlace $data/scripting/kicad_pyshell/kicad_pyeditor.py \
      --replace-fail "faces = editwindow.FACES" "faces = self.FACES"

    for f in $out/bin/*; do
      wrapProgram "$f" \
        --set NIX_KICAD10_STOCK_DATA_PATH $data \
        ${lib.optionalString pythonOnPath ''--prefix PATH : ${kicadPython}/bin''}
    done
  '';
}
