{
  writeShellApplication,
  podsd,
  coreutils,
  jq,
  libnotify,
  util-linux,
}:

writeShellApplication {
  name = "airpods-toggle";

  runtimeInputs = [
    podsd
    coreutils
    jq
    libnotify
    util-linux
  ];

  text = ''
    # Prevent concurrent toggles.
    exec 9>"$XDG_RUNTIME_DIR/airpods-toggle.lock"
    flock -n 9 || exit 0

    fail() {
      notify-send "AirPods" "$1"
      exit 1
    }

    # Check the current connection state.
    connected=$(podsctl status --json | jq -r '
      select(.running and (.devices | length == 1))
      | .devices[0].connected
    ') || fail "Could not read AirPods status"

    case "$connected" in
      true)
        podsctl disconnect || fail "Failed to disconnect"
        exit 0
        ;;
      false)
        podsctl connect || fail "Failed to connect"
        ;;
      *)
        fail "Expected one paired device and a running podsd"
        ;;
    esac

    # Wait for the podsd session to become ready.
    for _ in {1..20}; do
      podsctl move-here 2>/dev/null && exit 0
      sleep 0.5
    done

    fail "Failed to switch audio to AirPods"
  '';
}
