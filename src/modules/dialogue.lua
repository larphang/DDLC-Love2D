curLine = 1

local speed = 100

local text = nil
local sayer = nil

local curChar = 1
local curCharacter = ""

local NewText = ""
local NewTextLength = 0
_history_list = type(_history_list) == "table" and _history_list or {}
local dialogueHistory = _history_list

local function appendDialogueHistory(speaker, what)
    local entry = {
        speaker = speaker or "",
        who = speaker or "",
        text = what or "",
        what = what or "",
    }
    dialogueHistory[#dialogueHistory + 1] = entry
    if #dialogueHistory > 50 then
        table.remove(dialogueHistory, 1)
    end
    return entry
end

function popDialogueHistory()
    return table.remove(dialogueHistory)
end

function removeDialogueHistory(count)
    if count == nil then
        return popDialogueHistory()
    end
    if count == "all" then
        return clearDialogueHistory()
    end
    assert(
        type(count) == "number" and count % 1 == 0,
        "dialogue history removal count must be an integer"
    )
    count = math.abs(count)

    local removed = math.min(count, #dialogueHistory)
    for _ = 1, removed do
        table.remove(dialogueHistory)
    end
    return removed
end

function clearDialogueHistory()
    local removed = #dialogueHistory
    for index = removed, 1, -1 do
        rawset(dialogueHistory, index, nil)
    end
    return removed
end

function addDialogueHistory(speaker, what)
    return appendDialogueHistory(speaker, what)
end

function replaceLastDialogueHistory(speaker, what)
    if #dialogueHistory == 0 then
        return appendDialogueHistory(speaker, what)
    end
    local entry = dialogueHistory[#dialogueHistory]
    entry.speaker = speaker or entry.speaker
    entry.who = speaker or entry.who
    entry.text = what or entry.text
    entry.what = what or entry.what
    return entry
end

setmetatable(dialogueHistory, {
    __index = function(history, key)
        if key == "pop" then
            return function()
                return popDialogueHistory()
            end
        elseif key == "clear" then
            return function()
                return clearDialogueHistory()
            end
        elseif key == "remove" then
            return function(count)
                return removeDialogueHistory(count)
            end
        elseif type(key) == "number" and key < 0 then
            local index = #history + key + 1
            if index >= 1 then
                return rawget(history, index)
            end
        end
    end,
    __newindex = function(history, key, value)
        if type(key) == "number" and key < 0 then
            key = #history + key + 1
            assert(
                key >= 1 and key <= #history,
                "dialogue history index is out of range"
            )
        end
        rawset(history, key, value)
    end,
})
local dialogueColorSpans = {}
local dialogueItalicSpans = {}
local dialogueSpaceSpans = {}
local dialogueSpeedEvents = {}
local dialoguePauseEvents = {}
local dialogueFastEvents = {}
local dialogueNoWait = false
local dialoguePauseEventIndex = 1
local dialogueSpeedEventIndex = 1
local dialogueFastEventIndex = 1
local timedTagPause = 0
local utf8 = require "utf8"

local function utf8Length(value)
    local count, invalidByte = utf8.len(value)
    assert(count, "dialogue text contains invalid UTF-8 at byte " .. tostring(invalidByte))
    return count
end

local function utf8Prefix(value, characterCount)
    if characterCount <= 0 then
        return ""
    end
    local nextCharacter = utf8.offset(value, characterCount + 1)
    return nextCharacter and value:sub(1, nextCharacter - 1) or value
end

local function utf8CharacterAt(value, characterIndex)
    if characterIndex < 1 then
        return ""
    end
    local startByte = utf8.offset(value, characterIndex)
    if not startByte then
        return ""
    end
    local nextByte = utf8.offset(value, characterIndex + 1)
    return value:sub(startByte, (nextByte or (#value + 1)) - 1)
end

local function resolveDialogueVariable(name)
    if name == "player" then
        return tostring(persistent.playername or "")
    end

    local path = {}
    for part in name:gmatch("[^%.]+") do
        if not part:match("^[%a_][%w_]*$") then
            return nil
        end
        path[#path + 1] = part
    end

    local value = rawget(_G, path[1])
    for index = 2, #path do
        if type(value) ~= "table" then
            return nil
        end
        value = rawget(value, path[index])
    end

    if value == nil then
        return nil
    end
    return tostring(value)
end

local function interpolateDialogueVariables(value)
    return value:gsub("%[([%a_][%w_%.]*)%]", function(name)
        return resolveDialogueVariable(name) or ("[" .. name .. "]")
    end)
end

local function parseDialogueMarkup(dialogue)
    local chunks = {}
    local colorSpans = {}
    local italicSpans = {}
    local speedEvents = {}
    local pauseEvents = {}
    local fastEvents = {}
    local spaceSpans = {}
    local visibleLength = 0
    local cursor = 1
    local activeColor
    local colorStart
    local italicStart
    local speedStack = {}
    local currentSpeed = 100
    local noWait = false

    local function append(value)
        if value == "" then
            return
        end
        chunks[#chunks + 1] = value
        visibleLength = visibleLength + utf8Length(value)
    end

    local function closeColor()
        if activeColor then
            if visibleLength >= colorStart then
                colorSpans[#colorSpans + 1] = {
                    first = colorStart,
                    last = visibleLength,
                    color = activeColor,
                }
            end
            activeColor = nil
            colorStart = nil
        end
    end

    local function closeItalic()
        if italicStart then
            if visibleLength >= italicStart then
                italicSpans[#italicSpans + 1] = {
                    first = italicStart,
                    last = visibleLength,
                }
            end
            italicStart = nil
        end
    end

    local function parseColor(value)
        if not value:match("^#%x+$") then
            return nil
        end
        local hex = value:sub(2)
        if #hex == 3 or #hex == 4 then
            local channels = {}
            for index = 1, #hex do
                channels[index] = tonumber(hex:sub(index, index), 16) / 15
            end
            return { channels[1], channels[2], channels[3], channels[4] or 1 }
        elseif #hex == 6 or #hex == 8 then
            local channels = {}
            for index = 1, #hex, 2 do
                channels[#channels + 1] = tonumber(hex:sub(index, index + 1), 16) / 255
            end
            return { channels[1], channels[2], channels[3], channels[4] or 1 }
        end
    end

    for first, tag, after in dialogue:gmatch("()(%b{})()") do
        append(dialogue:sub(cursor, first - 1))
        local contents = tag:sub(2, -2)
        local recognized = true

        if contents == "" then
            closeColor()
            closeItalic()
            speedStack = {}
            currentSpeed = 100
            speedEvents[#speedEvents + 1] = {
                index = visibleLength + 1,
                speed = currentSpeed,
            }
        elseif contents == "i" then
            italicStart = italicStart or (visibleLength + 1)
        elseif contents == "/i" then
            closeItalic()
        elseif contents == "/color" then
            closeColor()
        elseif contents:match("^color=") then
            local color = parseColor(contents:sub(7))
            if color then
                closeColor()
                activeColor = color
                colorStart = visibleLength + 1
            else
                recognized = false
            end
        elseif contents:match("^cps=") then
            speedStack[#speedStack + 1] = currentSpeed
            local value = contents:sub(5)
            local multiplier = tonumber(value:match("^%*(.+)$"))
            currentSpeed = multiplier and currentSpeed * multiplier or tonumber(value) or currentSpeed
            speedEvents[#speedEvents + 1] = {
                index = visibleLength + 1,
                speed = currentSpeed,
            }
        elseif contents == "/cps" then
            currentSpeed = table.remove(speedStack) or 100
            speedEvents[#speedEvents + 1] = {
                index = visibleLength + 1,
                speed = currentSpeed,
            }
        elseif contents == "nw" then
            noWait = true
        elseif contents == "fast" then
            fastEvents[#fastEvents + 1] = visibleLength
        elseif contents:match("^w=") then
            local duration = tonumber(contents:sub(3))
            if duration then
                pauseEvents[#pauseEvents + 1] = {
                    index = visibleLength,
                    duration = duration,
                }
            else
                recognized = false
            end
        elseif contents:match("^space=") then
            local pixels = tonumber(contents:sub(7))
            if pixels and pixels > 0 then
                local activeFont = text and text.font or mainFont
                local spaceWidth = activeFont and activeFont:getWidth(" ") or 8
                local firstSpace = visibleLength + 1
                append(string.rep(" ", math.ceil(pixels / math.max(spaceWidth, 1))))
                spaceSpans[#spaceSpans + 1] = {
                    first = firstSpace,
                    last = visibleLength,
                }
            elseif not pixels then
                recognized = false
            end
        else
            recognized = false
        end

        if not recognized then
            append(tag)
        end
        cursor = after
    end

    append(dialogue:sub(cursor))
    closeColor()
    closeItalic()

    return
        table.concat(chunks),
        colorSpans,
        italicSpans,
        spaceSpans,
        speedEvents,
        pauseEvents,
        fastEvents,
        noWait
end

local function makeFormattedDialogue(characterCount)
    local formatted = {}
    local cursor = 1
    local colored = false

    local function appendRange(first, count)
        if count <= 0 then
            return
        end
        local startByte = utf8.offset(NewText, first)
        local endByte = utf8.offset(NewText, first + count)
        formatted[#formatted + 1] = NewText:sub(startByte, endByte and endByte - 1 or #NewText)
    end

    for _, span in ipairs(dialogueColorSpans) do
        if span.first > characterCount then
            break
        end

        local first = math.max(cursor, span.first)
        local last = math.min(characterCount, span.last)
        if first > cursor then
            if colored then
                formatted[#formatted + 1] = { 1, 1, 1, 1 }
                colored = false
            end
            appendRange(cursor, first - cursor)
        end
        if last >= first then
            formatted[#formatted + 1] = span.color
            appendRange(first, last - first + 1)
            cursor = last + 1
            colored = true
        end
    end

    if cursor <= characterCount then
        if colored then
            formatted[#formatted + 1] = { 1, 1, 1, 1 }
        end
        appendRange(cursor, characterCount - cursor + 1)
    end

    return #dialogueColorSpans > 0 and formatted or nil
end

local function setVisibleDialogue(characterCount)
    text.text = utf8Prefix(NewText, characterCount)
    text.richText = makeFormattedDialogue(characterCount)
end

local finished = false

local nameBox = nil
local dialogueBox = nil
local dialogueBoxX
local dialogueBoxY
local nameBoxX
local nameBoxY
local dialogueTextY
local nameTextY

local labels = {}
local callStack = {}
local restoreLabelParameters

local shown = true
local windowMode = "auto"
local autoEnabled = false
local autoForwardElapsed = 0
local quickSkipEnabled = false

local function discardInternalCallFrames()
    while callStack[#callStack] and callStack[#callStack].internalBranch do
        local frame = table.remove(callStack)
        restoreLabelParameters(frame.parameterBindings)
    end
end

local currentLabel = nil
local currentCommandIndex = 1

local dialogueQueue = {}

local currentCommand = nil
local dialogueBoxVisible = true

local waitingForInput = false
local dialoguePause = 0

local started = false
local controlFlowVersion = 0
local activeMenu = nil
local passiveMenu = nil
local activeCallScreen = nil
local activeConsole = nil
local consoleVisible = false
local getDialogueMenuBounds
local lastSubstateStart
local sayDisplayCallback
local sayDisplayCallbackOptions = {}
local sayDisplayCallbackCharacter
consolehistory = consolehistory or {}

function executeHideWindow()
    windowMode = "hide"
    shown = false
end

function executeShowWindow()
    windowMode = "show"
    shown = true
end

function executeWindowAuto()
    windowMode = "auto"
end

function executeEnableAuto()
    autoEnabled = true
    autoForwardElapsed = 0
end

function executeDisableAuto()
    autoEnabled = false
    autoForwardElapsed = 0
end

function setSayDisplayCallback(callback, options, character)
    assert(callback == nil or type(callback) == "function", "say display callback must be a function")
    sayDisplayCallback = callback
    sayDisplayCallbackOptions = options or {}
    sayDisplayCallbackCharacter = character
end

function isQuickMenuVisible()
    return shown
        and rawget(_G, "quick_menu") ~= false
        and currentCommand
        and currentCommand.type == "say"
        and not activeMenu
        and not activeCallScreen
        and not stopDialogue
end

function getDialogueHistory()
    return dialogueHistory
end

function getCurrentDialogueText()
    return NewText
end

function isDialogueAutoEnabled()
    return autoEnabled
end

function toggleDialogueAuto()
    autoEnabled = not autoEnabled
    autoForwardElapsed = 0
    return autoEnabled
end

function toggleDialogueSkip()
    if not config.allow_skipping then
        return false
    end
    quickSkipEnabled = not quickSkipEnabled
    return quickSkipEnabled
end

function label(name, parameters, defaults)
    if not name then
        return
    end

    name = tostring(name)

    local previousLabel = currentLabel
    if not labels[name] then
        labels[name] = {
            name = name,
            commands = {},
        }
    end

    if previousLabel and previousLabel ~= labels[name] and #previousLabel.commands == 0 then
        previousLabel.fallthroughLabel = name
    end

    currentLabel = labels[name]

    if parameters ~= nil then
        assert(type(parameters) == "table", "label parameters must be a table")
        assert(defaults == nil or type(defaults) == "table", "label defaults must be a table")
        currentLabel.parameters = parameters
        currentLabel.defaults = defaults or {}
    end
end

local function addCommand(command, ...)
    -- No label has been declared yet.
    if not currentLabel then
        print(
            "[Dialogue] Warning: command added before label"
        )

        return
    end

    table.insert(
        currentLabel.commands,
        {
            type = command,
            args = { ... },
        }
    )
end

function say(sayer_, dialogue, outfit)
    addCommand(
        "say",
        sayer_,
        dialogue,
        outfit
    )
end

local function applyDialogueTextStyle()
    text.font = mainFont
    text.letterSpacing = nil
    text.thickness = 1.25
    text.outer = { 0, 0, 0 }
    text.x = 280
    text.y = dialogueBoxY + 25
    text.limit = dialogueBox:getWidth() - 75
    text.align = "left"

    local styleConfig = rawget(_G, "style")
    local selectedStyle = styleConfig and styleConfig.say_dialogue
    if not styleConfig
        or (selectedStyle ~= styleConfig.edited and selectedStyle ~= "edited") then
        return
    end

    text.font = text.editedFont or mainFont
    text.letterSpacing = 8
    text.thickness = 10
    text.x = 280
    text.y = dialogueBoxY + 75
    text.limit = 744
end

function scene(name, transition_)
    addCommand(
        "scene",
        name,
        transition_
    )
end

function show(who, outfit, options)
    addCommand(
        "show",
        who,
        outfit,
        options
    )
end

function hide(who, options)
    addCommand(
        "hide",
        who,
        options
    )
end

function playMusic(track, options)
    addCommand(
        "playMusic",
        track,
        options
    )
end

function queueMusic(track, options)
    addCommand(
        "queueMusic",
        track,
        options
    )
end

function stopMusic(options, callback_)
    addCommand(
        "stopMusic",
        options,
        callback_
    )
end

function transition(name)
    addCommand(
        "transition",
        name
    )
end

function pause(duration)
    if started then
        beginPause(duration)
    else
        addCommand(
            "pause",
            duration
        )
    end
end

function console(commandText, outputText)
    addCommand("console", commandText, outputText)
end

function clearConsole()
    addCommand("clearConsole")
end

function hideConsole()
    addCommand("hideConsole")
end

function callback(func)
    addCommand(
        "callback",
        func
    )
end

function hideWindow()
    addCommand(
        "hideWindow"
    )
end

function showWindow()
    addCommand(
        "showWindow"
    )
end

function windowAuto()
    addCommand(
        "windowAuto"
    )
end

function setDialogueWindowVisible(visible)
    if visible then
        executeShowWindow()
    else
        executeHideWindow()
    end
end

function enableAuto()
    addCommand(
        "enableAuto"
    )
end

function disableAuto()
    addCommand(
        "disableAuto"
    )
end

function jump(labelName)
    if started then
        executeJump(labelName)
    else
        addCommand(
            "jump",
            labelName
        )
    end
end

function call(labelName, arguments, internalBranch)
    if started then
        executeCall(labelName, arguments, internalBranch)
    else
        addCommand(
            "call",
            labelName,
            arguments,
            internalBranch
        )
    end
end

function returnDialogue(internalBranch)
    if started then
        executeReturn(internalBranch)
    else
        addCommand(
            "return",
            internalBranch
        )
    end
end

function menu(choices)
    assert(type(choices) == "table", "menu expects a list of choices")

    for index, choice in ipairs(choices) do
        assert(type(choice) == "table", "menu choice " .. index .. " must be a table")
        assert(type(choice.text) == "string", "menu choice " .. index .. " requires text")

        local hasLabel = type(choice.label) == "string"
        local hasAction = type(choice.action) == "function"

        assert(
            hasLabel ~= hasAction,
            "menu choice " .. index .. " requires exactly one label or action"
        )
        assert(
            choice.condition == nil or type(choice.condition) == "function",
            "menu choice " .. index .. " condition must be a function"
        )
    end

    assert(#choices > 0, "menu requires at least one choice")

    addCommand(
        "menu",
        choices
    )
end

function displayMenu(items, options)
    options = options or {}
    if options.interact ~= false then
        error("displayMenu currently supports only interact = false")
    end

    passiveMenu = {
        items = items or {},
        screen = options.screen or "choice",
    }
end

function clearDisplayMenu()
    passiveMenu = nil
end

local function closeCallScreen(confirmed)
    if not activeCallScreen then
        return
    end

    selectSound:clone():play()
    local screen = activeCallScreen
    activeCallScreen = nil
    local version = controlFlowVersion
    local result
    local action = screen.kind == "confirm"
        and (confirmed and screen.yesAction or screen.noAction)
        or screen.okAction
    if type(action) == "function" then
        result = action()
    elseif screen.kind == "confirm" then
        result = confirmed
    end
    callScreenResult = result
    _return = result

    if version == controlFlowVersion then
        nextDialogueCommand()
    end
end

renpy.call_screen = function(name, message, options, noAction)
    if name ~= "dialog" and name ~= "confirm" then
        error("Unsupported Ren'Py screen: " .. tostring(name))
    end
    if type(message) == "table" then
        options = message
        message = options.message
    end
    local screen
    local resolvedMessage
    if name == "confirm" then
        screen = {
            kind = "confirm",
            yesAction = options,
            noAction = noAction or options,
        }
        resolvedMessage = tostring(message or "")
    else
        options = options or {}
        screen = {
            kind = "dialog",
            okAction = options.ok_action,
        }
        resolvedMessage = tostring(message or options.message or "")
    end
    resolvedMessage = resolvedMessage:gsub("%[([%a_][%w_%.]*)%]", function(variable)
        return resolveDialogueVariable(variable) or ("[" .. variable .. "]")
    end)
    screen.message = resolvedMessage
    activeCallScreen = screen
end

function showDialogScreen(message, okAction)
    renpy.call_screen("dialog", message, { ok_action = okAction })
end

function Return(value)
    return function()
        return value
    end
end

local function getCallScreenLayout()
    local message = activeCallScreen.message
    local _, lines = mainFont:getWrap(message, 800)
    if #lines == 0 then
        lines = { "" }
    end

    local textWidth = 0
    for _, line in ipairs(lines) do
        textWidth = math.max(textWidth, mainFont:getWidth(line))
    end

    local contentWidth = math.max(300, textWidth)
    local textHeight = mainFont:getHeight() * #lines
    local panelWidth = contentWidth + 80
    local panelHeight = textHeight + 30 + 69 + 80
    local panelX = (1280 - panelWidth) / 2
    local panelY = (720 - panelHeight) / 2
    local buttonWidth = activeCallScreen.kind == "confirm" and 140 or 300
    local buttonX = activeCallScreen.kind == "confirm"
        and panelX + 40
        or panelX + (panelWidth - buttonWidth) / 2
    local buttonY = panelY + 40 + textHeight + 30

    return {
        panelX = panelX,
        panelY = panelY,
        panelWidth = panelWidth,
        panelHeight = panelHeight,
        textX = panelX + 40,
        textY = panelY + 40,
        textWidth = contentWidth,
        buttonX = buttonX,
        noButtonX = buttonX + 160,
        buttonY = buttonY,
        buttonWidth = buttonWidth,
        buttonHeight = 69,
    }
end

function nextDialogueCommand()
    while currentLabel do
        dialogueQueue = currentLabel.commands
        if currentCommandIndex <= #dialogueQueue then
            break
        end

        local fallthroughLabel = currentLabel.fallthroughLabel
        if not fallthroughLabel or not labels[fallthroughLabel] then
            currentCommand = nil
            waitingForInput = false
            return
        end

        currentLabel = labels[fallthroughLabel]
        currentCommandIndex = 1
    end

    if not currentLabel then
        return
    end

    currentCommand =
        dialogueQueue[currentCommandIndex]

    currentCommandIndex =
        currentCommandIndex + 1

    executeDialogueCommand(
        currentCommand
    )
end

function executeDialogueCommand(command)
    if not command then
        return
    end

    local args = command.args

    if command.type == "say" then
        local callbackApplies = sayDisplayCallback
            and (not sayDisplayCallbackCharacter or args[1] == sayDisplayCallbackCharacter)
        if callbackApplies then
            local version = controlFlowVersion
            local handled = sayDisplayCallback("show", true)
            if handled or version ~= controlFlowVersion then
                return
            end
        end

        beginSay(
            args[1],
            args[2],
            args[3]
        )

        waitingForInput = true

        return
    end

    if command.type == "menu" then
        if _clearPendingSceneTransition then
            _clearPendingSceneTransition()
        end
        clearDisplayMenu()

        local choices = {}

        for _, choice in ipairs(args[1]) do
            if not choice.condition or choice.condition() then
                local displayedChoice = {}
                for key, value in pairs(choice) do
                    displayedChoice[key] = value
                end
                displayedChoice.text = interpolateDialogueVariables(choice.text)
                choices[#choices + 1] = displayedChoice
            end
        end

        assert(#choices > 0, "menu has no available choices")

        activeMenu = {
            choices = choices,
            selected = 1,
        }

        return
    end

    if command.type == "scene" then
        executeScene(
            args[1],
            args[2],
            nextDialogueCommand
        )

        return
    end

    if command.type == "show" then
        executeShow(
            args[1],
            args[2],
            args[3]
        )

        nextDialogueCommand()

        return
    end

    if command.type == "hide" then
        executeHide(args[1], args[2])

        nextDialogueCommand()

        return
    end

    if command.type == "playMusic" then
        executePlayMusic(
            args[1],
            args[2]
        )

        nextDialogueCommand()

        return
    end

    if command.type == "queueMusic" then
        if _queueMusic then
            _queueMusic(args[1], args[2])
        end

        nextDialogueCommand()

        return
    end

    if command.type == "stopMusic" then
        executeStopMusic(
            args[1],
            args[2]
        )

        return
    end

    if command.type == "transition" then

        executeTransition(
            args[1],
            nextDialogueCommand
        )

        return
    end

    if command.type == "pause" then

        beginPause(
            args[1]
        )

        return
    end

    if command.type == "console" then
        local commandText = tostring(args[1] or "")
        activeConsole = {
            command = commandText,
            output = tostring(args[2] or ""),
            elapsed = 0,
            typeDuration = utf8Length(commandText) / 30 + 0.5,
            outputAdded = false,
        }
        consoleVisible = true
        return
    end

    if command.type == "clearConsole" then
        consolehistory = {}
        nextDialogueCommand()
        return
    end

    if command.type == "hideConsole" then
        activeConsole = nil
        consoleVisible = false
        nextDialogueCommand()
        return
    end

    if command.type == "callback" then

        if args[1] then
            local version = controlFlowVersion
            local stateModule = rawget(_G, "state")
            local previousSubstate = stateModule and stateModule.currentSubstate()
            local startLabelName = currentLabel and currentLabel.name
            local startCommandIndex = currentCommandIndex - 1
            args[1]()

            local activeSubstate = stateModule and stateModule.currentSubstate()
            if activeSubstate and activeSubstate ~= previousSubstate then
                lastSubstateStart = {
                    state = activeSubstate,
                    label = startLabelName,
                    command = startCommandIndex,
                }
            end

            if version ~= controlFlowVersion then
                return
            end

            if dialoguePause > 0 then
                return
            end
            if activeCallScreen then
                return
            end
        end

        nextDialogueCommand()

        return
    end

    if command.type == "hideWindow" then
        executeHideWindow()

        nextDialogueCommand()

        return
    end

    if command.type == "showWindow" then
        executeShowWindow()

        nextDialogueCommand()

        return
    end

    if command.type == "windowAuto" then
        executeWindowAuto()

        nextDialogueCommand()

        return
    end

    if command.type == "enableAuto" then
        executeEnableAuto()

        nextDialogueCommand()

        return
    end

    if command.type == "disableAuto" then
        executeDisableAuto()

        nextDialogueCommand()

        return
    end

    if command.type == "jump" then

        executeJump(
            args[1]
        )

        return
    end

    if command.type == "call" then

        executeCall(
            args[1],
            args[2],
            args[3]
        )

        return
    end

    if command.type == "return" then

        executeReturn(args[1])

        return
    end

    print("[Dialogue] Unknown command: " .. tostring(command.type))

    nextDialogueCommand()
end

function beginSay(sayer_, dialogue, outfit)
    if _clearPendingSceneTransition then
        _clearPendingSceneTransition()
    end

    if windowMode == "auto" then
        shown = true
    end

    sayer.text =
        sayers[sayer_] or sayer_ or ""

    applyDialogueTextStyle()

    local interpolatedText = interpolateDialogueVariables(dialogue)
    NewText,
    dialogueColorSpans,
    dialogueItalicSpans,
    dialogueSpaceSpans,
    dialogueSpeedEvents,
    dialoguePauseEvents,
    dialogueFastEvents,
    dialogueNoWait = parseDialogueMarkup(interpolatedText)
    dialogueBoxVisible = sayer.text ~= "" or NewText:find("%S") ~= nil
    if sayer.text ~= "" then
        NewText = '"' .. NewText .. '"'
        for _, span in ipairs(dialogueColorSpans) do
            span.first = span.first + 1
            span.last = span.last + 1
        end
        for _, span in ipairs(dialogueItalicSpans) do
            span.first = span.first + 1
            span.last = span.last + 1
        end
        for _, span in ipairs(dialogueSpaceSpans) do
            span.first = span.first + 1
            span.last = span.last + 1
        end
        for _, event in ipairs(dialogueSpeedEvents) do
            event.index = event.index + 1
        end
        for _, event in ipairs(dialoguePauseEvents) do
            event.index = event.index + 1
        end
        for index = 1, #dialogueFastEvents do
            dialogueFastEvents[index] = dialogueFastEvents[index] + 1
        end
    end
    appendDialogueHistory(sayer.text, NewText)
    NewTextLength = utf8Length(NewText)
    dialoguePauseEventIndex = 1
    dialogueSpeedEventIndex = 1
    dialogueFastEventIndex = 1
    timedTagPause = 0
    autoForwardElapsed = 0

    curChar = 1
    curCharacter = ""

    speed = 100
    while dialogueSpeedEvents[dialogueSpeedEventIndex]
        and dialogueSpeedEvents[dialogueSpeedEventIndex].index <= 1 do
        speed = dialogueSpeedEvents[dialogueSpeedEventIndex].speed
        dialogueSpeedEventIndex = dialogueSpeedEventIndex + 1
    end

    if settings.dialogueSpeed == 1 then
        curChar = NewTextLength
    end

    text.text = ""
    text.richText = {}
    text.italicSpans = dialogueItalicSpans
    text.colorSpans = dialogueColorSpans

    -- MC uses player's name.
    if sayer.text == "mc" then
        sayer.text = persistent.playername
    end

    -- Automatically show outfit.
    if outfit then

        local who = sayer.text:lower()

        executeShow(
            who,
            outfit
        )

    end

    finished = false
end

function executeScene(name, transition_, callback)
    if _scene then
        _scene(
            name,
            transition_,
            callback
        )
    elseif callback then
        callback()
    end
end

function executeShow(who, outfit, options)
    if _show then
        _show(
            who,
            outfit,
            options
        )
    end
end

function executeHide(who, options, callback)
    if _hide then
        _hide(who, options, callback)
    elseif callback then
        callback()
    end
end

function executePlayMusic(track, options)
    if _playMusic then
        _playMusic(
            track,
            options
        )
    end
end

function executeStopMusic(options, callback_)
    if _stopMusic then
        _stopMusic(
            options
        )
    end

    local version = controlFlowVersion

    if callback_ then
        callback_()
    end

    if version == controlFlowVersion then
        nextDialogueCommand()
    end
end

function executeTransition(name, callback)
    if _transition then
        _transition(name, callback)
    elseif callback then
        callback()
    end
end

function beginPause(duration)
    if _clearPendingSceneTransition then
        _clearPendingSceneTransition()
    end

    dialoguePause = tonumber(duration) or 0

end

function executeJump(labelName)
    if not labels[labelName] then
        print(
            "[Dialogue] Cannot jump to missing label: "
                .. tostring(labelName)
        )

        return
    end

    discardInternalCallFrames()

    controlFlowVersion = controlFlowVersion + 1
    activeMenu = nil
    currentLabel = labels[labelName]

    currentCommandIndex = 1

    dialogueQueue =
        currentLabel.commands

    currentCommand = nil

    waitingForInput = false

    nextDialogueCommand()
end

local function bindLabelParameters(labelDefinition, arguments)
    arguments = arguments or {}
    assert(type(arguments) == "table", "label arguments must be a table")

    local parameters = labelDefinition.parameters or {}
    local parameterIndices = {}
    for index, name in ipairs(parameters) do
        parameterIndices[name] = index
    end

    for key in pairs(arguments) do
        if type(key) == "number" then
            assert(
                key >= 1 and key <= #parameters and key % 1 == 0,
                "too many positional arguments for label " .. labelDefinition.name
            )
        else
            assert(
                parameterIndices[key],
                "unknown argument '" .. tostring(key) .. "' for label " .. labelDefinition.name
            )
        end
    end

    local bindings = {}
    for index, name in ipairs(parameters) do
        local positional = arguments[index]
        local named = arguments[name]
        assert(
            positional == nil or named == nil,
            "argument '" .. name .. "' passed more than once to label " .. labelDefinition.name
        )

        local previousValue = rawget(_G, name)
        bindings[name] = {
            value = previousValue,
            existed = previousValue ~= nil,
        }

        local value = named
        if value == nil then
            value = positional
        end
        if value == nil then
            value = (labelDefinition.defaults or {})[name]
        end
        _G[name] = value
    end

    return bindings
end

restoreLabelParameters = function(bindings)
    for name, binding in pairs(bindings or {}) do
        if binding.existed then
            _G[name] = binding.value
        else
            _G[name] = nil
        end
    end
end

function executeCall(labelName, arguments, internalBranch)
    if not labels[labelName] then
        print(
            "[Dialogue] Cannot call missing label: "
                .. tostring(labelName)
        )

        return
    end

    controlFlowVersion = controlFlowVersion + 1
    activeMenu = nil
    local parameterBindings = bindLabelParameters(labels[labelName], arguments)
    table.insert(
        callStack,
        {
            label = currentLabel,
            command = currentCommandIndex,
            parameterBindings = parameterBindings,
            internalBranch = internalBranch == true,
        }
    )

    currentLabel = labels[labelName]

    currentCommandIndex = 1

    dialogueQueue =
        currentLabel.commands

    currentCommand = nil

    waitingForInput = false

    nextDialogueCommand()
end

function executeReturn(internalBranch)
    local previous

    if internalBranch then
        previous = table.remove(callStack)
        assert(
            previous and previous.internalBranch,
            "internal dialogue return without a matching branch call"
        )
    else
        discardInternalCallFrames()
        previous = table.remove(callStack)
    end

    if not previous then
        controlFlowVersion = controlFlowVersion + 1
        activeMenu = nil
        currentCommand = nil
        waitingForInput = false

        return
    end

    controlFlowVersion = controlFlowVersion + 1
    activeMenu = nil
    restoreLabelParameters(previous.parameterBindings)
    currentLabel = previous.label

    currentCommandIndex = previous.command

    dialogueQueue = currentLabel.commands

    currentCommand = nil

    waitingForInput = false

    nextDialogueCommand()
end

function updateDialogue(dt)
    if activeCallScreen then
        return
    end

    if activeConsole then
        activeConsole.elapsed = activeConsole.elapsed + dt
        if not activeConsole.outputAdded
            and activeConsole.elapsed >= activeConsole.typeDuration then
            activeConsole.outputAdded = true
            table.insert(consolehistory, 1, activeConsole.output)
            while #consolehistory > 5 do
                table.remove(consolehistory)
            end
        end

        if activeConsole.elapsed >= activeConsole.typeDuration + 0.5 then
            activeConsole = nil
            nextDialogueCommand()
        end
        return
    end

    if activeMenu then
        local mouseX, mouseY = love.mouse.getPosition()
        local panel = getDialogueMenuBounds()

        if mouseX >= panel.x and mouseX <= panel.x + panel.width then
            for index = 1, #activeMenu.choices do
                local choiceY = panel.y + panel.padding + panel.choiceYs[index]

                if mouseY >= choiceY and mouseY <= choiceY + panel.rowHeights[index] then
                    if activeMenu.selected ~= index then
                        activeMenu.selected = index
                        hoverSound:clone():play()
                    end
                    break
                end
            end
        end

        return
    end

    if stopDialogue then
        return
    end

    local skipHeld = config.allow_skipping
        and (love.keyboard.isDown("lctrl") or quickSkipEnabled)
    config.skipping = skipHeld

    local callbackApplies = sayDisplayCallback
        and (not sayDisplayCallbackCharacter
            or (currentCommand and currentCommand.args[1] == sayDisplayCallbackCharacter))
    if skipHeld and callbackApplies and not sayDisplayCallbackOptions.slow_abortable then
        local version = controlFlowVersion
        local handled = sayDisplayCallback("slow", true)
        if version ~= controlFlowVersion then
            return
        end
        if handled or not config.allow_skipping then
            return
        end
    end

    if dialoguePause > 0 then
        if skipHeld then
            dialoguePause = 0
            nextDialogueCommand()
            return
        end

        dialoguePause = dialoguePause - dt
        if dialoguePause <= 0 then
            dialoguePause = 0
            nextDialogueCommand()
        end

        return
    end

    if timedTagPause > 0 then
        if skipHeld then
            timedTagPause = 0
        else
            timedTagPause = math.max(0, timedTagPause - dt)
            if timedTagPause > 0 then
                return
            end
        end
    end

    if not currentCommand then
        return
    end

    if currentCommand.type ~= "say" then
        return
    end

    if skipHeld then
        if not finished then
            curChar = NewTextLength
            curCharacter = ""
            setVisibleDialogue(NewTextLength)
            finished = true
        else
            waitingForInput = false
            curChar = 0
            curCharacter = ""
            nextDialogueCommand()
        end

        return
    end

    if finished then
        if dialogueNoWait then
            nextDialogueCommand()
        elseif autoEnabled then
            autoForwardElapsed = autoForwardElapsed + dt
            local autoForwardTime = tonumber(settings.autoForwardTime) or 2
            if autoForwardElapsed >= autoForwardTime then
                autoForwardElapsed = 0
                waitingForInput = false
                curChar = 0
                curCharacter = ""
                nextDialogueCommand()
            end
        end
        return
    end

    local dialogueSpeed = tonumber(settings.dialogueSpeed) or 1

    curChar = curChar + (speed * dialogueSpeed * dt)

    local visibleChar = math.floor(curChar)
    while dialogueSpaceSpans[1]
        and dialogueSpaceSpans[1].first <= visibleChar do
        local span = table.remove(dialogueSpaceSpans, 1)
        if span.last > visibleChar then
            curChar = span.last
            visibleChar = span.last
        end
    end
    while dialogueFastEvents[dialogueFastEventIndex]
        and dialogueFastEvents[dialogueFastEventIndex] <= visibleChar do
        curChar = NewTextLength
        visibleChar = NewTextLength
        dialogueFastEventIndex = dialogueFastEventIndex + 1
    end

    while dialogueSpeedEvents[dialogueSpeedEventIndex]
        and dialogueSpeedEvents[dialogueSpeedEventIndex].index <= visibleChar do
        speed = dialogueSpeedEvents[dialogueSpeedEventIndex].speed
        dialogueSpeedEventIndex = dialogueSpeedEventIndex + 1
    end

    if dialoguePauseEvents[dialoguePauseEventIndex]
        and dialoguePauseEvents[dialoguePauseEventIndex].index <= visibleChar then
        timedTagPause = dialoguePauseEvents[dialoguePauseEventIndex].duration
        dialoguePauseEventIndex = dialoguePauseEventIndex + 1
    end

    if visibleChar >= NewTextLength then
        visibleChar = NewTextLength
        curChar = NewTextLength
        finished = true
    end

    curCharacter = utf8CharacterAt(NewText, visibleChar)
    setVisibleDialogue(visibleChar)
end

local function chooseDialogueMenuChoice(index)
    local choice = activeMenu and activeMenu.choices[index]

    if not choice then
        return
    end

    if choice.label and not labels[choice.label] then
        print("[Dialogue] Menu choice points to missing label: " .. choice.label)
        return
    end

    selectSound:clone():play()
    activeMenu = nil

    if choice.label then
        executeJump(choice.label)
        return
    end

    local version = controlFlowVersion
    choice.action()

    if version == controlFlowVersion then
        nextDialogueCommand()
    end
end

function mousepressedDialogue(x, y, button)
    if activeCallScreen then
        if button == 1 then
            local scaleX = 1280 / love.graphics.getWidth()
            local scaleY = 720 / love.graphics.getHeight()
            x = x * scaleX
            y = y * scaleY
            local layout = getCallScreenLayout()
            if x >= layout.buttonX
                and x <= layout.buttonX + layout.buttonWidth
                and y >= layout.buttonY
                and y <= layout.buttonY + layout.buttonHeight then
                closeCallScreen(true)
            elseif activeCallScreen.kind == "confirm"
                and x >= layout.noButtonX
                and x <= layout.noButtonX + layout.buttonWidth
                and y >= layout.buttonY
                and y <= layout.buttonY + layout.buttonHeight then
                closeCallScreen(false)
            end
        end
        return
    end

    if stopDialogue then
        return
    end

    if activeMenu then
        if button == 1 then
            local panel = getDialogueMenuBounds()

            if x >= panel.x and x <= panel.x + panel.width then
                for index = 1, #activeMenu.choices do
                    local choiceY = panel.y + panel.padding + panel.choiceYs[index]

                    if y >= choiceY and y <= choiceY + panel.rowHeights[index] then
                        chooseDialogueMenuChoice(index)
                        return
                    end
                end
            end
        end

        return
    end

    if button ~= 1 then
        return
    end

    if currentCommand
        and currentCommand.type == "say"
        and curChar < NewTextLength then

        curChar = NewTextLength

        setVisibleDialogue(NewTextLength)

        finished = true

        return
    end

    if currentCommand
        and currentCommand.type == "say"
        and finished then

        timedTagPause = 0
        waitingForInput = false

        curChar = 0

        curCharacter = ""

        nextDialogueCommand()

        return
    end
end

function keypressedDialogue(key)
    if activeCallScreen then
        if activeCallScreen.kind == "confirm" then
            if key == "escape" or key == "n" then
                closeCallScreen(false)
            elseif key == "return" or key == "kpenter" or key == "space" or key == "y" then
                closeCallScreen(true)
            end
        elseif key == "return" or key == "kpenter" or key == "space" or key == "escape" then
            closeCallScreen(true)
        end
        return
    end

    if not activeMenu then
        if (key == "return" or key == "kpenter" or key == "space")
            and currentCommand
            and currentCommand.type == "say" then
            if curChar < NewTextLength then
                curChar = NewTextLength
                setVisibleDialogue(NewTextLength)
                finished = true
            elseif finished then
                timedTagPause = 0
                waitingForInput = false
                curChar = 0
                curCharacter = ""
                nextDialogueCommand()
            end
        end
        return
    end

    if key == "up" then
        local selected = (activeMenu.selected - 2) % #activeMenu.choices + 1
        if selected ~= activeMenu.selected then
            activeMenu.selected = selected
            hoverSound:clone():play()
        end
    elseif key == "down" then
        local selected = activeMenu.selected % #activeMenu.choices + 1
        if selected ~= activeMenu.selected then
            activeMenu.selected = selected
            hoverSound:clone():play()
        end
    elseif key == "return" or key == "kpenter" or key == "space" then
        chooseDialogueMenuChoice(activeMenu.selected)
    end
end

local dialogueSavePath = "saves/slot1"
local dialogueSaveHeader = "DDLC_DIALOGUE_SAVE_V1"
local savedCallStacks = {}
local pendingLoadedDialogue

function resumeLoadedDialogue()
    if not pendingLoadedDialogue then
        return false
    end

    local continuation = pendingLoadedDialogue
    pendingLoadedDialogue = nil
    currentLabel = continuation.label
    dialogueQueue = currentLabel.commands
    currentCommandIndex = continuation.commandIndex
    currentCommand = nil
    activeMenu = nil
    waitingForInput = false
    callStack = continuation.callStack
    controlFlowVersion = controlFlowVersion + 1
    nextDialogueCommand()
    return true
end

function discardLoadedDialogueResume()
    pendingLoadedDialogue = nil
end

local function copyCallStack(source)
    source = source or callStack
    local copy = {}
    for index, frame in ipairs(source) do
        copy[index] = frame
    end
    return copy
end

local function encodeHex(value)
    local encoded = {}
    for index = 1, #value do
        encoded[index] = string.format("%02x", value:byte(index))
    end
    return table.concat(encoded)
end

local function decodeHex(value)
    if #value % 2 ~= 0 or value:find("[^%da-fA-F]") then
        return nil
    end

    local decoded = {}
    for index = 1, #value, 2 do
        decoded[#decoded + 1] = string.char(tonumber(value:sub(index, index + 1), 16))
    end
    return table.concat(decoded)
end

local function scalarType(value)
    local valueType = type(value)
    if valueType == "string" or valueType == "number" or valueType == "boolean" then
        return valueType
    end
end

local function encodeScalar(valueType, value)
    if valueType == "string" then
        return encodeHex(value)
    end
    return tostring(value)
end

local function decodeScalar(valueType, value)
    if valueType == "string" then
        return decodeHex(value)
    elseif valueType == "number" then
        return tonumber(value)
    elseif valueType == "boolean" then
        if value == "true" then
            return true
        end
        if value == "false" then
            return false
        end
    end
end

local function encodePathKey(key)
    if type(key) == "string" then
        return "s" .. encodeHex(key)
    end
    return "n" .. tostring(key)
end

local function collectTableScalars(value, path, records, visited, recordType)
    if visited[value] then
        return
    end
    visited[value] = true

    for key, child in pairs(value) do
        local childPath = path .. "/" .. encodePathKey(key)
        local valueType = scalarType(child)
        if valueType then
            records[#records + 1] = table.concat({
                recordType,
                valueType,
                childPath,
                encodeScalar(valueType, child),
            }, "\t")
        elseif type(child) == "table" then
            collectTableScalars(child, childPath, records, visited, recordType)
        end
    end
end

local function decodePersistentPath(path)
    local keys = {}
    for encodedKey in path:gmatch("[^/]+") do
        local keyType = encodedKey:sub(1, 1)
        local encodedValue = encodedKey:sub(2)
        if keyType == "s" then
            local key = decodeHex(encodedValue)
            if key == nil then
                return nil
            end
            keys[#keys + 1] = key
        elseif keyType == "n" then
            local key = tonumber(encodedValue)
            if key == nil then
                return nil
            end
            keys[#keys + 1] = key
        else
            return nil
        end
    end
    if #keys == 0 then
        return nil
    end
    return keys
end

local function resolveTablePath(root, keys, create)
    local target = root
    for index = 1, #keys - 1 do
        local child = target[keys[index]]
        if type(child) ~= "table" then
            if not create then
                return nil
            end
            child = {}
            target[keys[index]] = child
        end
        target = child
    end
    return target, keys[#keys]
end

local function findDisplayableName(displayable, assets)
    for name, asset in pairs(assets or {}) do
        if type(asset) ~= "function" and asset == displayable then
            return name
        end
    end
end

local function getCgsModule()
    return rawget(_G, "cgs") or package.loaded["modules.cgs"]
end

local function copySaveTable(value)
    if type(value) ~= "table" then
        if scalarType(value) then
            return value
        end
        return nil
    end

    local copy = {}
    for key, child in pairs(value) do
        if type(key) == "string" or type(key) == "number" then
            local copiedChild = copySaveTable(child)
            if copiedChild ~= nil then
                copy[key] = copiedChild
            end
        end
    end
    return copy
end

local function currentBackgroundName()
    local name = findDisplayableName(bg, bgs)
    if name then
        return name
    end

    local cgsModule = getCgsModule()
    name = findDisplayableName(bg, cgsModule and cgsModule.images)
    if name then
        return name
    end

    if type(bg) == "table"
        and bg.canvas
        and bg.elapsed
        and cgsModule
        and cgsModule.images.y_cg2_bg then
        return "y_cg2_bg"
    end
end

local function captureDialogueScreen()
    local screen = {
        background = currentBackgroundName() or "",
        characters = {},
        characterLayers = {},
        cgs = {},
        poemwinnerPresent = type(poemwinner) == "table",
        poemwinner = copySaveTable(poemwinner),
        music = {
            track = "",
            position = 0,
            volume = bgmVolume or 1,
        },
    }

    if screen.background == "y_cg2_bg" and type(bg) == "table" then
        screen.backgroundElapsed = bg.elapsed or 0
    elseif bg and screen.background == "" then
        print("[Dialogue] Warning: current background cannot be restored from this save.")
    end

    local function saveCharacters(layerName, characters, target)
        target = target or screen.characterLayers[layerName]
        if not target then
            target = {}
            screen.characterLayers[layerName] = target
        end
        for who, character in pairs(characters) do
            target[who] = {
                outfit = character.outfitName,
                at = character.at,
                zorder = character.zorder,
                behind = character.behind,
                x = character.x,
                y = character.y,
                scale = character.scale,
                alpha = character.alpha,
                order = character.order,
            }
        end
    end

    for layerName, characters in pairs(getCharacterLayerTables()) do
        if layerName == "master" then
            saveCharacters(layerName, characters, screen.characters)
        else
            saveCharacters(layerName, characters)
        end
    end

    local cgsModule = getCgsModule()
    for name, item in pairs(cgsModule and cgsModule.shown or {}) do
        screen.cgs[name] = {
            transform = item.transform,
            zorder = item.zorder,
            layer = item.layer,
            elapsed = item.elapsed,
            alpha = item.alpha,
            fadeIn = item.fadeIn,
            hiding = item.hiding,
            fadeDuration = item.fadeDuration,
            order = item.order,
        }
    end

    local source = getPlayingTrack and getPlayingTrack()
    if not source or not source:isPlaying() then
        source = activeMusicSource
    end
    if (not source or not source:isPlaying()) and bgm and bgm:isPlaying() then
        source = bgm
    end

    if source and source:isPlaying() then
        if source == bgm then
            screen.music.track = "t1"
        else
            for name, track in pairs(audio or {}) do
                if track.audio == source then
                    screen.music.track = name
                    break
                end
            end
        end
        screen.music.position = source:tell()
        screen.music.volume = source:getVolume()
    end

    local stateModule = rawget(_G, "state")
    local activeSubstate = stateModule and stateModule.currentSubstate()
    if activeSubstate and activeSubstate == poemGameState then
        screen.substate = {
            kind = "poemgame",
            data = {
                transition = activeSubstate.transition,
                chapter = activeSubstate.chapter,
                playthrough = activeSubstate.playthrough,
                progress = activeSubstate.progress,
                totalWords = activeSubstate.totalWords,
                selected = activeSubstate.selected,
                mouseSelected = activeSubstate.mouseSelected,
                finished = activeSubstate.finished,
                intro = activeSubstate.intro,
                oldStopDialogue = activeSubstate.oldStopDialogue,
                availableWords = copySaveTable(activeSubstate.availableWords),
                options = copySaveTable(activeSubstate.options),
                scores = copySaveTable(activeSubstate.scores),
                allowSkipping = config.allow_skipping,
                allowSkippingGlobal = allow_skipping,
                stickers = {},
            },
        }
        for index, sticker in ipairs(activeSubstate.stickers or {}) do
            screen.substate.data.stickers[index] = { hop = sticker.hop }
        end
    elseif activeSubstate and activeSubstate == poemReaderState then
        screen.substate = {
            kind = "poem",
            poem = copySaveTable(activeSubstate.poem),
            options = copySaveTable(activeSubstate.options),
            scroll = activeSubstate.scroll,
            dismissed = activeSubstate.dismissed,
        }
    end

    screen.callStack = {}
    for index, frame in ipairs(callStack) do
        screen.callStack[index] = {
            label = frame.label and frame.label.name,
            command = frame.command,
            parameterBindings = copySaveTable(frame.parameterBindings),
            internalBranch = frame.internalBranch,
        }
    end

    if screen.substate
        and lastSubstateStart
        and lastSubstateStart.state == activeSubstate then
        screen.substate.launchLabel = lastSubstateStart.label
        screen.substate.launchCommand = lastSubstateStart.command
    end

    return screen
end

local function restoreSavedCallStack(savedFrames)
    if type(savedFrames) ~= "table" then
        return nil
    end

    local restored = {}
    for index, frame in ipairs(savedFrames) do
        local labelDefinition = type(frame.label) == "string" and labels[frame.label]
        if not labelDefinition
            or type(frame.command) ~= "number"
            or frame.command < 1
            or frame.command > #labelDefinition.commands + 1 then
            return nil
        end

        restored[index] = {
            label = labelDefinition,
            command = frame.command,
            parameterBindings = type(frame.parameterBindings) == "table"
                and frame.parameterBindings or {},
            internalBranch = frame.internalBranch == true,
        }
    end
    return restored
end

local function inferCallStack(labelName)
    local caller
    for _, labelDefinition in pairs(labels) do
        for index, command in ipairs(labelDefinition.commands) do
            if command.type == "call" and command.args[1] == labelName then
                if caller then
                    return {}
                end
                caller = {
                    label = labelDefinition,
                    command = index + 1,
                    parameterBindings = {},
                    internalBranch = false,
                }
            end
        end
    end
    return caller and { caller } or {}
end

local function restoreDialogueMusic(screen)
    local music = screen.music or {}
    if music.track and music.track ~= "" and audio and audio[music.track] then
        _playMusic(music.track)
        local source = getPlayingTrack and getPlayingTrack()
        if source then
            source:seek(music.position or 0)
            source:setVolume(music.volume or bgmVolume or 1)
        end
    elseif _stopMusic then
        _stopMusic({})
    end
end

local function restoreDialogueScreen(screen)
    if type(screen) ~= "table" then
        return
    end

    if screen.background ~= nil then
        if screen.background == "" then
            bg = nil
        else
            local cgsModule = getCgsModule()
            local knownBackground = bgs[screen.background]
                or (cgsModule and cgsModule.images[screen.background])
            if knownBackground and _scene then
                _scene(screen.background)
                if _clearPendingSceneTransition then
                    _clearPendingSceneTransition()
                end
                if screen.background == "y_cg2_bg" and type(bg) == "table" then
                    bg.elapsed = screen.backgroundElapsed or 0
                    if bg.tick then
                        bg:tick(0)
                    end
                end
            else
                print("[Dialogue] Unable to restore saved background: " .. tostring(screen.background))
            end
        end
    end

    if type(getCharacterLayerTables) == "function" then
        for _, characters in pairs(getCharacterLayerTables()) do
            for _, character in pairs(characters) do
                for _, timer in ipairs(character.transformTimers or {}) do
                    Timer.cancel(timer)
                end
                if character.spriteCanvas then
                    character.spriteCanvas:release()
                end
            end
        end
    end
    charsOnScreen = {}
    clearCharacterLayers()
    local savedCharacters = {}
    for who, savedCharacter in pairs(screen.characters or {}) do
        savedCharacters[#savedCharacters + 1] = {
            who = who,
            layer = "master",
            state = savedCharacter,
        }
    end
    for layer, characters in pairs(screen.characterLayers or {}) do
        for who, savedCharacter in pairs(characters) do
            savedCharacters[#savedCharacters + 1] = {
                who = who,
                layer = layer,
                state = savedCharacter,
            }
        end
    end
    table.sort(savedCharacters, function(first, second)
        return (first.state.order or 0) < (second.state.order or 0)
    end)

    for _, saved in ipairs(savedCharacters) do
        local who = saved.who
        local layer = saved.layer
        local savedCharacter = saved.state
        if savedCharacter.outfit then
            _show(who, savedCharacter.outfit, {
                at = "i11",
                zorder = savedCharacter.zorder,
                behind = savedCharacter.behind,
                layer = layer,
            })
            local character = getCharactersOnLayer(layer)[who]
            if character then
                character.at = savedCharacter.at or "i11"
                character.x = savedCharacter.x or character.x
                character.y = savedCharacter.y or character.y
                character.scale = savedCharacter.scale or character.scale
                character.alpha = savedCharacter.alpha or character.alpha
            end
        end
    end

    local cgsModule = getCgsModule()
    if cgsModule and type(screen.cgs) == "table" then
        cgsModule.clear()
        for name, savedItem in pairs(screen.cgs) do
            cgsModule.show(name, {
                at = savedItem.transform,
                zorder = savedItem.zorder,
                layer = savedItem.layer,
            })
            local item = cgsModule.shown[name]
            if item then
                item.elapsed = savedItem.elapsed or 0
                item.alpha = savedItem.alpha or 1
                item.fadeIn = savedItem.fadeIn
                item.hiding = savedItem.hiding
                item.fadeDuration = savedItem.fadeDuration
                item.order = savedItem.order or item.order
                cgsModule.order = math.max(cgsModule.order, item.order)
            end
        end
    end

    bgTransition = nil
    bgTransitionAlpha = 1
    oldBG = nil
    newBG = nil
    bgTransitionMask = nil
    wipeProgress = 0
    stopDialogue = false
end

local function restoreDialogueSubstate(substate)
    if type(substate) ~= "table" then
        return
    end

    local stateModule = rawget(_G, "state")
    if not stateModule then
        return
    end

    if substate.kind == "poemgame" and poemGameState then
        local data = substate.data or {}
        local activeSubstate = stateModule.currentSubstate()
        if activeSubstate ~= poemGameState then
            stateModule.substate(poemGameState, data.transition)
            activeSubstate = stateModule.currentSubstate()
        end
        for _, name in ipairs({
            "transition",
            "chapter",
            "playthrough",
            "progress",
            "totalWords",
            "selected",
            "mouseSelected",
            "finished",
            "intro",
            "oldStopDialogue",
            "availableWords",
            "options",
            "scores",
        }) do
            if data[name] ~= nil then
                activeSubstate[name] = data[name]
            end
        end
        for index, savedSticker in ipairs(data.stickers or {}) do
            if activeSubstate.stickers[index] then
                activeSubstate.stickers[index].hop = savedSticker.hop or 0
            end
        end
        if config then
            config.allow_skipping = data.allowSkipping
        end
        if data.allowSkippingGlobal ~= nil then
            allow_skipping = data.allowSkippingGlobal
        end
    elseif substate.kind == "poem" and poemReaderState then
        local activeSubstate = stateModule.currentSubstate()
        if activeSubstate ~= poemReaderState then
            stateModule.substate(poemReaderState, substate.poem, substate.options)
            activeSubstate = stateModule.currentSubstate()
        end
        activeSubstate.scroll = substate.scroll or 0
        activeSubstate.dismissed = substate.dismissed or false
    end
end

function saveDialogue(savePath)
    savePath = savePath or dialogueSavePath
    if not currentLabel then
        print("[Dialogue] Cannot save: no active dialogue label.")
        return false
    end

    local commandIndex = currentCommand and currentCommandIndex - 1 or currentCommandIndex
    local screen = captureDialogueScreen()
    local records = {
        dialogueSaveHeader,
        table.concat({ "D", encodeHex(currentLabel.name), tostring(commandIndex), "" }, "\t"),
    }

    for name, value in pairs(_G) do
        if type(name) == "string" then
            local valueType = scalarType(value)
            if valueType then
                records[#records + 1] = table.concat({
                    "G",
                    valueType,
                    encodeHex(name),
                    encodeScalar(valueType, value),
                }, "\t")
            else
                records[#records + 1] = table.concat({ "X", encodeHex(name), "", "" }, "\t")
            end
        end
    end

    if type(persistent) == "table" then
        collectTableScalars(persistent, "", records, {}, "P")
    end
    collectTableScalars(screen, "", records, {}, "S")

    local contents = table.concat(records, "\n") .. "\n"
    if not love.filesystem.getInfo("saves") then
        local created, createMessage = love.filesystem.createDirectory("saves")
        if not created then
            print("[Dialogue] Unable to create save directory: " .. tostring(createMessage))
            return false
        end
    end
    local success, message = love.filesystem.write(savePath, contents)
    if not success then
        print("[Dialogue] Unable to save dialogue: " .. tostring(message))
        return false
    end

    savedCallStacks[savePath] = copyCallStack()
    print("[Dialogue] Saved at " .. currentLabel.name .. ":" .. commandIndex .. ".")
    return true
end

function loadDialogue(savePath)
    savePath = savePath or dialogueSavePath
    local contents, message = love.filesystem.read(savePath)
    if not contents then
        print("[Dialogue] Unable to load dialogue: " .. tostring(message))
        return false
    end

    local lines = {}
    for line in contents:gmatch("[^\r\n]+") do
        lines[#lines + 1] = line
    end
    if lines[1] ~= dialogueSaveHeader then
        print("[Dialogue] Unable to load dialogue: save data is invalid.")
        return false
    end

    local labelName
    local commandIndex
    local globalValues = {}
    local nonScalarGlobals = {}
    local persistentValues = {}
    local screenValues = {}

    for index = 2, #lines do
        local kind, field1, field2, field3 = lines[index]:match("^([A-Z])\t([^\t]*)\t([^\t]*)\t(.*)$")
        if kind == "D" then
            labelName = decodeHex(field1)
            commandIndex = tonumber(field2)
        elseif kind == "G" then
            local name = decodeHex(field2)
            local value = decodeScalar(field1, field3)
            if not name or value == nil then
                print("[Dialogue] Unable to load dialogue: save data is invalid.")
                return false
            end
            globalValues[name] = value
        elseif kind == "X" then
            local name = decodeHex(field1)
            if not name then
                print("[Dialogue] Unable to load dialogue: save data is invalid.")
                return false
            end
            nonScalarGlobals[name] = true
        elseif kind == "P" then
            local value = decodeScalar(field1, field3)
            if value == nil then
                print("[Dialogue] Unable to load dialogue: save data is invalid.")
                return false
            end
            local path = decodePersistentPath(field2)
            if not path then
                print("[Dialogue] Unable to load dialogue: save data is invalid.")
                return false
            end
            persistentValues[#persistentValues + 1] = {
                path = path,
                value = value,
            }
        elseif kind == "S" then
            local value = decodeScalar(field1, field3)
            if value == nil then
                print("[Dialogue] Unable to load dialogue: save data is invalid.")
                return false
            end
            local path = decodePersistentPath(field2)
            if not path then
                print("[Dialogue] Unable to load dialogue: save data is invalid.")
                return false
            end
            screenValues[#screenValues + 1] = {
                path = path,
                value = value,
            }
        else
            print("[Dialogue] Unable to load dialogue: save data is invalid.")
            return false
        end
    end

    local labelDefinition = labelName and labels[labelName]
    if not labelDefinition
        or not commandIndex
        or commandIndex < 1
        or commandIndex > #labelDefinition.commands + 1 then
        print("[Dialogue] Unable to load dialogue: save data is invalid.")
        return false
    end
    if not labels["after_load"] then
        print("[Dialogue] Unable to load dialogue: after_load label is unavailable.")
        return false
    end

    local screen = {}
    for _, savedValue in ipairs(screenValues) do
        local target, key = resolveTablePath(screen, savedValue.path, true)
        target[key] = savedValue.value
    end
    local restoredCallStack = restoreSavedCallStack(screen.callStack)
    if screen.callStack ~= nil and not restoredCallStack then
        print("[Dialogue] Unable to load dialogue: saved call stack is invalid.")
        return false
    end
    local loadLabelDefinition = labelDefinition
    local loadCommandIndex = commandIndex
    if screen.substate and screen.substate.launchLabel and screen.substate.launchCommand then
        local launchLabel = labels[screen.substate.launchLabel]
        local launchCommand = screen.substate.launchCommand
        if launchLabel
            and launchCommand >= 1
            and launchCommand <= #launchLabel.commands then
            loadLabelDefinition = launchLabel
            loadCommandIndex = launchCommand
        end
    elseif (labelName == "poem" or labelName == "poem (False)")
        and commandIndex > #labelDefinition.commands then
        loadCommandIndex = 1
    end
    local oldanticheat = anticheat

    local stateModule = rawget(_G, "state")
    if stateModule and stateModule.currentSubstate() then
        stateModule.killSubstate()
    end

    for name in pairs(nonScalarGlobals) do
        if scalarType(rawget(_G, name)) then
            _G[name] = nil
        end
    end
    for name, value in pairs(globalValues) do
        _G[name] = value
    end
    if screen.poemwinnerPresent then
        poemwinner = screen.poemwinner or {}
    end
    if type(persistent) ~= "table" then
        persistent = {}
    end
    for _, savedValue in ipairs(persistentValues) do
        local target, key = resolveTablePath(persistent, savedValue.path, true)
        target[key] = savedValue.value
    end

    anticheat = oldanticheat

    local wasPageTurnSoundSuppressed = pageTurnSoundSuppressed
    pageTurnSoundSuppressed = true

    restoreDialogueScreen(screen)

    dialoguePause = 0
    started = true
    pendingLoadedDialogue = {
        label = loadLabelDefinition,
        commandIndex = loadCommandIndex - 1,
        callStack = savedCallStacks[savePath] and copyCallStack(savedCallStacks[savePath])
            or restoredCallStack
            or inferCallStack(labelName),
    }
    restoreDialogueSubstate(screen.substate)
    restoreDialogueMusic(screen)
    startLabel("after_load")

    pageTurnSoundSuppressed = wasPageTurnSoundSuppressed
    print("[Dialogue] Loaded at " .. labelName .. ":" .. commandIndex .. ".")
    return true
end

function getDialogueMenuBounds()
    local screenWidth = love.graphics.getWidth()
    local fontHeight = mainFont:getHeight()
    local padding = 20
    local width = 400
    local textWidth = width - (padding * 2)
    local rowHeights = {}
    local rowTextHeights = {}
    local rowTexts = {}
    local choiceYs = {}
    local rowsHeight = 0

    for index, choice in ipairs(activeMenu.choices) do
        local _, lines = mainFont:getWrap(choice.text, textWidth)
        if #lines == 0 then
            lines = { "" }
        end
        local textHeight = #lines * fontHeight
        local rowHeight = math.max(fontHeight + 20, textHeight + 20)
        rowHeights[index] = rowHeight
        rowTextHeights[index] = textHeight
        rowTexts[index] = table.concat(lines, "\n")
        choiceYs[index] = rowsHeight
        rowsHeight = rowsHeight + rowHeight
    end

    local height = rowsHeight + (padding * 2)
    local y = (519 - height) / 2 - 2

    return {
        x = (screenWidth - width) / 2,
        y = y,
        width = width,
        height = height,
        padding = padding,
        rowHeights = rowHeights,
        rowTextHeights = rowTextHeights,
        rowTexts = rowTexts,
        choiceYs = choiceYs,
    }
end

function initDialoge()
    curLine = 1

    speed = 100
    shown = true
    windowMode = "auto"

    labels = {}

    currentLabel = nil

    currentCommandIndex = 1

    dialogueQueue = {}

    currentCommand = nil

    waitingForInput = false

    started = false

    finished = false
    controlFlowVersion = 0
    activeMenu = nil
    sayDisplayCallback = nil
    sayDisplayCallbackOptions = {}
    sayDisplayCallbackCharacter = nil
    dialoguePause = 0
    timedTagPause = 0
    dialogueColorSpans = {}
    dialogueItalicSpans = {}
    dialogueSpaceSpans = {}
    dialogueSpeedEvents = {}
    dialoguePauseEvents = {}
    dialogueFastEvents = {}
    dialogueNoWait = false
    dialoguePauseEventIndex = 1
    dialogueSpeedEventIndex = 1
    dialogueFastEventIndex = 1
    callStack = {}
    lastSubstateStart = nil

    nameBox = love.graphics.newImage(
        "gui/namebox.png"
    )

    dialogueBox = love.graphics.newImage(
        "gui/textbox.png"
    )

    dialogueBoxX = (1280 - dialogueBox:getWidth()) / 2
    dialogueBoxY = 519 + 50
    nameBoxX = 350 - (nameBox:getWidth() / 2)
    nameBoxY = dialogueBoxY - nameBox:getHeight()
    dialogueTextY = dialogueBoxY + 62
    nameTextY = nameBoxY + 4

    sayer = DialogueText(
        "",
        nameBox:getWidth() - 6
    )

    sayer.outer = {
        190 / 255,
        93 / 255,
        158 / 255,
    }

    sayer.align = "center"

    sayer.x = nameBoxX + 3
    sayer.y = nameTextY

    text = DialogueText(
        "",
        dialogueBox:getWidth() - 30
    )

    text.font = mainFont
    text.editedFont = love.graphics.newFont("fonts/gui/VerilySerifMono.otf", 24)

    text.x = 268
    text.y = dialogueBoxY + 62
    text.limit = 744

    text.thickness = 1.25

    curChar = 1

    curCharacter = ""

    NewText = ""
    NewTextLength = 0
    dialogueBoxVisible = true
    text.richText = nil
end

function startDialogue()
    if started then
        return
    end

    started = true

    if labels["ch0_main"] then
        startLabel(
            "ch0_main"
        )
    else
        print(
            "[Dialogue] No starting label!"
        )
    end
end

function startLabel(name)
    if not labels[name] then
        print(
            "[Dialogue] Label does not exist: "
                .. tostring(name)
        )

        return false
    end

    currentLabel = labels[name]

    activeMenu = nil
    currentCommandIndex = 1

    dialogueQueue =
        currentLabel.commands

    currentCommand = nil

    waitingForInput = false

    started = true

    nextDialogueCommand()

    return true
end

local choiceIdleBackground = love.graphics.newImage("gui/button/choice_idle_background.png")
local choiceHoverBackground = love.graphics.newImage("gui/button/choice_hover_background.png")
local confirmButtonBackground = love.graphics.newImage("gui/button/idle_background.png")
local confirmButtonHoverBackground = love.graphics.newImage("gui/button/hover_background.png")
local callScreenOverlay = love.graphics.newImage("gui/overlay/confirm.png")
local callScreenFrame = love.graphics.newImage("gui/frame.png")
local consoleFont = love.graphics.newFont("fonts/gui/F25_Bank_Printer.ttf", 18)

local function drawCallScreenFrame(x, y, width, height)
    local sourceWidth = callScreenFrame:getWidth()
    local sourceHeight = callScreenFrame:getHeight()
    local border = 40
    local sourceColumns = { 0, border, sourceWidth - border, sourceWidth }
    local sourceRows = { 0, border, sourceHeight - border, sourceHeight }
    local targetColumns = { x, x + border, x + width - border, x + width }
    local targetRows = { y, y + border, y + height - border, y + height }

    for row = 1, 3 do
        for column = 1, 3 do
            local sourceX = sourceColumns[column]
            local sourceY = sourceRows[row]
            local sourceW = sourceColumns[column + 1] - sourceX
            local sourceH = sourceRows[row + 1] - sourceY
            local targetW = targetColumns[column + 1] - targetColumns[column]
            local targetH = targetRows[row + 1] - targetRows[row]
            local quad = love.graphics.newQuad(
                sourceX,
                sourceY,
                sourceW,
                sourceH,
                sourceWidth,
                sourceHeight
            )
            love.graphics.draw(
                callScreenFrame,
                quad,
                targetColumns[column],
                targetRows[row],
                0,
                targetW / sourceW,
                targetH / sourceH
            )
        end
    end
end

function drawCallScreen()
    if not activeCallScreen then
        return
    end

    local mouseX, mouseY = love.mouse.getPosition()
    mouseX = mouseX * 1280 / love.graphics.getWidth()
    mouseY = mouseY * 720 / love.graphics.getHeight()
    local layout = getCallScreenLayout()
    local yesHovering = mouseX >= layout.buttonX
        and mouseX <= layout.buttonX + layout.buttonWidth
        and mouseY >= layout.buttonY
        and mouseY <= layout.buttonY + layout.buttonHeight
    local noHovering = activeCallScreen.kind == "confirm"
        and mouseX >= layout.noButtonX
        and mouseX <= layout.noButtonX + layout.buttonWidth
        and mouseY >= layout.buttonY
        and mouseY <= layout.buttonY + layout.buttonHeight

    love.graphics.push("all")
    love.graphics.origin()
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(callScreenOverlay, 0, 0, 0, 1280 / callScreenOverlay:getWidth(), 720 / callScreenOverlay:getHeight())
    drawCallScreenFrame(
        layout.panelX,
        layout.panelY,
        layout.panelWidth,
        layout.panelHeight
    )

    love.graphics.setFont(mainFont)
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.printf(
        activeCallScreen.message,
        layout.textX,
        layout.textY,
        layout.textWidth,
        "center"
    )

    local function drawButton(x, label, hovering)
        local buttonBackground = hovering
            and confirmButtonHoverBackground
            or confirmButtonBackground
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(
            buttonBackground,
            x,
            layout.buttonY,
            0,
            layout.buttonWidth / buttonBackground:getWidth(),
            layout.buttonHeight / buttonBackground:getHeight()
        )
        love.graphics.setColor(
            hovering and 204 / 255 or 170 / 255,
            hovering and 102 / 255 or 170 / 255,
            hovering and 153 / 255 or 170 / 255,
            1
        )
        love.graphics.printf(
            label,
            x,
            layout.buttonY + (layout.buttonHeight - mainFont:getHeight()) / 2,
            layout.buttonWidth,
            "center"
        )
    end
    if activeCallScreen.kind == "confirm" then
        drawButton(layout.buttonX, "Yes", yesHovering)
        drawButton(layout.noButtonX, "No", noHovering)
    else
        drawButton(layout.buttonX, "OK", yesHovering)
    end
    love.graphics.pop()
end

function drawConsole()
    if not consoleVisible then
        return
    end

    love.graphics.push("all")
    love.graphics.origin()
    love.graphics.setBlendMode("alpha", "alphamultiply")
    love.graphics.setColor(51 / 255, 51 / 255, 51 / 255, 0.75)
    love.graphics.rectangle("fill", 0, 0, 640, 180)

    love.graphics.setFont(consoleFont)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.print(">", 5, 10)

    if activeConsole and activeConsole.elapsed < activeConsole.typeDuration then
        local visibleCount = math.min(
            utf8Length(activeConsole.command),
            math.floor(activeConsole.elapsed * 30)
        )
        local visibleText = utf8Prefix(activeConsole.command, visibleCount)
        love.graphics.print(visibleText, 30, 10)
        love.graphics.print("_", 30 + consoleFont:getWidth(visibleText), 10)
    else
        love.graphics.print("_", 30, 10)
    end

    for index, output in ipairs(consolehistory or {}) do
        if index > 5 then
            break
        end
        love.graphics.printf(output, 30, 50 + (index - 1) * 22, 440, "left")
    end
    love.graphics.pop()
end

local function drawPassiveMenu()
    if not passiveMenu or passiveMenu.screen ~= "choice" then
        return
    end

    local width = 420
    local spacing = 10
    local rowHeight = mainFont:getHeight() + 20
    local height = #passiveMenu.items * rowHeight
        + math.max(0, #passiveMenu.items - 1) * spacing
    local x = (love.graphics.getWidth() - width) / 2
    local y = 270 - height / 2

    love.graphics.push("all")
    love.graphics.setFont(mainFont)
    for index, item in ipairs(passiveMenu.items) do
        local itemY = y + (index - 1) * (rowHeight + spacing)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(choiceIdleBackground, x, itemY)
        love.graphics.setColor(0, 0, 0, 1)
        love.graphics.printf(
            item.text or item[1] or "",
            x + 20,
            itemY + 8,
            width - 40,
            "center"
        )
    end
    love.graphics.pop()
end

function drawDialogue()
    if not shown then
        return
    end
    if stopDialogue then
        return
    end

    love.graphics.setColor(
        1,
        1,
        1
    )

    if dialogueBoxVisible then
        if sayer.text ~= "" then
            love.graphics.draw(
                nameBox,
                nameBoxX,
                nameBoxY
            )
        end

        love.graphics.draw(
            dialogueBox,
            dialogueBoxX,
            dialogueBoxY
        )

        sayer:draw()
        text:draw()
    end

    if activeMenu then
        local panel = getDialogueMenuBounds()
        local previousFont = love.graphics.getFont()
        love.graphics.setFont(mainFont)

        for index, choice in ipairs(activeMenu.choices) do
            local choiceY = panel.y + panel.padding + panel.choiceYs[index]
            local rowHeight = panel.rowHeights[index]
            local backgroundHeight = choiceIdleBackground:getHeight()
                + rowHeight - mainFont:getHeight() - 20
            love.graphics.draw(
                choiceIdleBackground,
                panel.x + panel.padding,
                choiceY,
                0,
                1,
                backgroundHeight / choiceIdleBackground:getHeight()
            )
            if index == activeMenu.selected then
                love.graphics.draw(
                    choiceHoverBackground,
                    panel.x + panel.padding,
                    choiceY,
                    0,
                    1,
                    backgroundHeight / choiceHoverBackground:getHeight()
                )
            end

            love.graphics.setColor(0, 0, 0)
            love.graphics.printf(
                panel.rowTexts[index],
                panel.x + panel.padding,
                choiceY + 8 + math.max(
                    0,
                    (rowHeight - 20 - panel.rowTextHeights[index]) / 2
                ),
                panel.width - (panel.padding * 2),
                "center"
            )
            love.graphics.setColor(1, 1, 1)
        end
        love.graphics.setFont(previousFont)
    end

    drawPassiveMenu()
end
