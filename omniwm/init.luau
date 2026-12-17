--!strict
local wm = omniwm
local modifiers = "Control+Option+Command+"

local apps = {
    C = "com.google.Chrome",
    F = "com.apple.finder",
    G = "com.google.Chrome.app.fmgjjmmmlfnkbppncabfkddbjimcfncm",
    H = "com.openai.codex",
    K = "com.tinyspeck.slackmacgap",
    M = "com.google.Chrome.app.kjgfgldnnfoeklkmfkjfagphfepbbdan",
    S = "com.spotify.client",
    T = "dev.herdr.app",
    V = "com.microsoft.VSCode",
    W = "net.whatsapp.WhatsApp",
    X = "com.google.Chrome.app.lodlkdfmihgonocnmddehnfgiljnadcf",
    Y = "com.google.Chrome.app.agimnkijcaahngcdmfeangaknmldooml",
}

for key, bundleId in pairs(apps) do
    wm.keymap.set(modifiers .. key, function(ctx)
        local target
        local bestRank = math.huge
        for _, window in ipairs(ctx.windows or {}) do
            if window.bundleId == bundleId and not window.minimized then
                local rank = window.focusRank or math.huge
                if not target or rank < bestRank then
                    target = window.id
                    bestRank = rank
                end
            end
        end

        if target then
            wm.dispatch("window", "focus", target)
        else
            wm.openApp(bundleId)
        end
    end, { reads = { "windows", "details" } })
end

wm.keymap.set(modifiers .. "Shift+C", wm.act.launch({
    "/usr/bin/open", "-na", "Google Chrome", "--args", "--guest",
}))
wm.keymap.set(modifiers .. "L", wm.act.launch({
    "/bin/sh", "-c", 'exec "$HOME/.local/bin/open_chrome_in_tab" localhost',
}))
