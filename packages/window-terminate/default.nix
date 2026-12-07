{
  writeShellApplication,
  umbriel,
  jq,
}:

writeShellApplication {
  name = "window-terminate";

  runtimeInputs = [
    umbriel
    jq
  ];

  text = ''
    # Get the PID of the focused window.
    pid=$(umbriel focused-window --json |
      jq -er '.pid | select(type == "number" and . > 1)')

    # Request process termination.
    kill -TERM "$pid"
  '';
}
