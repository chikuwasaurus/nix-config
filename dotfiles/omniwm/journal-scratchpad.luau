--!strict

return function()
  local wm = omniwm
  local slot = 1
  local bundleId = "com.mitchellh.ghostty"
  local title = "scratchpad:journal"

  -- Assign only the dedicated journal window to the scratchpad.
  wm.rule {
      bundleId = bundleId,
      titleRegex = "^" .. title .. "$",
      scratchpad = slot,
  }

  -- Toggle the scratchpad or launch journal if it is empty.
  wm.keymap.set("Control+Command+Space", function(ctx)
      for _, window in ctx.windows or {} do
          if window.scratchpadSlot == slot then
              wm.dispatch(wm.cmd.scratchpad("toggle", slot))
              return
          end
      end

      wm.launch({
          "/usr/bin/open",
          "-n", "-b", bundleId,
          "--args",
          "--title=" .. title,
          "-e", "/bin/zsh", "-lc", "exec journal",
      })
  end, {
      reads = { "windows", "details" },
  })

  -- Center the journal scratchpad whenever it gains focus.
  wm.on("window.active", function(event)
      for _, window in event.windows or {} do
          if window.id ~= event.id
              or window.scratchpadSlot ~= slot
              or not window.floating
              or not window.frame
          then
              continue
          end

          local frame = window.frame

          for _, monitor in event.monitors or {} do
              local area = monitor.workingFrame

              if monitor.id == window.monitor and area then
                  wm.dispatch("window", "set-floating-frame", window.id, {
                      x = area.x + (area.width - frame.width) / 2,
                      y = area.y + (area.height - frame.height) / 2,
                  })
                  return
              end
          end
      end
  end, {
      filter = { bundleId = bundleId },
      reads = { "windows", "monitors", "frames", "details" },
  })
end
