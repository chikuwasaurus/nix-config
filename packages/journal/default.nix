{
  writeShellApplication,
  coreutils,
  gnugrep,
  xdg-user-dirs,
  makeDesktopItem,
  symlinkJoin,
}:

let
  journal = writeShellApplication {
    name = "journal";
    runtimeInputs = [
      coreutils
      gnugrep
      xdg-user-dirs
    ];
    text = builtins.readFile ./journal.sh;
  };

  desktopItem = makeDesktopItem {
    name = "journal";
    desktopName = "Journal";
    genericName = "Personal Journal";
    comment = "Write and manage daily journal entries";
    exec = "journal";
    icon = "journal";
    terminal = true;
    categories = [ "Utility" ];
  };
in
symlinkJoin {
  name = "journal";

  paths = [
    journal
    desktopItem
  ];

  # Install the application icon into the standard icon theme directory.
  postBuild = ''
    install -Dm644 ${./icon.svg} \
      "$out/share/icons/hicolor/scalable/apps/journal.svg"
  '';

  meta.mainProgram = "journal";
}
