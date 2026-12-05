local splash = state()
local processInfo = require "modules.processInfo"

local splashMessages = {
    "You are my sunshine,\nMy only sunshine",
    "I missed you.",
    "Play with me",
    "It's just a game, mostly.",
    "This game is not suitable for children\nor those who are easily disturbed?",
    "sdfasdklfgsdfgsgoinrfoenlvbd",
    "null",
    "I have granted kids to hell",
    "PM died for this.",
    "It was only partially your fault.",
    "This game is not suitable for children\nor those who are easily dismembered.",
    "Don't forget to backup Monika's character file.",
}

local dizzyX = {
    { 0, 0 },
    { 3, 10 },
    { 6, 5 },
    { 9, -5 },
    { 12, -3 },
    { 15, -10 },
    { 18, 0 },
    { 21, 5 },
    { 24, 0 },
}
local dizzyY = {
    { 0, 0 },
    { 4, 5 },
    { 12, -5 },
    { 16, 0, "in" },
}

local function dizzyOffset(time, frames, duration)
    local elapsed = time % duration
    for index = 1, #frames - 1 do
        local current = frames[index]
        local nextFrame = frames[index + 1]
        if elapsed <= nextFrame[1] then
            local amount = (elapsed - current[1]) / (nextFrame[1] - current[1])
            if nextFrame[3] == "in" then
                amount = Ease.cubicIn(amount, 0, 1, 1)
            else
                amount = Ease.cubicInOut(amount, 0, 1, 1)
            end
            return current[2] + (nextFrame[2] - current[2]) * amount
        end
    end
    return frames[#frames][2]
end

local function setPhase(self, phase)
    self.phase = phase
    self.phaseTimer = 0
end

local function setError(self, message)
    self.errorMessage = tostring(message)
    setPhase(self, "error")
    print("[Splash] " .. self.errorMessage)
end

local function acceptTerms(self)
    persistent.first_run = true
    savePersistent()
    self.termsDialogueActive = false
    setPhase(self, "terms_exit")
end

local function writeFirstRunMarker(self)
    local success, message = love.filesystem.write("firstrun", "1")
    if not success then
        setError(
            self,
            "The game cannot be run because you are trying to run it from a read-only location. "
                .. "Please copy the DDLC application to your desktop or another accessible location and try again. "
                    .. tostring(message)
        )
        return false
    end
    return true
end

local function startTerms(self)
    restore_all_characters()
    quick_menu = false
    initDialoge()
    label("splash_terms_warning")
    say(nil, "This game is not suitable for children or those who are easily disturbed.")
    say(
        nil,
        "Individuals suffering from anxiety or depression may not have a safe experience playing this game. "
            .. "For content warnings, please visit: http://ddlc.moe/warning.html"
    )
    say(
        nil,
        "By playing Doki Doki Literature Club (And this port), you agree that you are playing a worst version of the game and are at least 13 years of age, "
            .. "and you consent to your exposure of highly disturbing content."
    )
    menu({
        {
            text = "I agree.",
            action = function()
                acceptTerms(self)
            end,
        },
    })
    returnDialogue()
    setPhase(self, "terms_intro")
end

local function restoreCharacterFile(self, name)
    local path = "characters/" .. name .. ".chr"
    if love.filesystem.getInfo(path) then
        return true
    end

    local contents, message = love.filesystem.read("assets/data/" .. name .. ".chr")
    if not contents then
        setError(self, "Unable to read the default character file for " .. name .. ": " .. tostring(message))
        return false
    end

    local success, writeMessage = love.filesystem.write(path, contents)
    if not success then
        setError(self, "Unable to restore the character file for " .. name .. ": " .. tostring(writeMessage))
        return false
    end
    return true
end

local function startEarlyKill(self)
    _playMusic("s_kill_early", { loop = false })
    setPhase(self, "early_black")
end

local initializeSpecialPoems

local function startNormalSplash(self)
    persistent.ghost_menu = false
    self.splashMessage = "This game is not suitable for children\nor those who are easily disturbed."
    if persistent.playthrough == 2 and love.math.random(0, 3) == 0 then
        self.splashMessage = splashMessages[love.math.random(1, #splashMessages)]
    end
    _playMusic("t1", { if_changed = true })
    setPhase(self, "normal_splash")
end

local function startPostTerms(self)
    self.killEarly = persistent.playthrough == 0
        and not love.filesystem.getInfo("characters/sayori.chr")
    if not self.killEarly then
        if persistent.playthrough <= 2 and persistent.playthrough ~= 0
            and not restoreCharacterFile(self, "monika") then
            return
        end
        if (persistent.playthrough <= 1 or persistent.playthrough == 4)
            and (not restoreCharacterFile(self, "natsuki")
                or not restoreCharacterFile(self, "yuri")) then
            return
        end
        if persistent.playthrough == 4 and not restoreCharacterFile(self, "sayori") then
            return
        end
    end

    initializeSpecialPoems()
    basedir = love.filesystem.getSource():gsub("\\", "/")
    basedir = basedir:match("(.+)/[^/]+$") or basedir

    if persistent.autoload and persistent.autoload ~= "" then
        state.switch(gameState)
        return
    end

    config.allow_skipping = false
    if persistent.playthrough == 2
        and not persistent.seen_ghost_menu
        and love.math.random(0, 63) == 0 then
        persistent.seen_ghost_menu = true
        persistent.ghost_menu = true
        savePersistent()
        _playMusic("ghostmenu", {})
        setPhase(self, "ghost_black")
        return
    end

    if self.killEarly then
        startEarlyKill(self)
        return
    end

    startNormalSplash(self)
end

local function continueStartup(self)
    if config.version ~= persistent.oldversion then
        restore_relevant_characters()
        persistent.oldversion = config.version
        savePersistent()
    end

    if not persistent.first_run then
        startTerms(self)
        return
    end

    startPostTerms(self)
end

local function finishResetPrompt(self, deleteSaves)
    if deleteSaves then
        delete_all_saves()
        if love.filesystem.getInfo("persistent") then
            local removed, message = love.filesystem.remove("persistent")
            if not removed then
                setError(self, "Unable to delete persistent save data: " .. tostring(message))
                return
            end
        end

        package.loaded["modules.persistent"] = nil
        require "modules.persistent"
        sayers.s = persistent.sname
        sayers.y = persistent.yname
        sayers.m = persistent.mname
        sayers.n = persistent.nname
        sayers.mc = persistent.playername
        chapter = 0
        config.allow_skipping = true
        state.switch(splashScreen)
        return
    end

    restore_relevant_characters()
    if not writeFirstRunMarker(self) then
        return
    end
    continueStartup(self)
end

local function beginStartup(self)
    local marker = ""
    if love.filesystem.getInfo("firstrun") then
        local contents, message = love.filesystem.read("firstrun", 1)
        if not contents then
            setError(self, "Unable to read the first-run marker: " .. tostring(message))
            return
        end
        marker = contents
    end

    if marker == "" then
        if persistent.first_run
            and (config.version == persistent.oldversion
                or persistent.autoload == "postcredits_loop") then
            setPhase(self, "reset_prompt")
            return
        end

        if not writeFirstRunMarker(self) then
            return
        end
    end

    continueStartup(self)
end

initializeSpecialPoems = function()
    if persistent.special_poems ~= nil then
        return
    end

    local choices = {}
    for i = 1, 11 do
        choices[i] = i
    end
    persistent.special_poems = {}
    for i = 0, 2 do
        local choice = love.math.random(1, #choices)
        persistent.special_poems[i] = table.remove(choices, choice)
    end
    savePersistent()
end

local function centerButton(button, y)
    button.width = button.font:getWidth(button.text) * 1.15
    button.height = button.font:getHeight() * 1.15
    button.x = (love.graphics.getWidth() - button.width) / 2
    button.y = y
end

local function drawText(text, y, color, width, x)
    local previousFont = love.graphics.getFont()
    love.graphics.setFont(mainFont)
    love.graphics.setColor(color[1], color[2], color[3], color[4] or 1)
    love.graphics.printf(text, x or 80, y, width or love.graphics.getWidth() - 160, "center")
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setFont(previousFont)
end

local function drawFullScreen(image, alpha)
    love.graphics.setColor(1, 1, 1, alpha or 1)
    love.graphics.draw(
        image,
        0,
        0,
        0,
        love.graphics.getWidth() / image:getWidth(),
        love.graphics.getHeight() / image:getHeight()
    )
    love.graphics.setColor(1, 1, 1, 1)
end

local function activate(button)
    if button and button.hover then
        selectSound:clone():play()
        button.action()
        return true
    end
    return false
end

function splash:enter()
    processInfo.initialize()
    self.logo = love.graphics.newImage("images/bg/splash.png")
    self.tosImage = love.graphics.newImage("images/bg/warning.png")
    self.tos2Image = love.graphics.newImage("images/bg/warning2.png")
    self.phaseTimer = 0
    self.flashTimer = 0
    self.flashAlpha = 0.1
    self.killEarly = false
    self.splashMessage = ""

    self.yesButton = TextButton("Yes, delete my existing data.", function()
        setPhase(self, "reset_deleting")
    end)
    self.noButton = TextButton("No, continue where I left off.", function()
        finishResetPrompt(self, false)
    end)
    beginStartup(self)
end

function splash:update(dt)
    self.phaseTimer = self.phaseTimer + dt

    if self.termsDialogueActive then
        updateDialogue(dt)
    end

    if self.phase == "reset_prompt" then
        centerButton(self.yesButton, love.graphics.getHeight() / 2 + 55)
        centerButton(self.noButton, love.graphics.getHeight() / 2 + 110)
        self.yesButton:update(dt)
        self.noButton:update(dt)
    elseif self.phase == "terms_intro" and self.phaseTimer >= 2.5 then
        if not startLabel("splash_terms_warning") then
            setError(self, "Unable to start the first-run warning dialogue.")
            return
        end
        self.termsDialogueActive = true
        setPhase(self, "terms_dialogue")
    elseif self.phase == "terms_exit" and self.phaseTimer >= 2.5 then
        startPostTerms(self)
    elseif self.phase == "reset_deleting" and self.phaseTimer >= 0.6 then
        finishResetPrompt(self, true)
    elseif self.phase == "ghost_black" and self.phaseTimer >= 1 then
        setPhase(self, "ghost_end")
    elseif self.phase == "ghost_end" and self.phaseTimer >= 3.75 then
        config.allow_skipping = true
        state.switch(mainMenu)
    elseif self.phase == "early_black" and self.phaseTimer >= 1 then
        setPhase(self, "early_end")
    elseif self.phase == "early_end" and self.phaseTimer >= 3.75 then
        self.killImage = love.graphics.newImage("images/cg/s_kill_early.png")
        self.noiseImages = {
            love.graphics.newImage("images/bg/noise1.jpg"),
            love.graphics.newImage("images/bg/noise2.jpg"),
            love.graphics.newImage("images/bg/noise3.jpg"),
            love.graphics.newImage("images/bg/noise4.jpg"),
        }
        self.killTextFont = love.graphics.newFont("fonts/gui/s1.ttf", 34)
        self.killTimer = 0
        self.noiseFrameIndex = 1
        self.noiseFrameTimer = 0
        self.noiseFlipped = false
        setPhase(self, "early_cg")
    elseif self.phase == "early_cg" or self.phase == "early_pause" then
        self.killTimer = self.killTimer + dt
        self.flashTimer = self.flashTimer + dt
        if self.flashTimer >= 0.25 then
            self.flashTimer = self.flashTimer - 0.25
            self.flashAlpha = love.math.random(10, 30) / 100
        end
        self.noiseFrameTimer = self.noiseFrameTimer + dt
        if self.noiseFrameTimer >= 0.1 then
            self.noiseFrameTimer = self.noiseFrameTimer - 0.1
            if self.noiseFrameIndex == #self.noiseImages then
                self.noiseFrameIndex = 1
                self.noiseFlipped = not self.noiseFlipped
            else
                self.noiseFrameIndex = self.noiseFrameIndex + 1
            end
        end
        if self.phase == "early_cg" and self.killTimer >= 660 then
            setPhase(self, "early_pause")
        end
    elseif self.phase == "normal_splash" and self.phaseTimer >= 6.5 then
        config.allow_skipping = true
        state.switch(mainMenu)
    end
end

function splash:mousepressed(x, y, button)
    if button ~= 1 then
        return
    end

    if self.termsDialogueActive then
        mousepressedDialogue(x, y, button)
        return
    end

    if self.phase == "reset_prompt" then
        if activate(self.yesButton) then
            return
        end
        activate(self.noButton)
    elseif self.phase == "early_pause" then
        renpyQuit()
    elseif self.phase == "error" then
        renpyQuit()
    end
end

function splash:keypressed(key)
    if self.termsDialogueActive then
        keypressedDialogue(key)
        if key == "return" or key == "kpenter" or key == "space" then
            mousepressedDialogue(0, 0, 1)
        end
        return
    end

    if self.phase == "reset_prompt" then
        if key == "y" then
            self.yesButton.action()
        elseif key == "n" then
            self.noButton.action()
        end
    elseif self.phase == "early_pause" or self.phase == "error" then
        renpyQuit()
    end
end

function splash:draw()
    local width, height = love.graphics.getWidth(), love.graphics.getHeight()
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.rectangle("fill", 0, 0, width, height)

    if self.phase == "reset_prompt" or self.phase == "reset_deleting" then
        love.graphics.setColor(0, 0, 0, 1)
        love.graphics.rectangle("fill", 0, 0, width, height)
        love.graphics.setColor(1, 1, 1, 1)
        if self.phase == "reset_deleting" then
            drawText("Deleting save data...", height / 2, { 1, 1, 1 })
        else
            drawText(
                "A previous save file has been found.\nWould you like to delete your save data and start over?",
                height / 2 - 95,
                { 1, 1, 1 }
            )
            self.yesButton:draw()
            self.noButton:draw()
        end
    elseif self.phase == "terms_intro"
        or self.phase == "terms_dialogue"
        or self.phase == "terms_exit" then
        if self.phase == "terms_intro" then
            if self.phaseTimer >= 0.5 then
                drawFullScreen(self.tosImage, math.min(self.phaseTimer - 0.5, 1))
            end
        elseif self.phase == "terms_exit" then
            drawFullScreen(self.tos2Image, math.min(self.phaseTimer / 1.5, 1))
        else
            drawFullScreen(self.tosImage)
        end

        if self.termsDialogueActive then
            drawDialogue()
        end
    elseif self.phase == "error" then
        love.graphics.setColor(0, 0, 0, 1)
        love.graphics.rectangle("fill", 0, 0, width, height)
        drawText("Unable to continue", height / 2 - 90, { 1, 0.2, 0.2 })
        drawText(self.errorMessage, height / 2 - 35, { 1, 1, 1 })
        drawText("Press a key or click to close the game.", height / 2 + 90, { 0.8, 0.8, 0.8 })
    elseif self.phase == "ghost_black" then
        love.graphics.setColor(0, 0, 0, 1)
        love.graphics.rectangle("fill", 0, 0, width, height)
    elseif self.phase == "ghost_end" then
        love.graphics.setColor(0, 0, 0, 1)
        love.graphics.rectangle("fill", 0, 0, width, height)
        drawFullScreen(bgs["end"], math.min(self.phaseTimer / 0.75, 1))
    elseif self.phase == "early_black" then
        love.graphics.setColor(0, 0, 0, 1)
        love.graphics.rectangle("fill", 0, 0, width, height)
    elseif self.phase == "early_end" then
        love.graphics.setColor(0, 0, 0, 1)
        love.graphics.rectangle("fill", 0, 0, width, height)
        drawFullScreen(bgs["end"], math.min(self.phaseTimer / 0.75, 1))
    elseif self.phase == "early_cg" or self.phase == "early_pause" then
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.rectangle("fill", 0, 0, width, height)

        local imageWidth, imageHeight = self.killImage:getDimensions()
        local x = (width - imageWidth) * 0.25
            + imageWidth / 2
            + math.floor(dizzyOffset(self.killTimer, dizzyX, 24) + 0.5)
        local y = (height - imageHeight) * -0.05
            + imageHeight / 2
            + math.floor(dizzyOffset(self.killTimer, dizzyY, 16) + 0.5)
        love.graphics.setColor(1, 1, 1, math.min(self.killTimer, 1))
        love.graphics.draw(self.killImage, x, y, 0, 1, 1, imageWidth / 2, imageHeight / 2)

        local noiseImage = self.noiseImages[self.noiseFrameIndex]
        love.graphics.setColor(1, 1, 1, 0.1)
        love.graphics.draw(
            noiseImage,
            self.noiseFlipped and width or 0,
            0,
            0,
            self.noiseFlipped and -width / noiseImage:getWidth() or width / noiseImage:getWidth(),
            height / noiseImage:getHeight()
        )
        love.graphics.setColor(1, 1, 1, self.flashAlpha)
        love.graphics.rectangle("fill", 0, 0, width, height)

        if self.killTimer >= 600 then
            local alpha = math.min((self.killTimer - 600) / 60, 1) * 0.5
            local previousFont = love.graphics.getFont()
            love.graphics.setFont(self.killTextFont)
            love.graphics.setColor(0, 0, 0, alpha)
            love.graphics.printf(
                "Now everyone can be happy.",
                width * 0.6,
                (height - self.killTextFont:getHeight()) / 2,
                width * 0.4,
                "center"
            )
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.setFont(previousFont)
        end
    elseif self.phase == "normal_splash" then
        local time = self.phaseTimer
        if time < 3.5 then
            local alpha = time < 0.5 and 0
                or time < 1 and (time - 0.5) / 0.5
                or time < 3 and 1
                or 1 - (time - 3) / 0.5
            drawFullScreen(self.logo, alpha)
        end
        if time >= 3.5 and time < 6.5 then
            local alpha = time < 4 and (time - 3.5) / 0.5 or time < 6 and 1 or 1 - (time - 6) / 0.5
            local lineCount = 1
            for _ in self.splashMessage:gmatch("\n") do
                lineCount = lineCount + 1
            end
            local y = (height - mainFont:getHeight() * lineCount) / 2
            drawText(self.splashMessage, y, { 0, 0, 0, alpha })
        end
    end

    love.graphics.setColor(1, 1, 1, 1)
end

function splash:exit()
    if self.logo then
        self.logo:release()
    end
    if self.killImage then
        self.killImage:release()
    end
    if self.noiseImages then
        for _, image in ipairs(self.noiseImages) do
            image:release()
        end
    end
    if self.killTextFont then
        self.killTextFont:release()
    end
    if self.tosImage then
        self.tosImage:release()
    end
    if self.tos2Image then
        self.tos2Image:release()
    end
    self.logo = nil
    self.killImage = nil
    self.noiseImages = nil
    self.killTextFont = nil
    self.tosImage = nil
    self.tos2Image = nil
    self.yesButton = nil
    self.noButton = nil
    self.termsDialogueActive = false
    self.errorMessage = nil
end

return splash
