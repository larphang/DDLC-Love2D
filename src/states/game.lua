local game = state()
local cgs = require "modules.cgs"
local quickMenu
local fullSceneTransitionSnapshotCanvas
local fullSceneTransitionSnapshotReady = false

local function outfitLayerImage(layer)
    if type(layer) == "table" and layer.image then
        return layer.image, layer.x or 0, layer.y or 0
    end
    return layer, 0, 0
end

local function drawBackgroundImage(displayable, alpha)
    local image = cgs.texture(displayable)
    love.graphics.setColor(1, 1, 1, alpha or 1)
    love.graphics.draw(
        image,
        0,
        0,
        0,
        1280 / image:getWidth(),
        720 / image:getHeight()
    )
end

local function updateCharacterCanvas(character)
    if character.canvasOutfit == character.outfit then
        return
    end

    local firstImage = outfitLayerImage(character.outfit[1])
    local width = firstImage:getWidth()
    local height = firstImage:getHeight()

    if not character.spriteCanvas
        or character.spriteCanvas:getWidth() ~= width
        or character.spriteCanvas:getHeight() ~= height then
        character.spriteCanvas = love.graphics.newCanvas(width, height)
    end

    love.graphics.push("all")
    love.graphics.origin()
    love.graphics.setCanvas(character.spriteCanvas)
    love.graphics.clear(0, 0, 0, 0)
    love.graphics.setBlendMode("alpha", "alphamultiply")
    love.graphics.setColor(1, 1, 1, 1)

    for _, layer in ipairs(character.outfit) do
        if layer then
            local image, x, y = outfitLayerImage(layer)
            love.graphics.draw(image, x, y)
        end
    end

    love.graphics.pop()
    character.canvasOutfit = character.outfit
end

