local cgs = {
    images = {},
    shown = {},
    order = 0,
}

local function loadImage(path)
    return love.graphics.newImage("images/cg/" .. path .. ".png")
end

local staticNames = {
    "y_cg2_base",
    "y_cg2_nochoc",
    "y_cg2_details",
    "y_cg2_exp2",
    "y_cg2_exp3",
    "y_cg2_dust1",
    "y_cg2_dust2",
    "y_cg2_dust3",
    "y_cg2_dust4",
    "n_cg1_bg",
    "n_cg1_base",
    "n_cg1_exp1",
    "n_cg1_exp2",
    "n_cg1_exp3",
    "n_cg1_exp4",
    "n_cg1_exp5",
    "n_cg2_bg",
    "n_cg2_base",
    "n_cg2_exp1",
    "n_cg2_exp2",
    "n_cg3_base",
    "n_cg3_cake",
    "n_cg3_exp1",
    "n_cg3_exp2",
    "y_cg1_base",
    "y_cg1_exp1",
    "y_cg1_exp2",
    "y_cg1_exp3",
    "y_cg3_base",
    "y_cg3_exp1",
    "s_cg1",
    "s_cg2_base1",
    "s_cg2_base2",
    "s_cg2_exp1",
    "s_cg2_exp2",
    "s_cg2_exp3",
    "s_cg3",
    "s_kill_bg",
    "s_kill",
    "s_kill_bg2",
    "s_kill2",
}

local assets = {}
for _, name in ipairs(staticNames) do
    assets[name] = loadImage(name)
    cgs.images[name] = assets[name]
end

local function renderCanvas(canvas, drawContents)
    love.graphics.push("all")
    love.graphics.origin()
    love.graphics.setCanvas(canvas)
    love.graphics.clear(0, 0, 0, 0)
    love.graphics.setBlendMode("alpha", "alphamultiply")
    love.graphics.setColor(1, 1, 1, 1)
    drawContents()
    love.graphics.pop()
end

local function imageDimensions(image)
    return image:getWidth(), image:getHeight()
end

local function drawFullScreen(image, alpha)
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

local yCg2Frame1 = loadImage("y_cg2_bg1")
local yCg2Frame2 = loadImage("y_cg2_bg2")

local function yuriCg2Background()
    local background = {
        canvas = love.graphics.newCanvas(1280, 720),
        elapsed = 0,
    }

    function background:getWidth()
        return 1280
    end

    function background:getHeight()
        return 720
    end

    function background:draw(alpha)
        love.graphics.setColor(1, 1, 1, alpha or 1)
        love.graphics.draw(self.canvas, 0, 0)
    end

    function background:tick(dt)
        self.elapsed = (self.elapsed + dt) % 11
        local fromImage = yCg2Frame1
        local toImage
        local alpha = 0

        if self.elapsed >= 6 and self.elapsed < 7 then
            toImage = yCg2Frame2
            alpha = self.elapsed - 6
        elseif self.elapsed >= 7 and self.elapsed < 9 then
            fromImage = yCg2Frame2
        elseif self.elapsed >= 9 and self.elapsed < 10 then
            fromImage = yCg2Frame2
            toImage = yCg2Frame1
            alpha = self.elapsed - 9
        end

        renderCanvas(self.canvas, function()
            drawFullScreen(fromImage)
            if toImage then
                drawFullScreen(toImage, alpha)
            end
        end)
    end

    background:tick(0)
    return background
end

cgs.images.y_cg2_bg = yuriCg2Background

local function makeAnimatedImage(name, alphaAt, offsetAt)
    local displayable = {
        image = assets[name],
        elapsed = 0,
    }

    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
    end

    function displayable:draw(alpha)
        local opacity = alphaAt(self.elapsed)
        local x, y = 0, 0
        if offsetAt then
            x, y = offsetAt(self.elapsed)
        end
        love.graphics.setColor(1, 1, 1, (alpha or 1) * opacity)
        love.graphics.draw(self.image, x, y)
        love.graphics.setColor(1, 1, 1, 1)
    end

    return displayable
end

local function detailsAlpha(elapsed)
    local phase = elapsed % 9
    if phase < 6 then
        return 1
    end
    if phase < 7 then
        return 1 - 0.65 * (phase - 6)
    end
    if phase < 8 then
        return 0.35
    end
    return 0.35 + 0.65 * (phase - 8)
end

local dustHoldTimes = {
    y_cg2_dust1 = 10,
    y_cg2_dust2 = 28,
    y_cg2_dust3 = 13,
    y_cg2_dust4 = 15,
}

