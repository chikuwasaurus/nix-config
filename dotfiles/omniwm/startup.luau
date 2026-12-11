--!strict

return function()
    local wm = omniwm

    wm.timer({ afterSeconds = 1 }, function()
        wm.openApp("com.openai.codex")
        wm.openApp("dev.herdr.app")
        wm.openApp("com.apple.Safari")
    end)
end
