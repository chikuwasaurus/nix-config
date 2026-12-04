# Notes Synchronization

Automatically synchronize the [notes](https://github.com/chikuwasaurus/notes) across devices.

## Overview

The synchronization service is managed through Home Manager and supports both
Linux and macOS.

| Setting              | Value        |
| -------------------- | ------------ |
| Command              | `notes-sync` |
| Interval             | 5 minutes    |
| Automatic commit     | Enabled      |
| Automatic pull       | Enabled      |
| Automatic push       | Enabled      |
| Pull strategy        | Rebase       |
| Conflict resolution  | Manual       |
| Force push           | Disabled     |
| Concurrent execution | Prevented    |

## Synchronization Workflow

1. Acquire an exclusive lock.
2. Validate the repository and current branch.
3. Stage and commit local changes.
4. Pull remote changes using rebase.
5. Push the synchronized branch.

Commits are created only when local changes are detected.

Pull and push are attempted even when there are no new local changes.

If a rebase fails, the service attempts to abort it and stops synchronization
without pushing.

Local commits are retained when the network is unavailable. Failed
synchronization attempts are retried on the next scheduled run, provided no Git
operation remains in progress.

## Usage

### Synchronize Manually

Run synchronization without waiting for the next scheduled execution.

```sh
notes-sync
```

Run this command before switching between devices to ensure that pending changes
are synchronized.

## Linux

### Check Status

```sh
systemctl --user status notes-sync.timer
```

### Check the Next Scheduled Run

```sh
systemctl --user list-timers notes-sync.timer
```

### Run Manually

```sh
systemctl --user start notes-sync.service
```

### Pause Synchronization

```sh
systemctl --user stop notes-sync.timer
```

Check whether synchronization is still running.

```sh
systemctl --user status notes-sync.service
```

Wait for any ongoing synchronization to complete before performing manual Git operations.

### Resume Synchronization

```sh
systemctl --user start notes-sync.timer
```

### View Logs

```sh
journalctl --user -u notes-sync.service
```

### Follow Logs

```sh
journalctl --user -u notes-sync.service -f
```

## macOS

### Check Status

```sh
launchctl print "gui/$(id -u)/local.notes-sync"
```

### Run Manually

```sh
launchctl kickstart "gui/$(id -u)/local.notes-sync"
```

### Pause Synchronization

Ensure that no synchronization is running before unloading the LaunchAgent.

```sh
launchctl bootout "gui/$(id -u)/local.notes-sync"
```

### Resume Synchronization

```sh
launchctl bootstrap "gui/$(id -u)" \
  "$HOME/Library/LaunchAgents/local.notes-sync.plist"
```

### View Logs

```sh
cat ~/Library/Logs/notes-sync.log
```

### View Error Logs

```sh
cat ~/Library/Logs/notes-sync.error.log
```

### Follow Logs

```sh
tail -f \
  ~/Library/Logs/notes-sync.log \
  ~/Library/Logs/notes-sync.error.log
```

## Conflict Resolution

If synchronization fails due to a conflict:

1. Pause the synchronization service.
2. Ensure that no synchronization is running.
3. Check the repository status.
4. Resolve any existing Git operation before starting a new rebase.
5. Rebase local commits onto the remote branch.
6. Resolve conflicts manually.
7. Push the resolved changes.
8. Resume the synchronization service.

The service never performs force pushes or automatically resolves conflicts.

## Troubleshooting

If synchronization fails, check the following:

- The repository exists and is accessible.
- The expected branch is checked out.
- The configured remote and branch exist.
- Git user name and email address are configured.
- Git authentication and commit signing work non-interactively.
- No merge, rebase, or other Git operation is in progress.
- The network connection is available.
- The synchronization scheduler is active.

Run the synchronization command manually to diagnose errors.

```sh
notes-sync
```

## Important Notes

- Synchronization runs automatically every five minutes while the user scheduler
  is active.
- Local changes are committed before remote synchronization.
- Remote changes may modify files currently open in an editor.
- Avoid editing the same file simultaneously on multiple devices.
- The synchronization lock prevents concurrent service executions on the same
  device, but does not prevent manual Git operations or concurrent editing.
- Pause synchronization before performing complex manual Git operations.
- Temporary pauses may be reset after login or Home Manager activation.
- Keep the remote repository private if it contains personal information.
- Synchronization is not a substitute for independent backups.