for name, holdTime in pairs(dustHoldTimes) do
    local imageName, imageHoldTime = name, holdTime
    cgs.images[imageName] = function()
        local function alphaAt(elapsed)
            local basePhase = elapsed % 9
            local baseAlpha
            if basePhase < 6 then
                baseAlpha = 1
            elseif basePhase < 7 then
                baseAlpha = 1 - 0.65 * (basePhase - 6)
            elseif basePhase < 8 then
                baseAlpha = 0.35
            else
                baseAlpha = 0.35 + 0.65 * (basePhase - 8)
            end

            local fadePeriod = imageHoldTime + 4
            local fadePhase = elapsed % fadePeriod
            local fadeAlpha = fadePhase < 2 and fadePhase / 2
                or fadePhase < 2 + imageHoldTime and 1
                or 1 - (fadePhase - 2 - imageHoldTime) / 2
            return baseAlpha * fadeAlpha
        end

        local function offsetAt(elapsed)
            local progress = (elapsed % imageHoldTime) / imageHoldTime
            return 100 - 200 * progress, -100 + 200 * progress
        end

        return makeAnimatedImage(imageName, alphaAt, offsetAt)
    end
end

cgs.images.y_cg2_details = function()
    return makeAnimatedImage("y_cg2_details", detailsAlpha)
end

local rectSpecs = {
    n_rects1 = { count = 12, areaWidth = 30, areaHeight = 30, x = 899, y = 350, width = 34, height = 34 },
    n_rects2 = { count = 12, areaWidth = 30, areaHeight = 24, x = 749, y = 430, width = 34, height = 34 },
    n_rects3 = { count = 4, areaWidth = 15, areaHeight = 5, x = 764, y = 490, width = 30, height = 20 },
}
assets.n_cg1b = loadImage("n_cg1b")

local function randomizeRects(cluster)
    for index = 1, cluster.spec.count do
        cluster.rects[index] = {
            x = (love.math.random() - 0.5) * cluster.spec.areaWidth * 2,
            y = (love.math.random() - 0.5) * cluster.spec.areaHeight * 2,
            width = love.math.random() * cluster.spec.areaWidth / 2,
            height = love.math.random() * cluster.spec.areaHeight / 2,
        }
    end
end

local function rectCluster(name)
    local cluster = {
        spec = rectSpecs[name],
        rects = {},
    }

    function cluster:tick()
        randomizeRects(self)
    end

    function cluster:drawAt(x, y, width, height)
        local spec = self.spec
        local scaleX = width / (spec.areaWidth * 2)
        local scaleY = height / (spec.areaHeight * 2)

        love.graphics.setColor(0, 0, 0, 1)
        for _, rect in ipairs(self.rects) do
            love.graphics.rectangle(
                "fill",
                x + width / 2 + rect.x * scaleX,
                y + height / 2 + rect.y * scaleY,
                rect.width * scaleX,
                rect.height * scaleY
            )
        end
        love.graphics.setColor(1, 1, 1, 1)
    end

    function cluster:draw(alpha)
        love.graphics.setColor(1, 1, 1, alpha or 1)
        self:drawAt(self.spec.x, self.spec.y, self.spec.width, self.spec.height)
    end

    randomizeRects(cluster)
    return cluster
end

for name in pairs(rectSpecs) do
    cgs.images[name] = function()
        return rectCluster(name)
    end
end

cgs.images.n_cg1b = function()
    local base = assets.n_cg1b
    local clusters = {
        { image = rectCluster("n_rects1"), x = 882, y = 325, width = 34, height = 34 },
        { image = rectCluster("n_rects2"), x = 732, y = 400, width = 34, height = 34 },
        { image = rectCluster("n_rects3"), x = 850, y = 475, width = 30, height = 20 },
    }
    local composite = {}

    function composite:tick()
        for _, item in ipairs(clusters) do
            item.image:tick()
        end
    end

    function composite:draw(alpha)
        love.graphics.setColor(1, 1, 1, alpha or 1)
        love.graphics.draw(base, 0, 0)
        for _, item in ipairs(clusters) do
            item.image:drawAt(item.x, item.y, item.width, item.height)
        end
        love.graphics.setColor(1, 1, 1, 1)
    end

    return composite
end

local yKillFrames = {
    { threshold = 1380, image = loadImage("y_kill/3a") },
    { threshold = 1180, image = loadImage("y_kill/3c") },
    { threshold = 1120, image = loadImage("y_kill/3b") },
    { threshold = 920, image = loadImage("y_kill/3a") },
    { threshold = 720, image = loadImage("y_kill/2c") },
    { threshold = 660, image = loadImage("y_kill/2b") },
    { threshold = 460, image = loadImage("y_kill/2a") },
    { threshold = 260, image = loadImage("y_kill/1c") },
    { threshold = 200, image = loadImage("y_kill/1b") },
}
local yKillDefault = loadImage("y_kill/1a")

