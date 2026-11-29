{
  writeShellApplication,
  coreutils,
  gnugrep,
}:

writeShellApplication {
  name = "journal";

  runtimeInputs = [
    coreutils
    gnugrep
  ];

  text = builtins.readFile ./journal.sh;
}
