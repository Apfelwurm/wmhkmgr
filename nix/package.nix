{ lib, stdenvNoCC, makeWrapper, python3, kdotool }:

let
  # Single source of truth for the version: the first line of debian/changelog.
  changelog = lib.head (lib.splitString "\n" (builtins.readFile ../debian/changelog));
in
stdenvNoCC.mkDerivation {
  pname = "wmhkmgr";
  version = lib.head (builtins.match "wmhkmgr \\(([^)]+)\\).*" changelog);
  src = lib.cleanSource ../.;

  nativeBuildInputs = [ makeWrapper ];
  buildInputs = [ (python3.withPackages (ps: [ ps.jeepney ])) ];
  makeFlags = [ "PREFIX=$(out)" ];

  # A kdotool path set under [tools] in the config still takes precedence.
  postFixup = ''
    wrapProgram $out/bin/wmhkmgr \
      --suffix PATH : ${lib.makeBinPath [ kdotool ]}
  '';

  meta = {
    description = "Focus, cycle or launch application windows by shortcut";
    homepage = "https://github.com/Apfelwurm/wmhkmgr";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    mainProgram = "wmhkmgr";
  };
}
