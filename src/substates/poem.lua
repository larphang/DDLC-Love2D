local poemReader = state()

local poemFonts = {
    yuri = { "fonts/gui/y1.ttf", 32 },
    sayori = { "fonts/gui/s1.ttf", 34 },
    natsuki = { "fonts/gui/n1.ttf", 28 },
    monika = { "fonts/gui/m1.TTF", 34 },
}

local function clamp(value, minimum, maximum)
    return math.max(minimum, math.min(maximum, value))
end

local function poemMusicTrack(poem, options)
    if options.track then
        return options.track
    end

    local author = tostring(poem.author or ""):lower()
    if not poemFonts[author] then
        return nil
    end

    return "bgm/5_" .. author .. ".ogg"
end

function poemReader:enter(poem, options)
    assert(type(poem) == "table", "poem reader requires a Poem table")
    self.poem = poem
    self.options = options or {}
    self.dismissed = false
    self.scroll = 0
    self.viewport = { x = 280, y = 0, width = 720, height = 720 }
    self.text = tostring(poem.title or "") .. "\n\n" .. tostring(poem.text or "")
    self.previousStopDialogue = stopDialogue
    stopDialogue = true

    local fontDefinition = poemFonts[tostring(poem.author or ""):lower()]
    if poem.yuri_3 then
        fontDefinition = { "fonts/gui/y3.ttf", 18 }
    end
    if not fontDefinition then
        error("Unsupported poem author: " .. tostring(poem.author))
    end

    self.font = love.graphics.newFont(fontDefinition[1], fontDefinition[2])
    self.paper = love.graphics.newImage(self.options.paper or "images/bg/poem.jpg")
    self.dismissImage = nil

    if not persistent.first_poem then
        persistent.first_poem = true
        savePersistent()
        self.dismissImage = love.graphics.newImage("gui/poem_dismiss.png")
    end

    if not pageTurnSoundSuppressed then
        local pageTurn = love.audio.newSource("audio/sfx/pageflip.ogg", "static")
        pageTurn:play()
        self.pageTurn = pageTurn
    end

    self.musicEnabled = self.options.music ~= false
    self.revertMusic = self.options.revert_music ~= false
    if self.musicEnabled then
        local track = poemMusicTrack(poem, self.options)
        if track then
            _playMusic(track, { fadein = 2, fadeout = 2 })
        else
            print("[Poem] No music track for author: " .. tostring(poem.author))
        end
    end

    local _, lines = self.font:getWrap(self.text, 710)
    self.contentHeight = 40 + (#lines * self.font:getHeight()) + 100
    self.maxScroll = math.max(0, self.contentHeight - self.viewport.height)
end

function poemReader:wheelmoved(_, y)
    if not self.font then
        return
    end
    self.scroll = clamp(self.scroll - y * 60, 0, self.maxScroll)
end

function poemReader:keypressed(key)
    if key == "space" or key == "return" or key == "kpenter" or key == "escape" then
        self:dismiss()
    elseif key == "up" then
        self.scroll = clamp(self.scroll - 40, 0, self.maxScroll)
    elseif key == "down" then
        self.scroll = clamp(self.scroll + 40, 0, self.maxScroll)
    end
end

function poemReader:mousepressed(x, y, button)
    if button ~= 1 then
        return
    end

    local scaleX = love.graphics.getWidth() / 1280
    local scaleY = love.graphics.getHeight() / 720
    local viewport = self.viewport
    local insideViewport = x >= viewport.x * scaleX
        and x <= (viewport.x + viewport.width) * scaleX
        and y >= viewport.y * scaleY
        and y <= (viewport.y + viewport.height) * scaleY

    if not insideViewport then
        self:dismiss()
    end
end

function poemReader:dismiss()
    if self.dismissed then
        return
    end
    self.dismissed = true

    selectSound:clone():play()
    local image = self.options.img
    state.killSubstate()
    stopDialogue = false

    if self.musicEnabled and self.revertMusic then
        _playMusic("t5", { fadein = 2, fadeout = 2 })
    end

    if type(image) == "string" then
        local who, outfit = image:match("^([%w_]+)%s+(.+)$")
        if who then
            executeShow(who, outfit, {})
        else
            executeShow(image, nil, {})
        end
    end

    executeReturn()
end

function poemReader:draw()
    local lastFont = love.graphics.getFont()
    if not self.paper then
        return
    end

    local screenWidth = love.graphics.getWidth()
    local screenHeight = love.graphics.getHeight()
    local scaleX = screenWidth / 1280
    local scaleY = screenHeight / 720

    love.graphics.push()
    love.graphics.scale(scaleX, scaleY)
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(
        self.paper,
        640 - self.paper:getWidth() / 2,
        360 - self.paper:getHeight() / 2
    )

    local viewport = self.viewport
    love.graphics.setScissor(
        viewport.x,
        viewport.y,
        viewport.width,
        viewport.height
    )
    love.graphics.setFont(self.font)
    love.graphics.setColor(0, 0, 0)
    love.graphics.printf(self.text, 280, 40 - self.scroll, 710, "left")
    love.graphics.setScissor()

    if self.maxScroll > 0 then
        local trackHeight = 680
        local thumbHeight = math.max(40, trackHeight * viewport.height / self.contentHeight)
        local thumbY = 20 + (trackHeight - thumbHeight) * self.scroll / self.maxScroll
        love.graphics.setColor(0.7, 0.7, 0.7, 0.75)
        love.graphics.rectangle("fill", 1000, 20, 8, trackHeight)
        love.graphics.setColor(0.35, 0.35, 0.35, 0.9)
        love.graphics.rectangle("fill", 1000, thumbY, 8, thumbHeight)
    end

    if self.dismissImage then
        love.graphics.setColor(1, 1, 1)
        love.graphics.draw(self.dismissImage, 1050, 590)
    end

    love.graphics.setColor(1, 1, 1)
    love.graphics.pop()

    love.graphics.setFont(lastFont)
end

function poemReader:exit()
    stopDialogue = self.previousStopDialogue

    if self.paper then
        self.paper:release()
    end
    if self.dismissImage then
        self.dismissImage:release()
    end
    if self.font then
        self.font:release()
    end
    if self.pageTurn then
        self.pageTurn:release()
    end

    self.paper = nil
    self.dismissImage = nil
    self.font = nil
    self.pageTurn = nil
end

return poemReader
