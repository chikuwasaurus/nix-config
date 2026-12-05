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

-- Reveal the scratchpad when the journal window opens.
wm.on("window.open", function(event)
    for _, window in event.windows or {} do
        if window.id == event.id
            and window.scratchpadSlot == slot
            and window.hiddenReason == "scratchpad"
        then
            wm.dispatch(wm.cmd.scratchpad("toggle", slot))
            return
        end
    end
end, {
    filter = { bundleId = bundleId },
    reads = { "windows", "details" },
})