cgs.images.y_kill = function()
    local displayable = {}

    function displayable:draw(alpha)
        local killCount = persistent.yuri_kill or 0
        local image = yKillDefault
        for _, frame in ipairs(yKillFrames) do
            if killCount >= frame.threshold then
                image = frame.image
                break
            end
        end
        love.graphics.setColor(1, 1, 1, alpha or 1)
        love.graphics.draw(image, 0, 0)
        love.graphics.setColor(1, 1, 1, 1)
    end

    return displayable
end

local function interpolateSequence(elapsed, targets, durations, easeInLast)
    local cycle = 0
    for _, duration in ipairs(durations) do
        cycle = cycle + duration
    end

    local time = elapsed % cycle
    for index, duration in ipairs(durations) do
        if time <= duration then
            local amount = time / duration
            if easeInLast and index == #durations then
                amount = amount ^ 3
            else
                amount = amount * amount * (3 - 2 * amount)
            end
            return targets[index] + (targets[index + 1] - targets[index]) * amount
        end
        time = time - duration
    end
    return targets[1]
end

local function dizzyOffsets(elapsed, multiplier, duration)
    local horizontalTargets = {
        0,
        10 * multiplier,
        5 * multiplier,
        -5 * multiplier,
        -3 * multiplier,
        -10 * multiplier,
        0,
        5 * multiplier,
        0,
    }
    local horizontalDurations = {
        0.75 * duration,
        0.75 * duration,
        0.75 * duration,
        0.75 * duration,
        0.75 * duration,
        0.75 * duration,
        0.75 * duration,
        0.75 * duration,
    }
    local verticalTargets = { 0, 5 * multiplier, -5 * multiplier, 0 }
    local verticalDurations = { duration, 2 * duration, duration }

    return
        interpolateSequence(elapsed, horizontalTargets, horizontalDurations),
        interpolateSequence(elapsed, verticalTargets, verticalDurations, true)
end

local function pulseAlpha(elapsed, values)
    local duration = 0.25
    local step = math.floor(elapsed / duration) % #values + 1
    local amount = (elapsed % duration) / duration
    local nextStep = step % #values + 1
    return values[step] + (values[nextStep] - values[step]) * amount
end

local function zoomedKillImage(imageName, xAlign, yAlign, alphaPulse, dizzyMultiplier)
    local image = cgs.images[imageName]
    local displayable = { elapsed = 0 }

    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
    end

    function displayable:draw(alpha)
        local xOffset, yOffset = dizzyOffsets(self.elapsed, dizzyMultiplier, 1)
        local scale = 2
        local width, height = imageDimensions(image)
        local x = (1280 - width * scale) * xAlign + xOffset
        local y = (720 - height * scale) * yAlign + yOffset
        local opacity = alphaPulse and pulseAlpha(self.elapsed, alphaPulse) or 1

        love.graphics.setColor(1, 1, 1, (alpha or 1) * opacity)
        love.graphics.draw(image, x, y, 0, scale, scale)
        love.graphics.setColor(1, 1, 1, 1)
    end

    return displayable
end

cgs.images.s_kill_bg_zoom = function()
    return zoomedKillImage("s_kill_bg", 0.2, 0.3, nil, 0.25)
end
cgs.images.s_kill_zoom = function()
    return zoomedKillImage("s_kill", 0.5, 0.05, nil, 1)
end
cgs.images.s_kill_bg2_zoom = function()
    return zoomedKillImage("s_kill_bg2", 0.2, 0.3, { 0.2, 0.2, 0.25, 0.2, 0.3, 0.25, 0.35, 0.3, 0.35, 0.2 }, 0.25)
end
cgs.images.s_kill2_zoom = function()
    return zoomedKillImage("s_kill2", 0.5, 0.05, { 0.3, 0.3, 0.4, 0.3, 0.5, 0.4, 0.6, 0.5, 0.6, 0.4 }, 1)
end

local sceneNames = {
    n_cg1_bg = true,
    n_cg2_bg = true,
    n_cg3_base = true,
    s_cg1 = true,
    s_cg2_base1 = true,
    s_cg3 = true,
    y_cg1_base = true,
    y_cg2_bg = true,
    y_cg3_base = true,
}

local fadeInImages = {
    y_cg2_exp2 = true,
    y_cg2_exp3 = true,
}

local fadeOutImages = {
    y_cg2_nochoc = true,
    y_cg2_exp2 = true,
    y_cg2_exp3 = true,
}

