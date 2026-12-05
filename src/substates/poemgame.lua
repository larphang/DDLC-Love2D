local poemGame = state()

local choiceFont
local progressFont

local wordData

local function loadWords()
    if wordData then
        return wordData
    end

    local contents, message = love.filesystem.read("assets/data/poemwords.txt")
    assert(contents, "Unable to load poem words: " .. tostring(message))

    wordData = {}
    for line in contents:gmatch("[^\r\n]+") do
        if line ~= "" and not line:match("^%s*#") then
            local word, sayori, natsuki, yuri = line:match("^([^,]+),([^,]+),([^,]+),([^,]+)$")
            assert(
                word and tonumber(sayori) and tonumber(natsuki) and tonumber(yuri),
                "Invalid poem word record: " .. line
            )
            table.insert(wordData, {
                word = word,
                sPoint = tonumber(sayori),
                nPoint = tonumber(natsuki),
                yPoint = tonumber(yuri),
            })
        end
    end

    assert(#wordData >= 20, "Poem word list must contain at least 20 words")
    return wordData
end

local function initializeChapterValues()
    poemwinner = poemwinner or {}
    s_poemappeal = s_poemappeal or {}
    n_poemappeal = n_poemappeal or {}
    y_poemappeal = y_poemappeal or {}
    s_appeal = tonumber(s_appeal) or 0
    n_appeal = tonumber(n_appeal) or 0
    y_appeal = tonumber(y_appeal) or 0

    local chapterIndex = tonumber(chapter) or 0
    if s_poemappeal[chapterIndex] == nil then
        s_poemappeal[chapterIndex] = 0
    end
    if n_poemappeal[chapterIndex] == nil then
        n_poemappeal[chapterIndex] = 0
    end
    if y_poemappeal[chapterIndex] == nil then
        y_poemappeal[chapterIndex] = 0
    end
end

function poemGame:enter(transition)
    initializeChapterValues()
    self.transition = transition ~= false
    self.chapter = tonumber(chapter) or 0
    self.playthrough = tonumber(persistent.playthrough) or 0
    self.progress = 1
    self.totalWords = 20
    self.selected = nil
    self.mouseSelected = nil
    self.inputMode = nil
    self.lastMouseX, self.lastMouseY = love.mouse.getPosition()
    self.finished = false
    self.intro = self.playthrough == 0 and self.chapter == 0
    self.scores = { sayori = 0, natsuki = 0, yuri = 0 }
    self.availableWords = {}
    for _, word in ipairs(loadWords()) do
        table.insert(self.availableWords, word)
    end
    self.options = {}
    self.hopTimers = {}
    self.stickers = {}
    self.oldStopDialogue = stopDialogue
    stopDialogue = true

    choiceFont = choiceFont or love.graphics.newFont("fonts/gui/Halogen.ttf", 30)
    progressFont = choiceFont

    self.background = love.graphics.newImage(
        self.playthrough == 3 and "images/bg/notebook-glitch.png" or "images/bg/notebook.png"
    )
    self.confirmBackground = love.graphics.newImage("gui/overlay/confirm.png")
    self.confirmFrame = love.graphics.newImage("gui/frame.png")
    self.selectSound = love.audio.newSource("audio/gui/sfx/select.ogg", "static")
    self.selectGlitchSound = love.audio.newSource("audio/gui/sfx/select_glitch.ogg", "static")

    local stickerNames
    if self.playthrough == 3 then
        stickerNames = { { "m_sticker_1.png", 220, "m" } }
    else
        stickerNames = {}
        if self.playthrough == 0 then
            table.insert(stickerNames, { "s_sticker_1.png", 100, "s" })
        end
        table.insert(stickerNames, { "n_sticker_1.png", 220, "n" })
        table.insert(stickerNames, {
            self.playthrough == 2 and self.chapter == 2
                and "y_sticker_cut_1.png" or "y_sticker_1.png",
            340,
            "y",
        })
    end

    for _, sticker in ipairs(stickerNames) do
        local imagePath = "gui/poemgame/" .. sticker[1]
        local hopImagePath = imagePath:gsub("_1%.png$", "_2.png")
        table.insert(self.stickers, {
            image = love.graphics.newImage(imagePath),
            hopImage = love.graphics.newImage(hopImagePath),
            x = sticker[2],
            character = sticker[3],
            hop = 0,
        })
    end

    self.startButton = TextButton("OK", function()
        self.intro = false
    end)
    self.startButton.x = love.graphics.getWidth() / 2 - 30
    self.startButton.y = love.graphics.getHeight() / 2 + 57 * 1.5

    _playMusic(self.playthrough == 3 and "ghostmenu" or "t4", { fadeout = 2 })
    config.allow_skipping = false
    allow_skipping = false
    self:makeOptions()
end

function poemGame:makeOptions()
    self.options = {}
    for index = 1, 10 do
        if self.playthrough == 3 then
            local letters = { "M", "o", "n", "i", "k", "a" }
            for letter = 1, #letters do
                local chance = love.math.random(1, 5)
                if chance == 1 then
                    letters[letter] = " "
                elseif love.math.random(1, 5) == 1 then
                    letters[letter] = string.char(love.math.random(33, 126))
                end
            end
            table.insert(self.options, {
                word = table.concat(letters),
                sPoint = 0,
                nPoint = 0,
                yPoint = 0,
            })
        else
            local wordIndex = love.math.random(1, #self.availableWords)
            table.insert(self.options, table.remove(self.availableWords, wordIndex))
        end
    end
end

function poemGame:selectOption(index)
    local word = self.options[index]
    if not word then
        return
    end
    self.mouseSelected = nil

    self.scores.sayori = self.scores.sayori + word.sPoint
    self.scores.natsuki = self.scores.natsuki + word.nPoint
    self.scores.yuri = self.scores.yuri + word.yPoint

    for _, sticker in ipairs(self.stickers) do
        local points = word[sticker.character .. "Point"]
        local shouldHop = self.playthrough == 0
            and points and points >= 3
            or self.playthrough ~= 0
                and ((sticker.character == "n" and word.nPoint > word.yPoint)
                    or (sticker.character == "y" and word.yPoint >= word.nPoint))
        if shouldHop then
            sticker.hop = 0.72
        end
    end

    local sound = self.playthrough == 3 and self.selectGlitchSound or self.selectSound
    if sound then
        sound:stop()
        sound:play()
    end

    self.progress = self.progress + 1
    if self.progress > self.totalWords then
        self:finish()
    else
        self:makeOptions()
    end
end

function poemGame:finish()
    initializeChapterValues()

    if self.playthrough == 0 and self.chapter == 1 and type(ch1_choice) == "string" then
        local initial = ch1_choice:sub(1, 1):lower()
        if initial == "s" then
            self.scores.sayori = self.scores.sayori + 5
        elseif initial == "n" then
            self.scores.natsuki = self.scores.natsuki + 5
        elseif initial == "y" then
            self.scores.yuri = self.scores.yuri + 5
        end
    end

    if self.playthrough == 0 then
        local order = { "sayori", "natsuki", "yuri" }
        local rank = { sayori = 1, natsuki = 2, yuri = 3 }
        table.sort(order, function(left, right)
            if self.scores[left] == self.scores[right] then
                return rank[left] < rank[right]
            end
            return self.scores[left] > self.scores[right]
        end)
        poemwinner[self.chapter] = order[1]
    else
        poemwinner[self.chapter] = self.scores.natsuki > self.scores.yuri
            and "natsuki" or "yuri"
    end

    local winnerInitial = poemwinner[self.chapter]:sub(1, 1)
    _G[winnerInitial .. "_appeal"] = (_G[winnerInitial .. "_appeal"] or 0) + 1

    if self.scores.sayori < 29 then
        s_poemappeal[self.chapter] = -1
    elseif self.scores.sayori > 45 then
        s_poemappeal[self.chapter] = 1
    end
    if self.scores.natsuki < 29 then
        n_poemappeal[self.chapter] = -1
    elseif self.scores.natsuki > 45 then
        n_poemappeal[self.chapter] = 1
    end
    if self.scores.yuri < 29 then
        y_poemappeal[self.chapter] = -1
    elseif self.scores.yuri > 45 then
        y_poemappeal[self.chapter] = 1
    end

    local winnerAppeal = _G[winnerInitial .. "_poemappeal"]
    winnerAppeal[self.chapter] = 1

    config.allow_skipping = true
    allow_skipping = true
    _stopMusic({ fadeout = 1 })
    self:leave()
end

function poemGame:leave()
    if self.finished then
        return
    end
    self.finished = true
    state.killSubstate()
    executeReturn()
end

function poemGame:update(dt)
    if self.intro then
        self.startButton:update(dt)
        return
    end

    for _, sticker in ipairs(self.stickers) do
        sticker.hop = math.max(0, sticker.hop - dt)
    end

    local mouseX, mouseY = love.mouse.getPosition()
    if mouseX ~= self.lastMouseX or mouseY ~= self.lastMouseY then
        self.inputMode = "mouse"
    end
    self.lastMouseX, self.lastMouseY = mouseX, mouseY

    local scaleX = love.graphics.getWidth() / 1280
    local scaleY = love.graphics.getHeight() / 720
    local previousMouseSelected = self.mouseSelected
    self.mouseSelected = nil
    for index = 1, #self.options do
        local column = index > 5 and 1 or 0
        local row = (index - 1) % 5
        local x = (440 + column * 240) * scaleX
        local y = (160 + row * 92) * scaleY
        if mouseX >= x and mouseX <= x + 220 * scaleX
            and mouseY >= y and mouseY <= y + 50 * scaleY then
            self.mouseSelected = index
            break
        end
    end
    if self.mouseSelected and self.mouseSelected ~= previousMouseSelected then
        hoverSound:clone():play()
    end
end

function poemGame:mousepressed(x, y, button)
    if button ~= 1 then
        return
    end
    self.inputMode = "mouse"

    local scaleX = love.graphics.getWidth() / 1280
    local scaleY = love.graphics.getHeight() / 720
    if self.intro then
        if x >= self.startButton.x and x <= self.startButton.x + 120
            and y >= self.startButton.y - 20 and y <= self.startButton.y + 55 then
            selectSound:clone():play()
            self.intro = false
        end
        return
    end

    for index = 1, #self.options do
        local column = index > 5 and 1 or 0
        local row = (index - 1) % 5
        local left = (440 + column * 240) * scaleX
        local top = (160 + row * 92) * scaleY
        if x >= left and x <= left + 220 * scaleX
            and y >= top and y <= top + 50 * scaleY then
            self:selectOption(index)
            return
        end
    end
end

function poemGame:keypressed(key)
    if self.intro then
        if key == "space" or key == "return" or key == "kpenter" then
            selectSound:clone():play()
            self.intro = false
        end
        return
    end

    self.inputMode = "keyboard"
    if not self.selected then
        self.selected = 1
    end

    local previousSelection = self.selected
    if key == "up" then
        local column = self.selected > 5 and 5 or 0
        local row = (self.selected - 1) % 5
        self.selected = column + ((row + 4) % 5) + 1
    elseif key == "down" then
        local column = self.selected > 5 and 5 or 0
        local row = (self.selected - 1) % 5
        self.selected = column + ((row + 1) % 5) + 1
    elseif key == "left" then
        self.selected = self.selected > 5 and self.selected - 5 or self.selected
    elseif key == "right" then
        self.selected = self.selected <= 5 and self.selected + 5 or self.selected
    elseif key == "return" or key == "kpenter" or key == "space" then
        self:selectOption(self.selected)
    end
    if self.selected ~= previousSelection then
        hoverSound:clone():play()
    end
end

function poemGame:draw()
    if not self.background then
        return
    end

    local scaleX = love.graphics.getWidth() / 1280
    local scaleY = love.graphics.getHeight() / 720
    love.graphics.push()
    love.graphics.scale(scaleX, scaleY)
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(self.background, 0, 0, 0, 1280 / self.background:getWidth(), 720 / self.background:getHeight())

    for _, sticker in ipairs(self.stickers) do
        local image = sticker.hop > 0 and sticker.hopImage or sticker.image
        local hop = 0
        if sticker.hop > 0 then
            local elapsed = 0.72 - sticker.hop
            local segmentProgress = elapsed % 0.36
            if segmentProgress < 0.18 then
                hop = 80 * (segmentProgress / 0.18) ^ 2
            else
                hop = 80 * (1 - ((segmentProgress - 0.18) / 0.18) ^ 2)
            end
        end
        love.graphics.draw(image, sticker.x - image:getWidth() / 2, 648 - image:getHeight() / 2 - hop - 70)
    end

    love.graphics.setFont(progressFont)
    love.graphics.setColor(0, 0, 0)
    local progress = tostring(self.progress)
    if self.playthrough == 2 and self.chapter == 2 then
        progress = string.rep("1", self.progress)
    end
    love.graphics.print(progress .. "/" .. self.totalWords, 810, 70)

    love.graphics.setFont(choiceFont)
    for index, word in ipairs(self.options) do
        local column = index > 5 and 1 or 0
        local row = (index - 1) % 5
        local x = 440 + column * 240
        local y = 160 + row * 92
        local highlighted
        if self.inputMode == "mouse" then
            highlighted = index == self.mouseSelected
        elseif self.inputMode == "keyboard" then
            highlighted = index == self.selected
        else
            highlighted = index == self.mouseSelected
        end
        if highlighted then
            for outline = 3, 1, -1 do
                love.graphics.setColor(1, 0.75 + outline * 0.02, 1, 0.8)
                love.graphics.print(word.word, x - 3 - (outline - 1), y)
            end
        end
        love.graphics.setColor(0, 0, 0)
        love.graphics.print(word.word, x, y)
    end

    if self.intro then
        love.graphics.setColor(1, 1, 1)
        love.graphics.draw(self.confirmBackground, 0, 0)
        love.graphics.draw(
            self.confirmFrame,
            love.graphics.getWidth() / (2 * scaleX) - self.confirmFrame:getWidth() * 1.1 / 2,
            love.graphics.getHeight() / (2 * scaleY) - self.confirmFrame:getHeight() / 2,
            0,
            1.1,
            1.065
        )
        love.graphics.setFont(mainFont)
        love.graphics.setColor(0, 0, 0)
        love.graphics.printf(
            "It's time to write a poem!\n\nPick words you think your favorite club member\nwill like. Something good might happen with\nwhoever likes your poem the most!",
            350,
            290,
            580,
            "center"
        )
        love.graphics.setColor(1, 1, 1)
        self.startButton:draw()
    end

    love.graphics.setColor(1, 1, 1)
    love.graphics.pop()
end

function poemGame:exit()
    stopDialogue = self.oldStopDialogue

    if self.background then
        self.background:release()
    end
    if self.confirmBackground then
        self.confirmBackground:release()
    end
    if self.confirmFrame then
        self.confirmFrame:release()
    end
    if self.selectSound then
        self.selectSound:release()
    end
    if self.selectGlitchSound then
        self.selectGlitchSound:release()
    end
    for _, sticker in ipairs(self.stickers) do
        sticker.image:release()
        sticker.hopImage:release()
    end

    self.background = nil
    self.confirmBackground = nil
    self.confirmFrame = nil
    self.selectSound = nil
    self.selectGlitchSound = nil
    self.stickers = {}
    config.allow_skipping = true
    allow_skipping = true
end

return poemGame
