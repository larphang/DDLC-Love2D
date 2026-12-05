local quickMenu = {}

local quickIdle = love.graphics.newImage("gui/button/quick_idle_background.png")
local quickHover = love.graphics.newImage("gui/button/quick_hover_background.png")
local slotIdle = love.graphics.newImage("gui/button/slot_idle_background.png")
local slotHover = love.graphics.newImage("gui/button/slot_hover_background.png")
local menuBackground = love.graphics.newImage("gui/menu_bg.png")
local menuOverlay = love.graphics.newImage("gui/overlay/game_menu.png")
local scrollbarIdleBar = love.graphics.newImage("gui/scrollbar/vertical_idle_bar.png")
local scrollbarHoverBar = love.graphics.newImage("gui/scrollbar/vertical_hover_bar.png")
local scrollbarIdleThumb = love.graphics.newImage("gui/scrollbar/vertical_idle_thumb.png")
local scrollbarHoverThumb = love.graphics.newImage("gui/scrollbar/vertical_hover_thumb.png")
local sliderIdleBar = love.graphics.newImage("gui/slider/horizontal_idle_bar.png")
local sliderHoverBar = love.graphics.newImage("gui/slider/horizontal_hover_bar.png")
local sliderIdleThumb = love.graphics.newImage("gui/slider/horizontal_idle_thumb.png")
local sliderHoverThumb = love.graphics.newImage("gui/slider/horizontal_hover_thumb.png")
local checkForeground = love.graphics.newImage("gui/button/check_foreground.png")
local checkSelectedForeground = love.graphics.newImage("gui/button/check_selected_foreground.png")
local normalFont = love.graphics.newFont("fonts/gui/Aller_Rg.ttf", 20)
local smallFont = love.graphics.newFont("fonts/gui/Aller_Rg.ttf", 14)
local titleFont = love.graphics.newFont("fonts/gui/RifficFree-Bold.ttf", 38)
local navigationFont = love.graphics.newFont("fonts/gui/RifficFree-Bold.ttf", 24)

local menuScreen
local slotMode
local page = 1
local selectedSlot = 1
local confirmDeleteSlot
local onMenuClose
local statusMessage
local statusRemaining = 0
local historyScroll = 0
local historyScrollDragging = false
local historyDragOffset = 0
local activeSettingsSlider
local settingsSliders = {
    { id = "dialogueSpeed", label = "Text Speed", x = 370, labelY = 300, barY = 330 },
    { id = "autoForwardTime", label = "Auto-Forward Time", x = 370, labelY = 365, barY = 395 },
    { id = "musicVolume", label = "Music Volume", x = 820, labelY = 300, barY = 330 },
    { id = "soundVolume", label = "Sound Volume", x = 820, labelY = 365, barY = 395 },
}
local thumbnails = {}
local slotDataCache = {}
local slotCount = 6
local pageCount = 9
local titleLoadMenu = false
local backgroundElapsed = 0
local historyViewportX = 220
local historyViewportY = 118
local historyViewportWidth = 900
local historyViewportHeight = 490
local hoveredControl
local hoveredControlMenu
local hoveredControlThisFrame = false

local function playSelectSound()
    selectSound:clone():play()
end

local function setHoveredControl(control)
    if not control then
        return
    end

    control = tostring(menuScreen) .. ":" .. control
    hoveredControlThisFrame = true
    if hoveredControl ~= control then
        hoverSound:clone():play()
        hoveredControl = control
    end
end

local quickButtons = {
    { label = "History", action = "history" },
    { label = "Skip", action = "skip" },
    { label = "Auto", action = "auto" },
    { label = "Save", action = "save" },
    { label = "Load", action = "load" },
    { label = "Settings", action = "settings" },
}
local quickButtonSpacing = 4

local function quickButtonWidth(label)
    return smallFont:getWidth(label) + 16
end

