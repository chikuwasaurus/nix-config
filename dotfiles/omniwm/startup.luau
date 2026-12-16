--!strict

return function()
    local wm = omniwm

    wm.timer({ afterSeconds = 1 }, function()
        wm.openApp("com.mitchellh.ghostty")
        wm.openApp("com.openai.codex")
        wm.openApp("com.apple.Safari")
    end)
end