local function drawCharacterLayer(layer)
    local layerCharacters = getCharactersOnLayer(layer)
    local characters = {}
    for _, character in pairs(layerCharacters) do
        characters[#characters + 1] = character
    end

    table.sort(characters, function(first, second)
        if first.zorder ~= second.zorder then
            return first.zorder < second.zorder
        end
        return first.order < second.order
    end)

    for _ = 1, #characters do
        local moved = false
        for index, character in ipairs(characters) do
            local behind = character.behind and layerCharacters[character.behind]
            if behind and behind.zorder == character.zorder then
                local behindIndex
                for targetIndex, target in ipairs(characters) do
                    if target == behind then
                        behindIndex = targetIndex
                        break
                    end
                end

                if behindIndex and index > behindIndex then
                    table.remove(characters, index)
                    table.insert(characters, behindIndex, character)
                    moved = true
                    break
                end
            end
        end
        if not moved then
            break
        end
    end

    for _, character in ipairs(characters) do
        updateCharacterCanvas(character)
        love.graphics.setColor(1, 1, 1, character.alpha or 1)
        love.graphics.draw(
            character.spriteCanvas,
            character.x,
            character.y,
            0,
            character.scale,
            character.scale,
            character.offsetX,
            character.offsetY
        )
    end
end

function game:enter(openMenu)
    player = persistent.playername
    quickMenu = require "modules.quickMenu"

    initDialoge()
    poemReaderState = require "substates.poem"
    poemGameState = require "substates.poemgame"

    function startPoemState(poem, options)
        state.substate(poemReaderState, poem, options)
    end

    function startPoemGame(transition)
        state.substate(poemGameState, transition)
    end

    for name in pairs(package.loaded) do
        if type(name) == "string" and name:sub(1, 8) == "scripts." then
            package.loaded[name] = nil
        end
    end

    -- scripts
    require("scripts.builtin") -- built-in labels
    require "scripts.script-poems" -- the poems themselves
    require "scripts.script-poemgame" -- poem minigame
    require "scripts.script-poemresponses" -- poem responses
    require "scripts.script-poemresponses2" -- poem responses (2)
    require "scripts.script-ch0" -- chapter 0
    require "scripts.script-ch1" -- chapter 1
    require "scripts.script-ch2" -- chapter 2
    require "scripts.script-ch3" -- chapter 3
    require "scripts.script-ch4" -- chapter 4
    require "scripts.script-ch5" -- chapter 5
    require "scripts.script-ch10" -- chapter 10
    require "scripts.script-ch20" -- chapter 20
    require "scripts.script-ch21" -- chapter 21
    require "scripts.script-ch22" -- chapter 22
    require "scripts.script-ch23" -- chapter 23
    require "scripts.script-ch30" -- chapter 30
    require "scripts.script-ch40" -- chapter 40
    require "scripts.credits" -- credits
    require "scripts.script-exclusives-sayori" -- Sayori exclusives
    require "scripts.script-exclusives-natsuki" -- Natsuki exclusives
    require "scripts.script-exclusives2-natsuki" -- Natsuki exclusives
    require "scripts.script-exclusives-yuri" -- Yuri exclusives
    require "scripts.script-exclusives2-yuri" -- Yuri exclusives
    require "scripts.script" -- main script
    if openMenu == "load" then
        quickMenu.openLoad(function()
            state.switch(mainMenu, true)
        end)
    elseif openMenu == "settings" then
        quickMenu.openSettings(function()
            state.switch(mainMenu, true)
        end)
    else
        local wasPageTurnSoundSuppressed = pageTurnSoundSuppressed
        pageTurnSoundSuppressed = true
        startLabel("after_load")
        pageTurnSoundSuppressed = wasPageTurnSoundSuppressed
    end
end

function game:update(dt)
    if quickMenu.isModal() then
        quickMenu.update(dt)
    else
        updateDialogue(dt)
        quickMenu.update(dt)
    end

    sayers.s = s_name or sayers.s
    sayers.y = y_name or sayers.y
    sayers.n = n_name or sayers.n
    sayers.m = m_name or sayers.m

    for _, layerCharacters in pairs(getCharacterLayerTables()) do
        for _, character in pairs(layerCharacters) do
            if character.who == "sayori"
                and (character.outfitName == "glitch" or character.outfitName == "end-glitch") then
                character.glitchElapsed = (character.glitchElapsed or 0) + dt
                local outfit
                if character.outfitName == "glitch" then
                    local frame = math.floor(character.glitchElapsed / 0.01666) % 2 + 1
                    outfit = frame == 1 and outfits.sayori.glitch1 or outfits.sayori.glitch2
                else
                    local elapsed = character.glitchElapsed
                    local frame = elapsed < 0.15 and 1
                        or elapsed < 0.30 and 2
                        or elapsed < 0.45 and 1
                        or elapsed < 1.45 and 2
                        or elapsed < 1.60 and 1
                        or elapsed < 1.75 and 2
                        or elapsed < 1.90 and 1
                        or 2
                    outfit = frame == 1
                        and outfits.sayori["end-glitch1"]
                        or outfits.sayori["end-glitch2"]
                end
                if character.outfit ~= outfit then
                    character.outfit = outfit
                    character.canvasOutfit = nil
                end
            else
                character.glitchElapsed = nil
            end
        end
    end

    local updated = {}
    local function tick(displayable)
        if type(displayable) == "table"
            and displayable.tick
            and not updated[displayable] then
            displayable:tick(dt)
            updated[displayable] = true
        end
    end

    tick(bg)
    tick(bgTransition)
    tick(oldBG)
    tick(newBG)
    cgs.update(dt)
    updateImageDisplayables(dt)
end

function game:mousepressed(x, y, button)
    if quickMenu.mousepressed(x, y, button) then
        return
    end
    mousepressedDialogue(x, y, button)
end

function game:wheelmoved(x, y)
    if quickMenu.isModal() then
        quickMenu.wheelmoved(x, y)
    end
end

function game:keypressed(key)
    if quickMenu.isModal() then
        quickMenu.keypressed(key)
        return
    end
    if key == "escape" and isQuickMenuVisible() then
        quickMenu.openPause()
        return
    end
    keypressedDialogue(key)
end

function game:draw()
    if not screenshotCanvas then
        screenshotCanvas = love.graphics.newCanvas(1280, 720)
    end

    love.graphics.push("all")
    love.graphics.origin()

    if captureFullSceneTransition then
        if not fullSceneTransitionSnapshotCanvas then
            fullSceneTransitionSnapshotCanvas = love.graphics.newCanvas(1280, 720)
        end

        love.graphics.setCanvas(fullSceneTransitionSnapshotCanvas)
        love.graphics.clear(0, 0, 0, 1)
        love.graphics.setShader()
        love.graphics.setColor(1, 1, 1, 1)
        if screenshotCanvas then
            love.graphics.draw(screenshotCanvas, 0, 0)
        end
        love.graphics.setCanvas()
        captureFullSceneTransition = false
        fullSceneTransitionSnapshotReady = true
    end

    love.graphics.setCanvas(screenshotCanvas)
    love.graphics.clear(0, 0, 0, 0)
    love.graphics.setColor(1, 1, 1)
    love.graphics.push()
    applyLayerTransform("master")

    if bg and not (oldBG and newBG) and not bgTransition then
        drawBackgroundImage(bg)
    end

    drawImageDisplayables(nil, true)
    drawCharacterLayer("master")
    local otherLayers = {}
    for layer in pairs(getCharacterLayerTables()) do
        if layer ~= "master" and layer ~= "front" then
            otherLayers[#otherLayers + 1] = layer
        end
    end
    table.sort(otherLayers)
    for _, layer in ipairs(otherLayers) do
        drawCharacterLayer(layer)
    end

    cgs.draw()
    drawImageDisplayables()

    if bgTransition and bgTransitionAlpha then
        drawBackgroundImage(bgTransition, bgTransitionAlpha)
    end

    if oldBG and newBG and bgTransitionMask then
        love.graphics.setShader(wipeleftShader)

        wipeleftShader:send("oldBG", oldBG)
        wipeleftShader:send("newBG", newBG)
        wipeleftShader:send("mask", bgTransitionMask)
        wipeleftShader:send("progress", wipeProgress)

        love.graphics.draw(
            newBG,
            0,
            0,
            0,
            1280 / newBG:getWidth(),
            720 / newBG:getHeight()
        )

        love.graphics.setShader()
    end

    love.graphics.pop()
    love.graphics.push()
    applyLayerTransform("screens")
    love.graphics.setColor(1, 1, 1)

    drawDialogue()
    drawConsole()
    drawCharacterLayer("front")
    cgs.draw("front")
    drawImageDisplayables("front")
    drawCallScreen()

    love.graphics.pop()
    love.graphics.setCanvas()
    love.graphics.push("all")
    love.graphics.origin()
    love.graphics.setBlendMode("alpha", "alphamultiply")
    love.graphics.setShader()

    if fullSceneTransition and fullSceneTransitionSnapshotReady then
        if fullSceneTransitionMode == "wipe" then
            love.graphics.setShader(wipeleftShader)
            wipeleftShader:send("oldBG", fullSceneTransitionSnapshotCanvas)
            wipeleftShader:send("newBG", screenshotCanvas)
            wipeleftShader:send("mask", fullSceneTransitionMask)
            wipeleftShader:send("progress", wipeProgress)
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.draw(
                screenshotCanvas,
                0,
                0,
                0,
                love.graphics.getWidth() / 1280,
                love.graphics.getHeight() / 720
            )
            love.graphics.setShader()
        else
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.draw(
                fullSceneTransitionSnapshotCanvas,
                0,
                0,
                0,
                love.graphics.getWidth() / 1280,
                love.graphics.getHeight() / 720
            )
            love.graphics.setColor(1, 1, 1, bgTransitionAlpha)
            love.graphics.draw(
                screenshotCanvas,
                0,
                0,
                0,
                love.graphics.getWidth() / 1280,
                love.graphics.getHeight() / 720
            )
        end
    else
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(
            screenshotCanvas,
            0,
            0,
            0,
            love.graphics.getWidth() / 1280,
            love.graphics.getHeight() / 720
        )
    end

    love.graphics.pop()
    love.graphics.push("all")
    love.graphics.origin()
    applyLayerTransform("screens")
    quickMenu.draw()
    love.graphics.pop()
    love.graphics.pop()
end

return game