local function quickBarWidth()
    local width = (#quickButtons - 1) * quickButtonSpacing
    for _, button in ipairs(quickButtons) do
        width = width + quickButtonWidth(button.label)
    end
    return width
end

local function slotPath(slot)
    return string.format("saves/page%d_slot%d", page, slot)
end

local function setStatus(message)
    statusMessage = message
    statusRemaining = 3
end

local function closeMenu()
    menuScreen = nil
    confirmDeleteSlot = nil
    historyScrollDragging = false
    activeSettingsSlider = nil
    local callback = onMenuClose
    onMenuClose = nil
    titleLoadMenu = false
    if callback then
        callback()
    end
end

local function scaledMousePosition()
    return
        love.mouse.getX() * 1280 / love.graphics.getWidth(),
        love.mouse.getY() * 720 / love.graphics.getHeight()
end

local function inside(x, y, width, height, mouseX, mouseY)
    return mouseX >= x and mouseX <= x + width
        and mouseY >= y and mouseY <= y + height
end

local function getHistoryRows()
    local history = getDialogueHistory()
    local rows = {}
    local contentHeight = 0
    local lineHeight = normalFont:getHeight()

    for _, entry in ipairs(history) do
        local text = entry.what or entry.text or ""
        local speaker = entry.speaker or entry.who or ""
        local _, textLines = normalFont:getWrap(text, 650)
        local _, speakerLines = normalFont:getWrap(speaker, 150)
        local rowHeight = math.max(#textLines, #speakerLines, 1) * lineHeight + 16
        rows[#rows + 1] = {
            entry = entry,
            text = text,
            speaker = speaker,
            y = contentHeight,
            height = rowHeight,
        }
        contentHeight = contentHeight + rowHeight
    end

    return rows, contentHeight
end

local function getHistoryMaximumScroll()
    local _, contentHeight = getHistoryRows()
    return math.max(0, contentHeight - historyViewportHeight)
end

local function clampHistoryScroll()
    historyScroll = math.max(0, math.min(getHistoryMaximumScroll(), historyScroll))
end

local function scrollHistoryToBottom()
    historyScroll = getHistoryMaximumScroll()
end

local function getHistoryScrollbarMetrics()
    local _, contentHeight = getHistoryRows()
    local maximumScroll = math.max(0, contentHeight - historyViewportHeight)
    if maximumScroll <= 0 then
        return nil
    end

    local thumbHeight = math.max(40, historyViewportHeight * historyViewportHeight / contentHeight)
    thumbHeight = math.min(historyViewportHeight, thumbHeight)
    local travel = historyViewportHeight - thumbHeight
    local thumbY = historyViewportY
    if maximumScroll > 0 then
        thumbY = thumbY + travel * historyScroll / maximumScroll
    end
    return {
        x = 1130,
        y = historyViewportY,
        width = 12,
        height = historyViewportHeight,
        thumbY = thumbY,
        thumbHeight = thumbHeight,
        travel = travel,
        maximumScroll = maximumScroll,
    }
end

local function releaseThumbnails()
    for _, image in pairs(thumbnails) do
        if image then
            image:release()
        end
    end
    thumbnails = {}
    slotDataCache = {}
end

local function getThumbnail(path)
    local thumbnailPath = path .. ".png"
    if thumbnails[thumbnailPath] == nil then
        if love.filesystem.getInfo(thumbnailPath) then
            local contents, message = love.filesystem.read(thumbnailPath)
            if not contents then
                print("[Quick Menu] Unable to read save screenshot " .. thumbnailPath .. ": " .. tostring(message))
                thumbnails[thumbnailPath] = false
            else
                local fileData = love.filesystem.newFileData(contents, thumbnailPath)
                thumbnails[thumbnailPath] = love.graphics.newImage(fileData)
                fileData:release()
            end
        else
            thumbnails[thumbnailPath] = false
        end
    end
    return thumbnails[thumbnailPath] or nil
end

local function getSlotData(slot)
    local path = slotPath(slot)
    if slotDataCache[path] ~= nil then
        return slotDataCache[path] or nil
    end

    local info = love.filesystem.getInfo(path)
    if not info then
        slotDataCache[path] = false
        return nil
    end

    local metadata = love.filesystem.read(path .. ".meta") or ""
    local timestamp = info.modtime and os.date("%A, %B %d %Y, %H:%M", info.modtime)
        or "Saved game"
    slotDataCache[path] = {
        path = path,
        metadata = metadata,
        timestamp = timestamp,
        thumbnail = getThumbnail(path),
    }
    return slotDataCache[path]
end

local function drawQuickButton(label, x, y, width, height, hovered, selected)
    if hovered then
        setHoveredControl("button:" .. label)
    end
    local background = (hovered or selected) and quickHover or quickIdle
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(
        background,
        x,
        y,
        0,
        width / background:getWidth(),
        height / background:getHeight()
    )
    love.graphics.setFont(smallFont)
    if selected then
        love.graphics.setColor(1, 1, 1, 1)
    elseif hovered then
        love.graphics.setColor(1, 204 / 255, 204 / 255, 1)
    else
        love.graphics.setColor(82 / 255, 34 / 255, 34 / 255, 1)
    end
    love.graphics.printf(label, x, y + (height - smallFont:getHeight()) / 2, width, "center")
end

local function drawGameMenuBackground()
    love.graphics.setColor(1, 1, 1, 1)
    local offset = -(backgroundElapsed / 3) * 100
    love.graphics.draw(menuBackground, offset, offset)
    love.graphics.draw(menuOverlay, 0, 0)
end

local function drawTitle(title)
    love.graphics.setFont(titleFont)
    for offsetX = -3, 3 do
        for offsetY = -3, 3 do
            if offsetX ~= 0 or offsetY ~= 0 then
                love.graphics.setColor(190 / 255, 93 / 255, 158 / 255, 1)
                love.graphics.print(title, 50 + offsetX, 36 + offsetY, 0, 1.15, 1.15)
            end
        end
    end
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.print(title, 50, 36, 0, 1.15, 1.15)
end

local function drawStatus()
    if not statusMessage then
        return
    end
    love.graphics.setFont(normalFont)
    love.graphics.setColor(82 / 255, 34 / 255, 34 / 255, 1)
    love.graphics.printf(statusMessage, 320, 657, 900, "center")
end

local function drawPageButton(number, x, y, mouseX, mouseY)
    local selected = number == page
    local hovered = inside(x, y, 36, 36, mouseX, mouseY)
    if hovered then
        setHoveredControl("page:" .. number)
    end
    love.graphics.setFont(normalFont)
    if selected then
        love.graphics.setColor(203 / 255, 53 / 255, 136 / 255, 1)
    elseif hovered then
        love.graphics.setColor(181 / 255, 85 / 255, 136 / 255, 1)
    else
        love.graphics.setColor(170 / 255, 170 / 255, 170 / 255, 1)
    end
    love.graphics.printf(tostring(number), x, y, 36, "center")
end

local function drawSlot(slot, mouseX, mouseY)
    local column = (slot - 1) % 3
    local row = math.floor((slot - 1) / 3)
    local x = 390 + column * 296
    local y = 195 + row * 216
    local width = 276
    local height = 206
    local hovered = inside(x, y, width, height, mouseX, mouseY)
    if hovered then
        setHoveredControl("slot:" .. slot)
    end
    local data = getSlotData(slot)

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(hovered and slotHover or slotIdle, x, y)

    if data and data.thumbnail then
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(data.thumbnail, x + 10, y + 10, 0, 256 / data.thumbnail:getWidth(), 144 / data.thumbnail:getHeight())
    else
        love.graphics.setColor(1, 0.88, 0.94, 1)
        love.graphics.rectangle("fill", x + 10, y + 10, 256, 144)
    end

    love.graphics.setColor(70 / 255, 70 / 255, 70 / 255, 1)
    love.graphics.setFont(smallFont)
    if data then
        love.graphics.printf(data.timestamp, x + 8, y + 157, 260, "center")
    else
        love.graphics.printf("empty slot", x + 8, y + 151, 260, "center")
    end
end

local function drawNavigationButton(label, x, y, width, mouseX, mouseY)
    local hovered = inside(x, y, width, 38, mouseX, mouseY)
    if hovered then
        setHoveredControl("navigation:" .. label)
    end
    love.graphics.setFont(navigationFont)
    local outline = hovered and { 1, 170 / 255, 204 / 255, 1 }
        or { 190 / 255, 93 / 255, 158 / 255, 1 }
    for offsetX = -3, 3 do
        for offsetY = -3, 3 do
            if offsetX ~= 0 or offsetY ~= 0 then
                love.graphics.setColor(outline)
                love.graphics.print(label, x + offsetX, y + offsetY, 0, 1.15, 1.15)
            end
        end
    end
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.print(label, x, y, 0, 1.15, 1.15)
end

local function drawOutlinedText(text, x, y, font, hovered)
    love.graphics.setFont(font)
    local outline = hovered and { 1, 170 / 255, 204 / 255, 1 }
        or { 190 / 255, 93 / 255, 158 / 255, 1 }
    for offsetX = -3, 3 do
        for offsetY = -3, 3 do
            if offsetX ~= 0 or offsetY ~= 0 then
                love.graphics.setColor(outline)
                love.graphics.print(text, x + offsetX, y + offsetY, 0, 1.15, 1.15)
            end
        end
    end
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.print(text, x, y, 0, 1.15, 1.15)
end

local function drawTitleNavigation(mouseX, mouseY)
    local items = {
        { label = "New Game", action = "new" },
        { label = "Load Game", action = "load" },
        { label = "Settings", action = "settings" },
        { label = "Help", action = "help" },
        { label = "Quit", action = "quit" },
    }
    for index, item in ipairs(items) do
        item.y = 400 + (index - 1) * 40
        drawNavigationButton(item.label, 75, item.y, 190, mouseX, mouseY)
    end
    drawNavigationButton("Return", 75, 652, 170, mouseX, mouseY)
end

local function drawGameNavigation(mouseX, mouseY)
    local items = {
        "History",
        "Save Game",
        "Load Game",
        "Main Menu",
        "Settings",
        "Help",
        "Quit",
    }
    for index, label in ipairs(items) do
        drawNavigationButton(label, 86, 345 + (index - 1) * 42, 190, mouseX, mouseY)
    end
    drawNavigationButton("Return", 86, 652, 170, mouseX, mouseY)
end

local function drawMenuNavigation(mouseX, mouseY)
    if titleLoadMenu then
        drawTitleNavigation(mouseX, mouseY)
    else
        drawGameNavigation(mouseX, mouseY)
    end
end

local function drawSlots(mouseX, mouseY)
    drawGameMenuBackground()
    drawTitle(slotMode == "save" and "Save" or "Load")
    love.graphics.setFont(normalFont)
    love.graphics.setColor(82 / 255, 34 / 255, 34 / 255, 1)
    love.graphics.printf("Page " .. page, 540, 132, 600, "center")

    for slot = 1, slotCount do
        drawSlot(slot, mouseX, mouseY)
    end

    local pagesX = 662
    for number = 1, pageCount do
        local x = pagesX + (number - 1) * 46
        drawPageButton(number, x, 681, mouseX, mouseY)
    end

    if titleLoadMenu then
        drawTitleNavigation(mouseX, mouseY)
    else
        drawMenuNavigation(mouseX, mouseY)
    end
    drawStatus()

    if confirmDeleteSlot then
        love.graphics.setColor(0, 0, 0, 0.55)
        love.graphics.rectangle("fill", 0, 0, 1280, 720)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.rectangle("fill", 400, 270, 480, 170)
        love.graphics.setColor(181 / 255, 85 / 255, 136 / 255, 1)
        love.graphics.setLineWidth(3)
        love.graphics.rectangle("line", 400, 270, 480, 170)
        love.graphics.setFont(normalFont)
        love.graphics.setColor(82 / 255, 34 / 255, 34 / 255, 1)
        love.graphics.printf("Delete this save?", 420, 295, 440, "center")
        drawQuickButton("Delete", 480, 365, 130, 38, inside(480, 365, 130, 38, mouseX, mouseY), false)
        drawQuickButton("Cancel", 670, 365, 130, 38, inside(670, 365, 130, 38, mouseX, mouseY), false)
    end
end

local function drawHistory(mouseX, mouseY)
    drawGameMenuBackground()
    drawTitle("History")
    local rows, contentHeight = getHistoryRows()
    local maximumScroll = math.max(0, contentHeight - historyViewportHeight)
    historyScroll = math.max(0, math.min(maximumScroll, historyScroll))
    love.graphics.setFont(normalFont)
    love.graphics.setScissor(historyViewportX, historyViewportY, historyViewportWidth, historyViewportHeight)
    for _, row in ipairs(rows) do
        local y = historyViewportY + 8 + row.y - historyScroll
        if y + row.height >= historyViewportY and y <= historyViewportY + historyViewportHeight then
            love.graphics.setColor(181 / 255, 85 / 255, 136 / 255, 1)
            love.graphics.printf(row.speaker, 260, y, 150, "right")
            love.graphics.setColor(45 / 255, 35 / 255, 40 / 255, 1)
            love.graphics.printf(row.text, 430, y, 650, "left")
        end
    end
    love.graphics.setScissor()

    local scrollbar = getHistoryScrollbarMetrics()
    if scrollbar then
        local pointerOnBar = inside(scrollbar.x - 8, scrollbar.y, scrollbar.width + 16, scrollbar.height, mouseX, mouseY)
        local thumbHovered = pointerOnBar or historyScrollDragging
        local bar = pointerOnBar and scrollbarHoverBar or scrollbarIdleBar
        local thumb = thumbHovered and scrollbarHoverThumb or scrollbarIdleThumb
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(
            bar,
            scrollbar.x,
            scrollbar.y,
            0,
            scrollbar.width / bar:getWidth(),
            scrollbar.height / bar:getHeight()
        )
        love.graphics.draw(
            thumb,
            scrollbar.x,
            scrollbar.thumbY,
            0,
            scrollbar.width / thumb:getWidth(),
            scrollbar.thumbHeight / thumb:getHeight()
        )
    end
    drawMenuNavigation(mouseX, mouseY)
end

local function drawSettings(mouseX, mouseY)
    drawGameMenuBackground()
    drawTitle("Settings")

    drawOutlinedText("Display", 370, 140, navigationFont, false)
    love.graphics.setFont(normalFont)
    love.graphics.setColor(82 / 255, 34 / 255, 34 / 255, 1)
    love.graphics.print("x Window", 370, 174)

    for _, slider in ipairs(settingsSliders) do
        local hovered = inside(slider.x, slider.barY - 8, 350, 46, mouseX, mouseY)
        if hovered then
            setHoveredControl("slider:" .. slider.id)
        end
        drawOutlinedText(slider.label, slider.x, slider.labelY, navigationFont, hovered)

        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(hovered and sliderHoverBar or sliderIdleBar, slider.x, slider.barY)
        local value = tonumber(settings[slider.id]) or 0
        local minimum, maximum = 0, 1
        if slider.id == "dialogueSpeed" then
            minimum, maximum = 0.25, 2
        elseif slider.id == "autoForwardTime" then
            minimum, maximum = 0.5, 10
        end
        local ratio = math.max(0, math.min(1, (value - minimum) / (maximum - minimum)))
        local thumbWidth = sliderIdleThumb:getWidth()
        local thumbX = slider.x + thumbWidth / 2
            + ratio * (350 - thumbWidth)
        local thumb = hovered and sliderHoverThumb or sliderIdleThumb
        love.graphics.draw(
            thumb,
            thumbX - thumb:getWidth() / 2,
            slider.barY + (30 - thumb:getHeight()) / 2
        )
    end

    love.graphics.setColor(1, 1, 1, 1)
    local muteImage = settings.muteAll and checkSelectedForeground or checkForeground
    if inside(820, 425, 160, 38, mouseX, mouseY) then
        setHoveredControl("mute")
    end
    love.graphics.draw(muteImage, 820, 435)
    love.graphics.setFont(normalFont)
    love.graphics.setColor(170 / 255, 170 / 255, 170 / 255, 1)
    love.graphics.print("Mute All", 850, 433)
    drawMenuNavigation(mouseX, mouseY)
end

local function drawPause(mouseX, mouseY)
    drawGameMenuBackground()
    drawTitle("Game Menu")
    drawGameNavigation(mouseX, mouseY)
end

local function writeSlot(slot)
    local path = slotPath(slot)
    if persistent.playthrough == 3 then
        setStatus("There's no point in saving anymore.")
        return
    end

    if not saveDialogue(path) then
        return
    end

    local title = tostring(getCurrentDialogueText() or ""):gsub("[%c]", " ")
    local metadataSuccess, metadataMessage = love.filesystem.write(path .. ".meta", title)
    if not metadataSuccess then
        print("[Quick Menu] Unable to write save metadata: " .. tostring(metadataMessage))
        return
    end

    if screenshotCanvas then
        local imageData = screenshotCanvas:newImageData()
        local imageFile = imageData:encode("png")
        local screenshotSuccess, screenshotMessage = love.filesystem.write(path .. ".png", imageFile)
        imageData:release()
        if not screenshotSuccess then
            print("[Quick Menu] Unable to write save screenshot: " .. tostring(screenshotMessage))
            return
        end
    end

    releaseThumbnails()
    selectedSlot = slot
end

local function removeFile(path)
    if not love.filesystem.getInfo(path) then
        return true
    end
    local success, message = love.filesystem.remove(path)
    if not success then
        print("[Quick Menu] Unable to delete " .. path .. ": " .. tostring(message))
    end
    return success
end

local function deleteSlot(slot)
    local path = slotPath(slot)
    local success = removeFile(path)
    success = removeFile(path .. ".meta") and success
    success = removeFile(path .. ".png") and success
    releaseThumbnails()
    confirmDeleteSlot = nil
end

local function activateSlot(slot)
    selectedSlot = slot
    if slotMode == "save" then
        writeSlot(slot)
        return
    end

    local path = slotPath(slot)
    if not love.filesystem.getInfo(path) then
        return
    end
    if loadDialogue(path) then
        menuScreen = nil
        confirmDeleteSlot = nil
        onMenuClose = nil
        titleLoadMenu = false
        releaseThumbnails()
    end
end

local function activateQuickButton(action)
    if action == "history" then
        scrollHistoryToBottom()
        menuScreen = "history"
    elseif action == "skip" then
        if toggleDialogueSkip() then
        elseif config.allow_skipping then
        else
        end
    elseif action == "auto" then
    elseif action == "save" or action == "load" then
        slotMode = action
        page = 1
        selectedSlot = 1
        confirmDeleteSlot = nil
        onMenuClose = nil
        titleLoadMenu = false
        menuScreen = "slots"
    elseif action == "settings" then
        menuScreen = "settings"
    end
end

local function activateTitleNavigation(action)
    if action == "new" then
        local title = mainMenu
        closeMenu()
        if title and title.textButtons and title.textButtons[1] then
            title.textButtons[1].action()
        end
    elseif action == "load" then
        slotMode = "load"
        page = 1
        selectedSlot = 1
        confirmDeleteSlot = nil
        titleLoadMenu = true
        menuScreen = "slots"
    elseif action == "settings" then
        menuScreen = "settings"
    elseif action == "help" then
        local success, message = love.system.openURL("file://" .. love.filesystem.getSaveDirectory() .. "/READ_ME.html")
        if not success then
            print("[Quick Menu] Unable to open help: " .. tostring(message))
        end
    elseif action == "quit" then
        love.event.quit()
    end
end

local function openFileSlots(mode)
    slotMode = mode
    page = 1
    selectedSlot = 1
    confirmDeleteSlot = nil
    onMenuClose = nil
    titleLoadMenu = false
    menuScreen = "slots"
end

local function applyAudioSettings()
    local musicVolume = settings.muteAll and 0 or (tonumber(settings.musicVolume) or 1)
    bgmVolume = musicVolume
    if setSoundVolume then
        setSoundVolume(settings.muteAll and 0 or (tonumber(settings.soundVolume) or 1))
    end

    local sources = {}
    local currentTrack = getPlayingTrack and getPlayingTrack()
    if currentTrack then
        sources[currentTrack] = true
    end
    if bgm then
        sources[bgm] = true
    end
    local playingBGM = love.audio.playing and love.audio.playing.bgm
    if playingBGM and playingBGM.source then
        sources[playingBGM.source] = true
    end
    for source in pairs(sources) do
        source:setVolume(musicVolume)
    end
end

local function setSliderValue(slider, mouseX)
    local thumbWidth = sliderIdleThumb:getWidth()
    local ratio = (mouseX - slider.x - thumbWidth / 2) / (350 - thumbWidth)
    ratio = math.max(0, math.min(1, ratio))
    if slider.id == "dialogueSpeed" then
        settings.dialogueSpeed = 0.25 + ratio * 1.75
    elseif slider.id == "autoForwardTime" then
        settings.autoForwardTime = 0.5 + ratio * 9.5
    else
        settings[slider.id] = ratio
        applyAudioSettings()
    end
end

local function activateGameNavigation(action)
    if action == "history" then
        scrollHistoryToBottom()
        menuScreen = "history"
    elseif action == "save" or action == "load" then
        openFileSlots(action)
    elseif action == "main" then
        closeMenu()
        state.switch(mainMenu, true)
    elseif action == "settings" then
        menuScreen = "settings"
    elseif action == "help" then
        setStatus("Help is not available yet.")
    elseif action == "quit" then
        love.event.quit()
    end
end

local function handleNavigationClick(mouseX, mouseY)
    if titleLoadMenu then
        if inside(75, 652, 170, 38, mouseX, mouseY) then
            playSelectSound()
            closeMenu()
            return true
        end
        local actions = { "new", "load", "settings", "help", "quit" }
        for index, action in ipairs(actions) do
            local y = 400 + (index - 1) * 40
            if inside(75, y, 190, 38, mouseX, mouseY) then
                playSelectSound()
                activateTitleNavigation(action)
                return true
            end
        end
        return false
    end

    if inside(86, 652, 170, 38, mouseX, mouseY) then
        playSelectSound()
        closeMenu()
        return true
    end

    local actions = { "history", "save", "load", "main", "settings", "help", "quit" }
    for index, action in ipairs(actions) do
        local y = 345 + (index - 1) * 42
        if inside(86, y, 190, 38, mouseX, mouseY) then
            playSelectSound()
            activateGameNavigation(action)
            return true
        end
    end
    return false
end

function quickMenu.isModal()
    return menuScreen ~= nil
end

function quickMenu.openPause()
    onMenuClose = nil
    titleLoadMenu = false
    menuScreen = "pause"
end

function quickMenu.openLoad(returnCallback)
    slotMode = "load"
    page = 1
    selectedSlot = 1
    confirmDeleteSlot = nil
    titleLoadMenu = returnCallback ~= nil
    onMenuClose = returnCallback
    menuScreen = "slots"
end

function quickMenu.openSettings(returnCallback)
    confirmDeleteSlot = nil
    activeSettingsSlider = nil
    titleLoadMenu = returnCallback ~= nil
    onMenuClose = returnCallback
    menuScreen = "settings"
end

function quickMenu.update(dt)
    if menuScreen then
        backgroundElapsed = (backgroundElapsed + dt) % 3
    end
    if statusRemaining > 0 then
        statusRemaining = math.max(0, statusRemaining - dt)
        if statusRemaining == 0 then
            statusMessage = nil
        end
    end
    if historyScrollDragging then
        if menuScreen == "history" and love.mouse.isDown(1) then
            local _, mouseY = scaledMousePosition()
            local scrollbar = getHistoryScrollbarMetrics()
            if scrollbar and scrollbar.travel > 0 then
                local thumbY = math.max(scrollbar.y, math.min(
                    scrollbar.y + scrollbar.travel,
                    mouseY - historyDragOffset
                ))
                historyScroll = ((thumbY - scrollbar.y) / scrollbar.travel) * scrollbar.maximumScroll
            end
        else
            historyScrollDragging = false
        end
    end
    if activeSettingsSlider then
        if menuScreen == "settings" and love.mouse.isDown(1) then
            local mouseX = scaledMousePosition()
            for _, slider in ipairs(settingsSliders) do
                if slider.id == activeSettingsSlider then
                    setSliderValue(slider, mouseX)
                    break
                end
            end
        else
            activeSettingsSlider = nil
        end
    end
end

function quickMenu.mousepressed(x, y, button)
    local mouseX = x * 1280 / love.graphics.getWidth()
    local mouseY = y * 720 / love.graphics.getHeight()
    if menuScreen == "slots" then
        if button == 2 then
            playSelectSound()
            if confirmDeleteSlot then
                confirmDeleteSlot = nil
            else
                closeMenu()
            end
            return true
        end
        if button ~= 1 then
            return true
        end

        if confirmDeleteSlot then
            if inside(480, 365, 130, 38, mouseX, mouseY) then
                playSelectSound()
                deleteSlot(confirmDeleteSlot)
            elseif inside(670, 365, 130, 38, mouseX, mouseY) then
                playSelectSound()
                confirmDeleteSlot = nil
            end
            return true
        end
        if handleNavigationClick(mouseX, mouseY) then
            return true
        end
        local pagesX = 662
        for number = 1, pageCount do
            local xPage = pagesX + (number - 1) * 46
            if inside(xPage, 681, 36, 36, mouseX, mouseY) then
                playSelectSound()
                page = number
                selectedSlot = 1
                releaseThumbnails()
                return true
            end
        end
        for slot = 1, slotCount do
            local column = (slot - 1) % 3
            local row = math.floor((slot - 1) / 3)
            if inside(390 + column * 296, 195 + row * 216, 276, 206, mouseX, mouseY) then
                playSelectSound()
                selectedSlot = slot
                if button == 1 then
                    activateSlot(slot)
                end
                return true
            end
        end
        return true
    elseif menuScreen == "history" then
        if button == 1 then
            if handleNavigationClick(mouseX, mouseY) then
                return true
            end
            local scrollbar = getHistoryScrollbarMetrics()
            if scrollbar and inside(scrollbar.x - 8, scrollbar.y, scrollbar.width + 16, scrollbar.height, mouseX, mouseY) then
                if inside(scrollbar.x - 8, scrollbar.thumbY, scrollbar.width + 16, scrollbar.thumbHeight, mouseX, mouseY) then
                    historyDragOffset = mouseY - scrollbar.thumbY
                else
                    historyDragOffset = scrollbar.thumbHeight / 2
                    local thumbY = math.max(scrollbar.y, math.min(
                        scrollbar.y + scrollbar.travel,
                        mouseY - historyDragOffset
                    ))
                    historyScroll = ((thumbY - scrollbar.y) / scrollbar.travel) * scrollbar.maximumScroll
                end
                historyScrollDragging = true
            end
        end
        return true
    elseif menuScreen == "settings" then
        if button == 1 then
            if handleNavigationClick(mouseX, mouseY) then
                return true
            end
            if inside(820, 425, 160, 38, mouseX, mouseY) then
                playSelectSound()
                settings.muteAll = not settings.muteAll
                applyAudioSettings()
                return true
            end
            for _, slider in ipairs(settingsSliders) do
                if inside(slider.x, slider.barY - 8, 350, 46, mouseX, mouseY) then
                    playSelectSound()
                    activeSettingsSlider = slider.id
                    setSliderValue(slider, mouseX)
                    return true
                end
            end
        end
        return true
    elseif menuScreen == "pause" then
        if button ~= 1 then
            return true
        end
        handleNavigationClick(mouseX, mouseY)
        return true
    end

    if not isQuickMenuVisible() or button ~= 1 then
        return false
    end

    local xButton = (1280 - quickBarWidth()) / 2
    local y = 686
    for _, quickButton in ipairs(quickButtons) do
        local buttonWidth = quickButtonWidth(quickButton.label)
        if inside(xButton, y, buttonWidth, 30, mouseX, mouseY) then
            playSelectSound()
            activateQuickButton(quickButton.action)
            return true
        end
        xButton = xButton + buttonWidth + quickButtonSpacing
    end
    return false
end

function quickMenu.keypressed(key)
    if not menuScreen then
        return false
    end
    if key == "escape" or key == "backspace" then
        playSelectSound()
        if confirmDeleteSlot then
            confirmDeleteSlot = nil
        else
            closeMenu()
        end
        return true
    end

    if menuScreen == "slots" then
        if confirmDeleteSlot then
            if key == "return" or key == "kpenter" then
                playSelectSound()
                deleteSlot(confirmDeleteSlot)
            end
            return true
        end

        if key == "left" then
            if selectedSlot % 3 ~= 1 then
                selectedSlot = selectedSlot - 1
                hoverSound:clone():play()
            end
        elseif key == "right" then
            if selectedSlot % 3 ~= 0 then
                selectedSlot = selectedSlot + 1
                hoverSound:clone():play()
            end
        elseif key == "up" then
            if selectedSlot > 3 then
                selectedSlot = selectedSlot - 3
                hoverSound:clone():play()
            end
        elseif key == "down" then
            if selectedSlot <= 3 then
                selectedSlot = selectedSlot + 3
                hoverSound:clone():play()
            end
        elseif key == "pageup" then
            if page > 1 then
                page = page - 1
                releaseThumbnails()
                hoverSound:clone():play()
            end
        elseif key == "pagedown" then
            if page < pageCount then
                page = page + 1
                releaseThumbnails()
                hoverSound:clone():play()
            end
        elseif key == "delete" then
            if love.filesystem.getInfo(slotPath(selectedSlot)) then
                playSelectSound()
                confirmDeleteSlot = selectedSlot
            end
        elseif key == "return" or key == "kpenter" or key == "space" then
            playSelectSound()
            activateSlot(selectedSlot)
        end
        return true
    elseif menuScreen == "history" then
        if key == "up" then
            local previousScroll = historyScroll
            historyScroll = historyScroll - 40
            clampHistoryScroll()
            if historyScroll ~= previousScroll then
                hoverSound:clone():play()
            end
        elseif key == "down" then
            local previousScroll = historyScroll
            historyScroll = historyScroll + 40
            clampHistoryScroll()
            if historyScroll ~= previousScroll then
                hoverSound:clone():play()
            end
        end
        return true
    elseif menuScreen == "settings" and (key == "left" or key == "right") then
        local previousSpeed = tonumber(settings.dialogueSpeed) or 1
        local change = key == "right" and 0.25 or -0.25
        settings.dialogueSpeed = math.max(0.25, math.min(2, previousSpeed + change))
        if settings.dialogueSpeed ~= previousSpeed then
            hoverSound:clone():play()
        end
        return true
    elseif menuScreen == "pause" and (key == "up" or key == "down") then
        return true
    end
    return true
end

function quickMenu.wheelmoved(_, y)
    if menuScreen ~= "history" then
        return false
    end
    historyScroll = historyScroll - y * 60
    clampHistoryScroll()
    return true
end

function quickMenu.draw()
    local width = love.graphics.getWidth()
    local height = love.graphics.getHeight()
    local mouseX, mouseY = scaledMousePosition()

    if hoveredControlMenu ~= menuScreen then
        hoveredControl = nil
        hoveredControlMenu = menuScreen
    end
    hoveredControlThisFrame = false

    love.graphics.push("all")
    love.graphics.origin()
    love.graphics.scale(width / 1280, height / 720)

    if menuScreen == "slots" then
        drawSlots(mouseX, mouseY)
    elseif menuScreen == "history" then
        drawHistory(mouseX, mouseY)
    elseif menuScreen == "settings" then
        drawSettings(mouseX, mouseY)
    elseif menuScreen == "pause" then
        drawPause(mouseX, mouseY)
    elseif isQuickMenuVisible() then
        local x = (1280 - quickBarWidth()) / 2
        for _, quickButton in ipairs(quickButtons) do
            local buttonWidth = quickButtonWidth(quickButton.label)
            local hovered = inside(x, 686, buttonWidth, 30, mouseX, mouseY)
            local selected = quickButton.action == "auto" and isDialogueAutoEnabled()
            drawQuickButton(quickButton.label, x, 686, buttonWidth, 30, hovered, selected)
            x = x + buttonWidth + quickButtonSpacing
        end
        drawStatus()
    end

    love.graphics.pop()
    if not hoveredControlThisFrame then
        hoveredControl = nil
    end
end

return quickMenu
