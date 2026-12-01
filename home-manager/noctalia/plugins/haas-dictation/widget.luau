local STATES = {
    idle = {
        glyph = "microphone",
        color = "on_surface",
        text = "",
        tooltip = "Ready",
    },
    recording = {
        glyph = "player-record-filled",
        color = "error",
        text = "Listening",
        tooltip = "Recording",
    },
    error = {
        glyph = "alert-triangle",
        color = "error",
        text = "",
        tooltip = "Dictation unavailable",
    },
}

local polling = false

local function render(state)
    -- Resolve the visual properties for the current state.
    local visual = STATES[state] or STATES.error

    barWidget.setGlyph(visual.glyph)
    barWidget.setGlyphColor(visual.color)
    barWidget.setText(visual.text)

    barWidget.setTooltip(table.concat({
        "Haas Dictation",
        "",
        "Status: " .. visual.tooltip,
        "Model: Haas-ja-v1.0",
        "Backend: Vulkan",
        "VAD: Silero",
        "",
        "Left click: Toggle dictation",
        "Right click: Stop dictation",
    }, "\n"))
end

local function refresh()
    -- Prevent overlapping status requests.
    if polling then
        return
    end

    polling = true

    local launched = noctalia.runAsync(
        { "haas-dictate", "status" },
        function(result)
            polling = false

            if result.exitCode ~= 0 then
                render("error")
                return
            end

            local state = result.stdout:match("^%s*(.-)%s*$")
            render(state)
        end
    )

    if not launched then
        polling = false
        render("error")
    end
end

function update()
    -- Poll the dictation status every 500 milliseconds.
    noctalia.setUpdateInterval(500)
    refresh()
end

function onClick()
    -- Toggle dictation without blocking the widget.
    noctalia.runAsync({ "haas-dictate", "toggle" })
end

function onRightClick()
    -- Stop the active dictation session.
    noctalia.runAsync({ "haas-dictate", "stop" })
end

function onIpc(event, payload)
    -- Allow external processes to request a refresh.
    if event == "refresh" then
        refresh()
    end
end
