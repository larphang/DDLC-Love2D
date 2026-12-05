local creditsImages = {}
local creditsSegmentTimer
local creditsStartTime
local creditsScrollDuration = 15
local creditsScrollDistance = 1400
local creditsTerminal = {
    command = "",
    output = "",
    elapsed = 0,
    history = {},
    typing = false,
    visible = false,
    typeDuration = 0,
    outputAdded = false,
}

local function image(path)
    if not creditsImages[path] then
        creditsImages[path] = love.graphics.newImage(path)
    end
    return creditsImages[path]
end

local function drawImage(imageData, x, y, width, height, alpha)
    love.graphics.setColor(1, 1, 1, alpha or 1)
    love.graphics.draw(
        imageData,
        x,
        y,
        0,
        width / imageData:getWidth(),
        height / imageData:getHeight()
    )
end

local creditsTerminalFont = love.graphics.newFont("fonts/gui/F25_Bank_Printer.ttf", 18)
local creditsTerminalTextWidth = 600
registerImageDisplayable("credits_terminal", function()
    local displayable = {}
    function displayable:tick(dt)
        if not creditsTerminal.visible then
            return
        end
        creditsTerminal.elapsed = creditsTerminal.elapsed + dt
        if creditsTerminal.typing
            and not creditsTerminal.outputAdded
            and creditsTerminal.elapsed >= creditsTerminal.typeDuration then
            creditsTerminal.outputAdded = true
            table.insert(creditsTerminal.history, 1, creditsTerminal.output)
            while #creditsTerminal.history > 5 do
                table.remove(creditsTerminal.history)
            end
        end
    end
    function displayable:draw(alpha)
        if not creditsTerminal.visible then
            return
        end

        love.graphics.push("all")
        love.graphics.origin()
        love.graphics.setBlendMode("alpha", "alphamultiply")
        love.graphics.setColor(51 / 255, 51 / 255, 51 / 255, (alpha or 1) * 0.75)
        love.graphics.rectangle("fill", 0, 0, 640, 180)
        love.graphics.setFont(creditsTerminalFont)
        love.graphics.setColor(1, 1, 1, alpha or 1)

        local visibleCommand = creditsTerminal.command
        if creditsTerminal.typing then
            visibleCommand = visibleCommand:sub(
                1,
                math.min(#visibleCommand, math.floor(creditsTerminal.elapsed * 80))
            )
        end
        local _, commandLines = creditsTerminalFont:getWrap(
            visibleCommand,
            creditsTerminalTextWidth
        )
        if #commandLines == 0 then
            commandLines = { "" }
        end
        love.graphics.print(">", 5, 10)
        for index, line in ipairs(commandLines) do
            love.graphics.print(line, 30, 10 + (index - 1) * 22)
        end
        if creditsTerminal.typing then
            local lastLine = commandLines[#commandLines]
            local caretX = math.min(630, 30 + creditsTerminalFont:getWidth(lastLine))
            love.graphics.print("_", caretX, 10 + (#commandLines - 1) * 22)
        else
            love.graphics.print("_", 30, 10)
        end

        local outputY = 50 + #commandLines * 22
        local lastOutput = math.min(#creditsTerminal.history, 4)
        for index = 1, lastOutput do
            local _, outputLines = creditsTerminalFont:getWrap(
                creditsTerminal.history[index],
                creditsTerminalTextWidth
            )
            for _, line in ipairs(outputLines) do
                if outputY + 18 > 180 then
                    break
                end
                love.graphics.print(line, 30, outputY)
                outputY = outputY + 22
            end
        end
        love.graphics.pop()
    end
    return displayable
end)

local function registerImage(name, path, draw)
    registerImageDisplayable(name, function(settings)
        local displayable = { elapsed = 0, settings = settings or {} }
        function displayable:tick(dt)
            self.elapsed = self.elapsed + dt
        end
        displayable.draw = draw or function(self, alpha)
            local asset = image(path)
            drawImage(asset, 0, 0, 1280, 720, alpha)
        end
        return displayable
    end)
end

for index = 1, 10 do
    local imageIndex = index
    for _, variant in ipairs({ "", "_locked", "_clearall" }) do
        local imageVariant = variant
        local name = "credits_cg" .. imageIndex .. variant
        registerImageDisplayable(name, function(settings)
            settings = settings or {}
            local xposition = settings.xposition or ((imageIndex % 2 == 1) and 896 or 384)
            local displayable = { elapsed = 0 }
            function displayable:tick(dt)
                self.elapsed = self.elapsed + dt
            end
            function displayable:draw(alpha)
                local source = "images/cg/credits/" .. imageIndex
                if imageVariant == "_locked" then
                    source = source .. "b"
                end
                local imageData = self.elapsed >= 8.6
                    and image("images/menu/notfound.png")
                    or image(source .. ".png")
                local yoffset = 740
                    - math.min(self.elapsed / creditsScrollDuration, 1) * creditsScrollDistance - 150
                drawImage(imageData, xposition - 320, 360 + yoffset - 180, 640, 360, alpha)
            end
            return displayable
        end)
    end
end

local creditsHeaderFont = love.graphics.newFont("fonts/gui/RifficFree-Bold.ttf", 36)
local creditsTextFont = love.graphics.newFont("fonts/gui/Halogen.ttf", 36)

registerImageDisplayable("credits_header", function(settings)
    settings = settings or {}
    local displayable = { text = settings.text or "", settings = settings, elapsed = 0 }
    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
    end
    function displayable:draw(alpha)
        love.graphics.setFont(creditsHeaderFont)
        love.graphics.setColor(1, 170 / 255, 230 / 255, alpha or 1)
        local yoffset = 920
            - math.min(self.elapsed / creditsScrollDuration, 1) * creditsScrollDistance
        love.graphics.printf(
            self.text,
            (self.settings.xposition or 320) - 350,
            yoffset + (self.settings.yoffset or -40),
            700,
            "center"
        )
    end
    return displayable
end)

registerImageDisplayable("credits_text", function(settings)
    settings = settings or {}
    local displayable = { text = settings.text or "", settings = settings, elapsed = 0 }
    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
    end
    function displayable:draw(alpha)
        love.graphics.setFont(creditsTextFont)
        love.graphics.setColor(1, 1, 1, alpha or 1)
        local yoffset = 920
            - math.min(self.elapsed / creditsScrollDuration, 1) * creditsScrollDistance
        love.graphics.printf(
            self.text,
            (self.settings.xposition or 320) - 350,
            yoffset + (self.settings.yoffset or 40),
            700,
            "center"
        )
    end
    return displayable
end)

local monikaCreditsFont = love.graphics.newFont("fonts/gui/m1.TTF", 40)
local lyricLines = {
    { "mcredits_1a", "Every day,", 10.33, -205, 0 },
    { "mcredits_1b", "I imagine a future where", 11.75, -35, 0 },
    { "mcredits_1c", "I can be with you", 13.76, 170, 0 },
    { "mcredits_2a", "In my hand", 19.45, -226, 50 },
    { "mcredits_2b", " is a pen that will write a poem", 20.9, -10, 50 },
    { "mcredits_2c", "of me and you", 23.27, 225, 50 },
    { "mcredits_3", "The ink flows down into a dark puddle", 28.35, 0, 100 },
    { "mcredits_4", " Just move your hand -- write the way into his heart!", 32.9, -5, 150 },
    { "mcredits_5", "But in this world of infinite choices", 37.5, 0, 200 },
    { "mcredits_6a", " What will it take", 42, -145, 250 },
    { "mcredits_6b", " just to find that special day?", 43.47, 85, 250 },
}

for _, line in ipairs(lyricLines) do
    local name, text, delay, xoffset, yoffset = unpack(line)
    registerImageDisplayable(name, function()
        local displayable = { elapsed = 0 }
        function displayable:tick(dt)
            self.elapsed = self.elapsed + dt
        end
        function displayable:draw(alpha)
            local elapsed = self.elapsed - delay
            if elapsed <= 0 then
                return
            end

            local dialogueSpeed = 0.3
            local visibleCharacters = math.min(#text, math.floor(elapsed * 100 * (dialogueSpeed or 1)))
            if visibleCharacters > 0 then
                love.graphics.push("all")
                love.graphics.setFont(monikaCreditsFont)
                love.graphics.setColor(1, 1, 1, alpha or 1)
                local textWidth = monikaCreditsFont:getWidth(text)
                love.graphics.print(
                    text:sub(1, visibleCharacters),
                    640 + xoffset - textWidth / 2,
                    250 + yoffset
                )
                love.graphics.pop()
            end
        end
        return displayable
    end)
end

registerImageDisplayable("credits_song_fade", function()
    local displayable = { elapsed = 0 }
    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
    end
    function displayable:draw(alpha)
        local opacity = math.min(math.max((self.elapsed - 48.62) / 1.5, 0), 1)
        love.graphics.setColor(0, 0, 0, (alpha or 1) * opacity)
        love.graphics.rectangle("fill", 0, 0, 1280, 720)
    end
    return displayable
end)

registerImage("credits_logo", "gui/logo.png", function(self, alpha)
    local opacity = math.min(self.elapsed / 2, 1)
    if self.elapsed > 6.5 then
        opacity = math.max(0, 1 - (self.elapsed - 6.5) / 2)
    end
    local asset = image("gui/logo.png")
    local width = asset:getWidth() * 0.6
    local height = asset:getHeight() * 0.6
    drawImage(asset, 640 - width / 2, 360 - height / 2, width, height, (alpha or 1) * opacity)
end)

registerImage("credits_ts", "images/bg/splash-white.png", function(self, alpha)
    local opacity = math.min(self.elapsed / 2, 1)
    if self.elapsed > 6.5 then
        opacity = math.max(0, 1 - (self.elapsed - 6.5) / 2)
    end
    local asset = image("images/bg/splash-white.png")
    local width = asset:getWidth() * 0.65
    local height = asset:getHeight() * 0.65
    drawImage(asset, 640 - width / 2, 432 - height / 2, width, height, (alpha or 1) * opacity)
end)

registerImageDisplayable("credits_made_with_love", function(settings)
    local displayable = { elapsed = 0 }
    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
    end
    function displayable:draw(alpha)
        local opacity = math.min(self.elapsed / 2, 1)
        if self.elapsed > 6.5 then
            opacity = math.max(0, 1 - (self.elapsed - 6.5) / 2)
        end
        love.graphics.setFont(creditsTextFont)
        love.graphics.setColor(1, 1, 1, (alpha or 1) * opacity)
        love.graphics.printf("made with love by", 0, 180, 1280, "center")
    end
    return displayable
end)

registerImageDisplayable("credits_poem_end", function(settings)
    local displayable = { settings = settings or {} }
    function displayable:draw(alpha)
        local asset = image("images/poem_special/poem_end.png")
        local scale = 720 / asset:getHeight()
        local width = asset:getWidth() * scale
        drawImage(asset, (1280 - width) / 2, 0, width, 720, alpha)
    end
    return displayable
end)

local glitchBackgrounds = {
    image("images/bg/end-glitch1.JPG"),
    image("images/bg/end-glitch2.JPG"),
    image("images/bg/end-glitch3.JPG"),
    image("images/bg/end-glitch4.JPG"),
}
registerImageDisplayable("end_glitch1", function()
    local displayable = { elapsed = 0 }
    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
    end
    function displayable:draw(alpha)
        local index = self.elapsed >= 28.65 and 4
            or self.elapsed >= 22.1 and 3
            or self.elapsed >= 9.45 and 2
            or 1
        local source = glitchBackgrounds[index]
        if index == 4 and (self.elapsed - 28.65) % 1.35 >= 1.25 then
            source = glitchBackgrounds[3]
        end
        local period = index == 1 and 1 or 4
        local offset = 1280 * (1 - (self.elapsed % period) / period)
        local scaleX = 1280 / source:getWidth()
        local scaleY = 720 / source:getHeight()
        love.graphics.setColor(1, 1, 1, (alpha or 1) * math.min(self.elapsed, 1))
        love.graphics.draw(source, 0, offset, 0, scaleX, scaleY)
        love.graphics.draw(source, 0, offset - 720, 0, scaleX, scaleY)
    end
    return displayable
end)

registerImageDisplayable("credits_noise", function()
    local noiseImages = {
        image("images/bg/noise1.jpg"),
        image("images/bg/noise2.jpg"),
        image("images/bg/noise3.jpg"),
        image("images/bg/noise4.jpg"),
    }
    local displayable = { elapsed = 0, flickerAlpha = 0.75, flickerElapsed = 0 }
    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
        self.flickerElapsed = self.flickerElapsed + dt
        if self.elapsed >= 2 and self.flickerElapsed >= 0.05 then
            self.flickerElapsed = 0
            self.flickerAlpha = ({ 0.5, 0.75, 1 })[love.math.random(1, 3)]
        end
    end
    function displayable:draw(alpha)
        local opacity
        if self.elapsed < 1.5 then
            opacity = self.elapsed / 1.5
        elseif self.elapsed < 2.75 then
            opacity = self.flickerAlpha
        elseif self.elapsed < 6.45 then
            opacity = 0.95
        elseif self.elapsed < 6.95 then
            opacity = 0.3
        elseif self.elapsed < 8.65 then
            opacity = 0.9
        elseif self.elapsed < 9.45 then
            opacity = 0.9 * (1 - (self.elapsed - 8.65) / 0.8)
        elseif self.elapsed < 22.1 then
            opacity = 0.5
        elseif self.elapsed < 22.35 then
            opacity = 0.85
        elseif self.elapsed < 28.2 then
            opacity = 0.5
        elseif self.elapsed < 28.65 then
            opacity = 0.3 + 0.6 * (self.elapsed - 28.2) / 0.45
        else
            opacity = 0.4
        end
        local source = noiseImages[math.floor(self.elapsed / 0.1) % #noiseImages + 1]
        drawImage(source, 0, 0, 1280, 720, (alpha or 1) * opacity)
    end
    return displayable
end)

registerImageDisplayable("credits_vignette", function()
    local source = image("images/bg/vignette.png")
    local displayable = { elapsed = 0, pulseA = 0, pulseB = 0 }
    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
        self.pulseA = self.pulseA + dt
        self.pulseB = self.pulseB + dt
        if self.pulseA >= 0.36 then
            self.pulseA = 0
        end
        if self.pulseB >= 0.49 then
            self.pulseB = 0
        end
    end
    function displayable:draw(alpha)
        local opacity = math.min(
            0.7 + 0.05 * (self.pulseA / 0.36) - 0.05 * (self.pulseB / 0.49),
            1
        )
        drawImage(source, 0, 0, 1280, 720, (alpha or 1) * opacity)
    end
    return displayable
end)

registerImageDisplayable("credits_bar", function()
    local displayable = { elapsed = 0 }
    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
    end
    function displayable:draw(alpha)
        local y = 720 - (self.elapsed % 15) / 15 * 1220
        love.graphics.setColor(0, 0, 0, (alpha or 1) * 0.3)
        love.graphics.rectangle("fill", 0, y, 1280, 500)
    end
    return displayable
end)

local stickerCharacters = { "sayori", "natsuki", "yuri", "monika" }
for index, character in ipairs(stickerCharacters) do
    local stickerIndex = index
    local stickerCharacter = character
    local stickerImage = image("gui/poemgame/" .. character:sub(1, 1) .. "_sticker_1.png")
    local timeKey = character .. "Time"
    local positionKey = character .. "Pos"
    local offsetKey = character .. "Offset"
    local zoomKey = character .. "Zoom"

    registerImageDisplayable("credits_sticker_" .. stickerIndex, function()
        local displayable = {
            elapsed = 0,
            pauseDuration = _G[timeKey] or love.math.random() * 4 + 4,
            cycleElapsed = 0,
            direction = _G[positionKey] or 0,
            xoffset = _G[offsetKey] or 0,
            xzoom = _G[zoomKey] or 1,
            moveTime = 0,
            moveElapsed = 0,
        }

        local function finishHorizontalMove(self)
            if self.direction > 0 then
                self.direction = love.math.random(-1, 0)
            elseif self.direction < 0 then
                self.direction = love.math.random(0, 1)
            else
                self.direction = love.math.random(-1, 1)
            end
            if self.xoffset * self.direction > 5 then
                self.direction = -self.direction
            end
            if self.direction > 0 then
                self.xzoom = -1
            elseif self.direction < 0 then
                self.xzoom = 1
            end
        end

        function displayable:tick(dt)
            self.elapsed = self.elapsed + dt

            local remaining = dt
            while remaining > 0 do
                if self.moveTime > 0 then
                    local movementTime = math.min(remaining, self.moveTime)
                    self.xoffset = self.xoffset + movementTime * 100 * self.direction
                    self.moveTime = self.moveTime - movementTime
                    self.moveElapsed = self.moveElapsed + movementTime
                    self.cycleElapsed = self.cycleElapsed + movementTime
                    remaining = remaining - movementTime

                    if self.moveTime <= 0 then
                        self.moveTime = 0
                        finishHorizontalMove(self)
                    end
                else
                    local waitTime = self.pauseDuration - self.cycleElapsed
                    if waitTime <= 0 then
                        self.cycleElapsed = 0
                        self.moveElapsed = 0
                        self.moveTime = 0.16
                        self.pauseDuration = love.math.random() * 4 + 4
                        _G[timeKey] = self.pauseDuration
                    else
                        local pauseTime = math.min(remaining, waitTime)
                        self.cycleElapsed = self.cycleElapsed + pauseTime
                        remaining = remaining - pauseTime
                    end
                end
            end

            _G[positionKey] = self.direction
            _G[offsetKey] = self.xoffset
            _G[zoomKey] = self.xzoom
        end

        function displayable:draw(alpha)
            if self.elapsed < 7.8 then
                return
            end

            local scrollProgress = math.min(
                (self.elapsed - 7.8) / creditsScrollDuration,
                1
            )
            local yoffset = 940 - scrollProgress * creditsScrollDistance
            local hop = 0
            if self.moveTime > 0 then
                local hopPhase = self.moveElapsed
                if hopPhase < 0.08 then
                    hop = 15 * (hopPhase / 0.08) ^ 2
                else
                    hop = 15 * (1 - (hopPhase - 0.08) / 0.08) ^ 2
                end
            end
            local x = (0.32 + (stickerIndex - 1) * 0.12) * 1280 + self.xoffset
            local baseline = 360 + yoffset - hop
            love.graphics.setColor(1, 1, 1, alpha or 1)
            love.graphics.draw(
                stickerImage,
                x,
                baseline,
                0,
                self.xzoom,
                1,
                stickerImage:getWidth() / 2,
                stickerImage:getHeight()
            )
        end

        return displayable
    end)
end

local function playCreditsSegment(from, to)
    if creditsSegmentTimer then
        Timer.cancel(creditsSegmentTimer)
        creditsSegmentTimer = nil
    end
    _playMusic("bgm/credits.ogg", { from = from, to = to, loop = false })
    local source = getPlayingTrack()
    if to then
        creditsSegmentTimer = Timer.after(to - from, function()
            if getPlayingTrack() == source then
                _stopMusic({})
            end
            creditsSegmentTimer = nil
        end)
    end
end

local function pauseUntil(timestamp)
    pause(math.max(0, timestamp - (love.timer.getTime() - creditsStartTime)))
end

local function showCreditImage(index, alias, side)
    local locked = persistent.clearall and "_clearall"
        or persistent.clear and persistent.clear[index] and ""
        or "_locked"
    show("credits_cg" .. index .. locked, nil, {
        alias = alias,
        xposition = side == "left" and 384 or 896,
        zorder = side == "left" and 2 or 3,
    })
end

local function showCreditText(text, alias, side, isHeader)
    show(isHeader and "credits_header" or "credits_text", nil, {
        alias = alias,
        text = text,
        xposition = side == "left" and 320 or 960,
        yoffset = isHeader and -40 or 40,
        zorder = side == "left" and 2 or 3,
    })
end

local function showConsole(command, output)
    if persistent.clearall then
        pause(string.len(command) / 80 + 1)
    else
        show("credits_terminal", nil, { zorder = 100, layer = "front" })
        callback(function()
            creditsTerminal.command = command
            creditsTerminal.output = output
            creditsTerminal.elapsed = 0
            creditsTerminal.typeDuration = string.len(command) / 80
            creditsTerminal.typing = true
            creditsTerminal.outputAdded = false
            creditsTerminal.visible = true
        end)
        pause(string.len(command) / 80 + 1)
        callback(function()
            creditsTerminal.command = ""
            creditsTerminal.typing = false
        end)
    end
end

local function reportImageRemoval(path, filename)
    local command = 'love.filesystem.remove("images/cg/' .. path .. '")'
    local output = filename .. " removed."
    showConsole(command, output)
end

label("credits")
callback(function()
    persistent.autoload = "credits"
    savePersistent()
    config.skipping = false
    config.allow_skipping = false
    quick_menu = false
    resetLayerTransform("master")
    resetLayerTransform("screens")
    creditsStartTime = love.timer.getTime()
end)
scene("black")
playMusic("bgm/end-voice.ogg", { loop = false })
show("credits_noise", nil, { zorder = 9 })
show("credits_vignette", nil, { zorder = 10 })
show("end_glitch1", nil, { zorder = 2 })
show("credits_bar", nil, { alias = "bar", zorder = 9 })
pause(41)
scene("black")
pause(0.5)
callback(function()
    creditsTerminal.history = {}
end)
showConsole('love.audio.play(creditsTrack)', 'Playing credits audio...')
pause(1)
hide("credits_terminal")
callback(function()
    creditsTerminal.visible = false
end)
callback(function()
    playCreditsSegment(0, 50)
    creditsStartTime = love.timer.getTime()
end)
for index, lyric in ipairs(lyricLines) do
    show(lyric[1], nil, { zorder = 60 - index })
end
show("credits_song_fade", nil, { zorder = 51 })
pause(50)
jump("credits2")

label("credits2")
callback(function()
    creditsStartTime = love.timer.getTime()
    sayoriTime = love.math.random() * 4 + 4
    natsukiTime = love.math.random() * 4 + 4
    yuriTime = love.math.random() * 4 + 4
    monikaTime = love.math.random() * 4 + 4
    sayoriPos, natsukiPos, yuriPos, monikaPos = 0, 0, 0, 0
    sayoriOffset, natsukiOffset, yuriOffset, monikaOffset = 0, 0, 0, 0
    sayoriZoom, natsukiZoom, yuriZoom, monikaZoom = 1, 1, 1, 1
    imagenum = 0
    playCreditsSegment(50)
end)
scene("black")
callback(function()
    creditsTerminal.history = {}
end)
pause(0.88)
show("credits_logo", nil, {})
callback(function()
    pause(9.12)
end)
showCreditImage(1, "credits_image_1", "right")
showCreditText("Concept & Game Design", "credits_header_1", "left", true)
showCreditText("Dan Salvato", "credits_text_1", "left", false)
callback(function()
    imagenum = 1
    pauseUntil(16.95)
end)
reportImageRemoval("n_cg1.png", "n_cg1.png")
showCreditImage(2, "credits_image_2", "left")
showCreditText("Character Art", "credits_header_2", "right", true)
showCreditText("Satchely", "credits_text_2", "right", false)
callback(function()
    imagenum = 2
    pauseUntil(26.05)
end)
reportImageRemoval("n_cg2.png", "n_cg2.png")
showCreditImage(3, "credits_image_1", "right")
showCreditText("Background Art", "credits_header_1", "left", true)
showCreditText("Velinquent", "credits_text_1", "left", false)
callback(function()
    imagenum = 3
    pauseUntil(35.15)
end)
reportImageRemoval("y_cg1.png", "y_cg1.png")
showCreditImage(4, "credits_image_2", "left")
showCreditText("Writing", "credits_header_2", "right", true)
showCreditText("Dan Salvato", "credits_text_2", "right", false)
callback(function()
    imagenum = 4
    pauseUntil(44.25)
end)
reportImageRemoval("y_cg2.png", "y_cg2.png")
showCreditImage(5, "credits_image_1", "right")
showCreditText("Music", "credits_header_1", "left", true)
showCreditText("Dan Salvato", "credits_text_1", "left", false)
callback(function()
    imagenum = 5
    pauseUntil(53.35)
end)
reportImageRemoval("n_cg3.png", "n_cg3.png")
showCreditImage(6, "credits_image_2", "left")
showCreditText("Vocals", "credits_header_2", "right", true)
showCreditText("Jillian Ashcraft", "credits_text_2", "right", false)
callback(function()
    imagenum = 6
    pauseUntil(62.45)
end)
reportImageRemoval("y_cg3.png", "y_cg3.png")
showCreditImage(7, "credits_image_1", "right")
showCreditText("Special Thanks", "credits_header_1", "left", true)
showCreditText("Masha Gutin\nKagefumi", "credits_text_1", "left", false)
callback(function()
    imagenum = 7
    pauseUntil(71.55)
end)
reportImageRemoval("s_cg1.png", "s_cg1.png")
showCreditImage(8, "credits_image_2", "left")
showCreditText("Special Thanks", "credits_header_2", "right", true)
showCreditText("David Evelyn\nCorey Shin", "credits_text_2", "right", false)
for index = 1, 4 do
    show("credits_sticker_" .. index, nil, {
        alias = "credits_sticker_" .. index,
        zorder = 5,
    })
end
callback(function()
    imagenum = 8
    pauseUntil(80.60)
end)
reportImageRemoval("s_cg2.png", "s_cg2.png")
callback(function()
    imagenum = 9
    pauseUntil(88.00)
end)
showCreditImage(9, "credits_image_1", "right")
showCreditText("Special Thanks", "credits_header_1", "left", true)
showCreditText("Alecia Bardachino\nMatt Naples", "credits_text_1", "left", false)
callback(function()
    imagenum = 9
    pauseUntil(95.00)
end)
reportImageRemoval("s_cg3.png", "s_cg3.png")
showCreditImage(10, "credits_image_2", "left")
showCreditText("Special Thanks", "credits_header_2", "right", true)
showCreditText("Monika\n" .. tostring(persistent.playername or ""), "credits_text_2", "right", false)
callback(function()
    imagenum = 10
    pauseUntil(104.10)
end)
reportImageRemoval("m_cg1.png", "m_cg1.png")
showConsole('love.filesystem.remove("scripts/screens.lua")', "screens.lua removed.")
showConsole('love.filesystem.remove("scripts/gui.lua")', "gui.lua removed.")
showConsole('love.filesystem.remove("scripts/menu.lua")', "menu.lua removed.")
showConsole('love.filesystem.remove("scripts/script.lua")', "script.lua removed.")
callback(function()
    pauseUntil(115.72)
end)
hide("credits_terminal")
callback(function()
    creditsTerminal.visible = false
end)
show("credits_ts", nil, { zorder = 1 })
show("credits_made_with_love", nil, { zorder = 2 })
pause(9.3)
callback(function()
    playSoundString("page_turn")
end)
show("credits_poem_end", nil, { zorder = 3, alpha = 0 })
callback(function()
    local displayable = getImageDisplayable("credits_poem_end")
    Timer.tween(1, displayable.settings, { alpha = 1 }, "linear")
end)
callback(function()
    pause(1)
end)
jump("postcredits_loop")

label("postcredits_loop")
callback(function()
    persistent.autoload = "postcredits_loop"
    savePersistent()
    config.skipping = false
    config.allow_skipping = false
    quick_menu = false
    if config.keymap then
        config.keymap.game_menu = {}
        config.keymap.hide_windows = {}
    end
end)
scene("black")
show("credits_poem_end", nil, { zorder = 1 })
say(nil, " ")
callback(function()
    showDialogScreen("Error: Script file is missing or corrupt.\nPlease reinstall the game.", function()
        __canQuit = true
        love.event.quit()
    end)
end)
returnDialogue()