local function createDisplayable(name)
    local definition = cgs.images[name]
    if type(definition) == "function" then
        return definition()
    end
    return definition
end

function cgs.hasImage(name)
    return cgs.images[name] ~= nil
end

function cgs.sceneBackground(name)
    if not sceneNames[name] then
        return nil
    end
    return createDisplayable(name)
end

function cgs.texture(displayable)
    if type(displayable) == "table" and displayable.canvas then
        return displayable.canvas
    end
    return displayable
end

function cgs.show(name, options)
    options = options or {}
    cgs.order = cgs.order + 1
    local fadeIn = options.at == "cgfade" or fadeInImages[name]
    cgs.shown[name] = {
        displayable = createDisplayable(name),
        alpha = options.alpha == nil and (fadeIn and 0 or 1) or options.alpha,
        fadeIn = fadeIn and 0.5 or nil,
        transform = options.at,
        zorder = options.zorder or 0,
        layer = options.layer or "master",
        elapsed = 0,
        order = cgs.order,
        settings = options,
    }
end

function cgs.hide(name, callback)
    local item = cgs.shown[name]
    if not item then
        return false
    end

    local fadeOut = fadeOutImages[name] and 0.5 or 0
    if fadeOut > 0 then
        item.settings.alpha = nil
        item.hiding = true
        item.fadeDuration = fadeOut
        item.callback = callback
    else
        cgs.shown[name] = nil
        if callback then
            callback()
        end
    end
    return true
end

function cgs.clear(layer)
    if not layer then
        cgs.shown = {}
        return
    end

    for name, item in pairs(cgs.shown) do
        if (item.layer or "master") == layer then
            cgs.shown[name] = nil
        end
    end
end

function cgs.update(dt)
    for name, item in pairs(cgs.shown) do
        item.elapsed = item.elapsed + dt
        if type(item.displayable) == "table" and item.displayable.tick then
            item.displayable:tick(dt)
        end

        if item.fadeIn then
            item.fadeIn = math.max(0, item.fadeIn - dt)
            item.alpha = 1 - item.fadeIn / 0.5
        end

        if item.hiding then
            item.fadeDuration = math.max(0, item.fadeDuration - dt)
            item.alpha = math.max(0, item.fadeDuration / 0.5)
            if item.fadeDuration == 0 then
                cgs.shown[name] = nil
                if item.callback then
                    item.callback()
                end
            end
        end
    end
end

local function drawStaticImage(image, alpha, transform, elapsed)
    local scale = 1
    local xAlign, yAlign = 0, 0
    local xOffset, yOffset = 0, 0
    local opacity = alpha

    if transform == "s_kill_bg_start" then
        scale = 1.1 - 0.1 * math.min(elapsed / 4, 1)
        xAlign, yAlign = 0.5, 0.5
    elseif transform == "s_kill_start" then
        local progress = math.min(elapsed / 4, 1)
        scale = 0.8 - 0.05 * progress
        xAlign = 0.3 + 0.015 * progress
        yAlign = 0.25
        yOffset = 10 * progress
    elseif transform == "s_kill_zoom_trans" then
        scale = 2
        xAlign, yAlign = 0.5, 0.05
        if elapsed > 0.5 then
            xOffset, yOffset = dizzyOffsets(elapsed - 0.5, 1, 1)
        end
        opacity = opacity * 0.5
    end

    local width, height = imageDimensions(image)
    local x = (1280 - width * scale) * xAlign + xOffset
    local y = (720 - height * scale) * yAlign + yOffset
    love.graphics.setColor(1, 1, 1, opacity)
    love.graphics.draw(image, x, y, 0, scale, scale)
    love.graphics.setColor(1, 1, 1, 1)
end

function cgs.draw(layer)
    local items = {}
    for _, item in pairs(cgs.shown) do
        if layer == "front" then
            if item.layer == "front" then
                items[#items + 1] = item
            end
        elseif item.layer ~= "front" then
            items[#items + 1] = item
        end
    end

    table.sort(items, function(a, b)
        if a.zorder ~= b.zorder then
            return a.zorder < b.zorder
        end
        return a.order < b.order
    end)

    for _, item in ipairs(items) do
        local displayable = item.displayable
        if type(displayable) == "table" and displayable.draw then
            displayable:draw(item.settings.alpha == nil and item.alpha or item.settings.alpha)
        else
            drawStaticImage(
                displayable,
                item.settings.alpha == nil and item.alpha or item.settings.alpha,
                item.transform,
                item.elapsed or 0
            )
        end
    end
end

cgs.transforms = {
    s_kill_bg_start = true,
    s_kill_start = true,
    s_kill_zoom_trans = true,
    dizzy = dizzyOffsets,
}

return cgs
