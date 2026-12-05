sayers = {
    s = "???",
    y = "???",
    m = "???",
    n = "???",
    mc = persistent.playername,
    ny = "Nat & Yuri",
    narrator = "",
}

outfits = {
    sayori = {},
    yuri = {},
    monika = {},
    natsuki = {},
}

n_poemappeal = { [0] = 0, 0, 0, 0 }
s_poemappeal = { [0] = 0, 0, 0, 0 }
y_poemappeal = { [0] = 0, 0, 0, 0 }
m_poemappeal = { [0] = 0, 0, 0, 0 }
m_appeal = 0

anticheat = 0

-- function translations
renpy = {
    random = {
        randint = function(min, max)
            return love.math.random(min, max)
        end,
        random = function()
            return love.math.random()
        end,
    },
    save_persistent = function()
        savePersistent()
    end,
}

function delete_all_saves()
    for page = 1, 9 do
        for slot = 1, 6 do
            local path = string.format("saves/page%d_slot%d", page, slot)
            for _, suffix in ipairs({ "", ".meta", ".png" }) do
                local savePath = path .. suffix
                if love.filesystem.getInfo(savePath) then
                    local removed, message = love.filesystem.remove(savePath)
                    if not removed then
                        print("[Save] Unable to delete " .. savePath .. ": " .. tostring(message))
                    end
                end
            end
        end
    end
end

local utf8 = require "utf8"
function glitchtext(length)
    local nonunicode = "¡¢£¤¥¦§¨©ª«¬®¯°±²³´µ¶·¸¹º»¼½¾¿ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÕÖ×ØÙÚÛÜÝÞßàáâãäåæçèéêëìíîïðñòóôõö÷øùúûüýþÿĀāĂăĄąĆćĈĉĊċČčĎďĐđĒēĔĕĖėĘęĚěĜĝĞğĠġĢģĤĥĦħĨĩĪīĬĭĮįİıĲĳĴĵĶķĸĹĺĻļĽľĿŀŁłŃńŅņŇňŉŊŋŌōŎŏŐőŒœŔŕŖŗŘřŚśŜŝŞşŠšŢţŤťŦŧŨũŪūŬŭŮůŰűŲųŴŵŶŷŸŹźŻżŽž"
    local characters = {}
    for _, codepoint in utf8.codes(nonunicode) do
        characters[#characters + 1] = utf8.char(codepoint)
    end

    local result = {}
    for _ = 1, length do
        result[#result + 1] = characters[love.math.random(1, #characters)]
    end
    return table.concat(result)
end

local cgs = require "modules.cgs"

local function solidColorImage(hexColor)
    local red = tonumber(hexColor:sub(2, 3), 16) / 255
    local green = tonumber(hexColor:sub(4, 5), 16) / 255
    local blue = tonumber(hexColor:sub(6, 7), 16) / 255
    local alpha = hexColor:len() == 9
        and tonumber(hexColor:sub(8, 9), 16) / 255
        or 1
    local data = love.image.newImageData(1, 1)
    data:setPixel(0, 0, red, green, blue, alpha)
    return love.graphics.newImage(data)
end

local function liveTile(path)
    local tile = love.graphics.newImage(path)
    local canvas = love.graphics.newCanvas(1280, 720)
    love.graphics.push("all")
    love.graphics.origin()
    love.graphics.setCanvas(canvas)
    love.graphics.clear(0, 0, 0, 0)
    for y = 0, 720, tile:getHeight() do
        for x = 0, 1280, tile:getWidth() do
            love.graphics.draw(tile, x, y)
        end
    end
    love.graphics.pop()
    return canvas
end

local black = solidColorImage("#000000")
local imageDisplayables = {}
local shownImageDisplayables = {}
local imageDisplayableOrder = 0
local layerTransforms = {}

function registerImageDisplayable(name, displayable)
    assert(type(name) == "string" and name ~= "", "image displayable name is required")
    assert(
        type(displayable) == "function" or type(displayable) == "userdata" or type(displayable) == "table",
        "image displayable must be a factory, image, or drawable"
    )
    imageDisplayables[name] = displayable
end

function getLayerTransform(layer)
    layer = layer or "master"
    layerTransforms[layer] = layerTransforms[layer] or {
        zoom = 1,
        xalign = 0.5,
        yalign = 0.5,
        xoffset = 0,
        yoffset = 0,
        rotation = 0,
    }
    return layerTransforms[layer]
end

function resetLayerTransform(layer)
    layerTransforms[layer] = {
        zoom = 1,
        xalign = 0.5,
        yalign = 0.5,
        xoffset = 0,
        yoffset = 0,
        rotation = 0,
    }
    return layerTransforms[layer]
end

function applyLayerTransform(layer)
    local transform = layerTransforms[layer]
    if not transform then
        return
    end

    local anchorX = (transform.xalign or 0.5) * 1280
    local anchorY = (transform.yalign or 0.5) * 720
    love.graphics.translate(anchorX + (transform.xoffset or 0), anchorY + (transform.yoffset or 0))
    love.graphics.rotate(math.rad(transform.rotation or 0))
    love.graphics.scale(transform.zoomX or transform.zoom or 1, transform.zoomY or transform.zoom or 1)
    love.graphics.translate(-anchorX, -anchorY)
end

bgs = {}
bgs["black"] = black
bgs["dark"] = solidColorImage("#000000e4")
bgs["darkred"] = solidColorImage("#110000c8")
bgs["white"] = solidColorImage("#ffffff")
bgs["splash"] = love.graphics.newImage("images/bg/splash.png")
bgs["end"] = love.graphics.newImage("gui/end.png")
bgs["residential_day"] = love.graphics.newImage("images/bg/residential.png")
bgs["class_day"] = love.graphics.newImage("images/bg/class.png")
bgs["club_day"] = love.graphics.newImage("images/bg/club.png")
bgs["corridor"] = love.graphics.newImage("images/bg/corridor.png")
bgs["closet"] = love.graphics.newImage("images/bg/closet.png")
bgs["bedroom"] = love.graphics.newImage("images/bg/bedroom.png")
bgs["sayori_bedroom"] = love.graphics.newImage("images/bg/sayori_bedroom.png")
bgs["house"] = love.graphics.newImage("images/bg/house.png")
bgs["kitchen"] = love.graphics.newImage("images/bg/kitchen.png")
bgs["notebook"] = love.graphics.newImage("images/bg/notebook.png")
bgs["notebook-glitch"] = love.graphics.newImage("images/bg/notebook-glitch.png")
bgs["glitch"] = liveTile("images/bg/glitch.jpg")
local clubSkill = love.graphics.newImage("images/bg/club-skill.png")

local backgroundResolvers = {
    club_day2 = function()
        return love.math.random(1, 6) == 1 and clubSkill or bgs["club_day"]
    end,
}

for name, image in pairs(bgs) do
    imageDisplayables[name] = image
end
imageDisplayables.club_day2 = backgroundResolvers.club_day2

local glitchFrames = {
    love.graphics.newImage("images/bg/glitch-red.png"),
    love.graphics.newImage("images/bg/glitch-green.png"),
    love.graphics.newImage("images/bg/glitch-blue.png"),
}
local glitchOffsets = { 0, 10, 20, 35, -10, -20, -30 }

local function glitchImage(repeatingPulse)
    local displayable = {
        elapsed = 0,
        offsetElapsed = 0,
        frameIndex = 1,
        xOffset = 0,
        alpha = repeatingPulse and 0.6 or 0.7,
    }

    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
        self.offsetElapsed = self.offsetElapsed + dt
        self.frameIndex = math.floor(self.elapsed / 0.1) % #glitchFrames + 1

        while self.offsetElapsed >= 0.01 do
            self.offsetElapsed = self.offsetElapsed - 0.01
            self.xOffset = glitchOffsets[love.math.random(1, #glitchOffsets)]
        end

        if repeatingPulse then
            local phase = self.elapsed % 1.15
            if phase < 0.15 then
                self.alpha = 0.6 - 0.5 * (phase / 0.15)
            elseif phase < 0.35 then
                self.alpha = 0.1
            elseif phase < 0.5 then
                self.alpha = 0.6 - 0.5 * ((phase - 0.35) / 0.15)
            elseif phase < 0.7 then
                self.alpha = 0.1
            else
                self.alpha = 0.7 * (1 - (phase - 0.7) / 0.45)
            end
        else
            self.alpha = math.max(0, 0.7 * (1 - self.elapsed / 0.45))
        end
    end

    function displayable:draw(alpha)
        local image = glitchFrames[self.frameIndex]
        local scale = 2.5
        local tileWidth = image:getWidth() * scale
        local tileHeight = image:getHeight() * scale
        local yOffset = 720 * (1 - (self.elapsed % 0.5) / 0.5)

        love.graphics.push("all")
        love.graphics.setScissor(0, 0, 1280, 720)
        love.graphics.setColor(1, 1, 1, (alpha or 1) * self.alpha)
        for y = -2 * tileHeight + yOffset, 720, tileHeight do
            for x = -tileWidth + self.xOffset, 1280, tileWidth do
                love.graphics.draw(image, x, y, 0, scale, scale)
            end
        end
        love.graphics.pop()
    end

    return displayable
end

imageDisplayables.glitch_color = function()
    return glitchImage(true)
end
imageDisplayables.glitch_color2 = function()
    return glitchImage(false)
end

local noiseFrames = {
    love.graphics.newImage("images/bg/noise1.jpg"),
    love.graphics.newImage("images/bg/noise2.jpg"),
    love.graphics.newImage("images/bg/noise3.jpg"),
    love.graphics.newImage("images/bg/noise4.jpg"),
}
local vignetteImage = love.graphics.newImage("images/bg/vignette.png")

local function transformArgument(transform, name)
    if type(transform) == "function" then
        transform = transform()
    end
    if type(transform) ~= "string" then
        return nil
    end
    local value = transform:match("^" .. name .. "%(([%+%-]?[%d%.]+)%)$")
    return tonumber(value)
end

local splashGlitchImage = love.graphics.newImage("images/bg/splash-glitch.png")
local menuBackgroundImage = love.graphics.newImage("gui/menu_bg.png")
local exceptionTitleFont = love.graphics.newFont(40)
local exceptionBodyFont = love.graphics.newFont(20)
local menuArtImages = {
    m = love.graphics.newImage("gui/menu_art_m.png"),
    n = love.graphics.newImage("gui/menu_art_n.png"),
    y = love.graphics.newImage("gui/menu_art_y.png"),
}

function screenshot_srf(callback)
    if callback then
        assert(type(callback) == "function", "screenshot_srf callback must be a function")
        love.graphics.captureScreenshot(callback)
        return
    end

    assert(screenshotCanvas, "screenshot_srf is unavailable before the first game frame")
    return screenshotCanvas:newImageData()
end

local function drawFullScreen(image, alpha, x, y)
    love.graphics.push("all")
    love.graphics.setColor(1, 1, 1, alpha or 1)
    love.graphics.draw(
        image,
        x or 0,
        y or 0,
        0,
        1280 / image:getWidth(),
        720 / image:getHeight()
    )
    love.graphics.pop()
end

local function fadingImage(image, targetAlpha, duration)
    local displayable = { elapsed = 0 }

    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
    end

    function displayable:draw(alpha)
        drawFullScreen(image, (alpha or 1) * targetAlpha
            * math.min(self.elapsed / duration, 1))
    end

    return displayable
end

imageDisplayables.noise = function(settings)
    settings = settings or {}
    local displayable = { elapsed = 0 }
    local fadeDelay = transformArgument(settings.at, "noisefade")

    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
    end

    function displayable:draw(alpha)
        local image = noiseFrames[math.floor(self.elapsed / 0.1) % #noiseFrames + 1]
        local opacity
        if fadeDelay then
            opacity = 0.4 * math.max(0, math.min((self.elapsed - fadeDelay) / 5, 1))
        else
            opacity = 0.25 * math.min(self.elapsed / 3, 1)
        end
        drawFullScreen(image, (alpha or 1) * opacity)
    end

    return displayable
end

imageDisplayables.solid_ff0000 = solidColorImage("#ff0000")
imageDisplayables.solid_440000 = solidColorImage("#440000")
local veinMask = love.graphics.newImage("images/bg/veinmask.png")
local veinMaskAlt = love.graphics.newImage("images/bg/veinmaskb.png")
imageDisplayables.veins = function()
    local displayable = { elapsed = 0 }

    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
    end

    function displayable:draw(alpha)
        local pulse = (math.sin(self.elapsed * math.pi * 0.5) + 1) * 0.05 + 0.1
        drawFullScreen(veinMask, (alpha or 1) * pulse)
        drawFullScreen(veinMaskAlt, (alpha or 1) * (0.2 - pulse))
    end

    return displayable
end

imageDisplayables.noise_overlay = function()
    local displayable = { elapsed = 0 }

    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
    end

    function displayable:draw(alpha)
        local image = noiseFrames[math.floor(self.elapsed / 0.1) % #noiseFrames + 1]
        drawFullScreen(image, alpha)
    end

    return displayable
end

imageDisplayables.noise_fade = function()
    local displayable = { elapsed = 0 }

    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
    end

    function displayable:draw(alpha)
        local image = noiseFrames[math.floor(self.elapsed / 0.1) % #noiseFrames + 1]
        drawFullScreen(image, (alpha or 1) * 0.1 * math.min(self.elapsed / 20, 1))
    end

    return displayable
end

imageDisplayables.darkred_fade = function()
    local displayable = { elapsed = 0 }

    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
    end

    function displayable:draw(alpha)
        drawFullScreen(bgs.darkred, (alpha or 1) * math.min(self.elapsed / 20, 1))
    end

    return displayable
end

imageDisplayables.club_day_scroll = function()
    local displayable = { elapsed = 0 }

    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
    end

    function displayable:draw(alpha)
        local image = bgs.club_day
        local offset = -(self.elapsed % 5.25) / 5.25 * 720
        local scaleX = 1280 / image:getWidth()
        local scaleY = 720 / image:getHeight()
        love.graphics.push("all")
        love.graphics.setColor(1, 1, 1, alpha or 1)
        love.graphics.draw(image, 0, offset, 0, scaleX, scaleY)
        love.graphics.draw(image, 0, offset + 720, 0, scaleX, scaleY)
        love.graphics.pop()
    end

    return displayable
end

imageDisplayables.vignette = function(settings)
    settings = settings or {}
    local fadeDelay = transformArgument(settings.at, "vignettefade")
    local flickerDelay = transformArgument(settings.at, "vignetteflicker")

    if fadeDelay then
        local displayable = { elapsed = 0 }

        function displayable:tick(dt)
            self.elapsed = self.elapsed + dt
        end

        function displayable:draw(alpha)
            local opacity = math.max(0, math.min((self.elapsed - fadeDelay) / 25, 1))
            drawFullScreen(vignetteImage, (alpha or 1) * opacity)
        end

        return displayable
    end

    if flickerDelay then
        local displayable = { elapsed = 0 }
        local delay = math.max(flickerDelay + 2.03, 0)

        function displayable:tick(dt)
            self.elapsed = self.elapsed + dt
        end

        function displayable:draw(alpha)
            local elapsed = self.elapsed - delay
            local opacity = 0
            if elapsed >= 0 then
                local phase = elapsed % 1.59
                if phase < 0.2 then
                    opacity = 1 - phase
                elseif phase < 0.3 then
                    opacity = 0.8
                elseif phase < 0.4 then
                    opacity = 0.7 + (phase - 0.3) * 3
                end
            end

            local zoomProgress = math.min(math.max(elapsed / 20, 0), 1)
            local zoom = 1 + 2 * (1 - (1 - zoomProgress) ^ 3)
            love.graphics.push()
            love.graphics.translate(640, 360)
            love.graphics.scale(zoom)
            love.graphics.translate(-640, -360)
            drawFullScreen(vignetteImage, (alpha or 1) * opacity)
            love.graphics.pop()
        end

        return displayable
    end

    return fadingImage(vignetteImage, 0.75, 3)
end

local nofaceImages = {
    love.graphics.newImage("images/sayori/noface1.png"),
    love.graphics.newImage("images/sayori/noface1b.png"),
}
local nofaceDurations = { 0.075, 0.3, 0.4, 0.5, 0.6 }
local noface2Image = love.graphics.newImage("images-old/sayori/noface2.png")
imageDisplayables.noface1 = function()
    local displayable = {
        elapsed = 0,
        duration = nofaceDurations[love.math.random(1, #nofaceDurations)],
        image = nofaceImages[love.math.random(1, #nofaceImages)],
    }

    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
        if self.elapsed >= self.duration then
            self.elapsed = self.elapsed % self.duration
            self.duration = nofaceDurations[love.math.random(1, #nofaceDurations)]
            self.image = nofaceImages[love.math.random(1, #nofaceImages)]
        end
    end

    function displayable:draw(alpha)
        love.graphics.push("all")
        love.graphics.setColor(1, 1, 1, alpha or 1)
        for y = 0, 9 do
            for x = 0, 9 do
                love.graphics.draw(self.image, x * self.image:getWidth(), y * self.image:getHeight())
            end
        end
        love.graphics.pop()
    end

    return displayable
end

imageDisplayables.noface2 = function()
    return {
        draw = function(_, alpha)
            love.graphics.push("all")
            love.graphics.setColor(1, 1, 1, alpha or 1)
            love.graphics.draw(
                noface2Image,
                0.95 * 1280 - noface2Image:getWidth() / 2,
                0.47 * 720 - noface2Image:getHeight() / 2
            )
            love.graphics.pop()
        end,
    }
end

local yuriHalf2Image = love.graphics.newImage("images/yuri/1r.png")
imageDisplayables.yuri_half2 = function()
    local displayable = { elapsed = 0 }

    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
    end

    function displayable:draw(alpha)
        local offset = -360 + (self.elapsed % 0.2) / 0.2 * 80
        love.graphics.push("all")
        love.graphics.setColor(1, 1, 1, alpha or 1)
        love.graphics.draw(
            yuriHalf2Image,
            640 - yuriHalf2Image:getWidth() * 0.4 + offset,
            720 - yuriHalf2Image:getHeight() * 0.8,
            0,
            0.8,
            0.8
        )
        love.graphics.pop()
    end

    return displayable
end

local bloodDropImage = love.graphics.newImage("gui/blood_drop.png")
local function bloodDisplayable(options)
    options = options or {}
    local displayable = { elapsed = 0, particles = {}, squirts = {}, emittedSquirtParticles = 0 }
    local particleCount = options.burstSize == nil and 100 or options.burstSize
    for _ = 1, particleCount do
        displayable.particles[#displayable.particles + 1] = {
            x = 0,
            y = 0,
            vx = (love.math.random() - 0.5) * 200 + 20,
            vy = (love.math.random() - 0.75) * 400 + 20,
            age = 0,
            lifetime = ({ 0.25, 0.35, 0.35, 0.55 })[love.math.random(1, 4)],
        }
    end

    local squirtCount = options.numSquirts or 0
    for _ = 1, squirtCount do
        local angle = love.math.random() * math.pi * 2
        displayable.squirts[#displayable.squirts + 1] = {
            x = math.cos(angle) * (options.squirtPower or 400),
            y = math.sin(angle) * (options.squirtPower or 400),
        }
    end
    local squirtTime = options.squirtTime or 0.25

    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
        for index = #self.particles, 1, -1 do
            local particle = self.particles[index]
            particle.age = particle.age + dt
            particle.x = particle.x + particle.vx * dt
            particle.y = particle.y + particle.vy * dt
            particle.vy = particle.vy + 800 * dt
            if particle.age >= particle.lifetime then
                table.remove(self.particles, index)
            end
        end

        if self.elapsed < squirtTime and #self.squirts > 0 then
            local expectedParticles = math.floor(self.elapsed * 120 * #self.squirts)
            for _ = self.emittedSquirtParticles + 1, expectedParticles do
                local squirt = self.squirts[love.math.random(1, #self.squirts)]
                self.particles[#self.particles + 1] = {
                    x = (love.math.random() - 0.5) * 5,
                    y = (love.math.random() - 0.5) * 5,
                    vx = squirt.x + (love.math.random() - 0.5) * 20,
                    vy = squirt.y + (love.math.random() - 0.5) * 20,
                    age = 0,
                    lifetime = ({ 0.25, 0.35, 0.35, 0.55 })[love.math.random(1, 4)],
                }
            end
            self.emittedSquirtParticles = expectedParticles
        end

        local dripChance = options.dripChance or 0
        if self.elapsed < (options.dripTime or 180)
            and love.math.random() < dripChance * 120 * dt then
            self.particles[#self.particles + 1] = {
                x = 0,
                y = 0,
                vx = (love.math.random() - 0.5) * 20,
                vy = love.math.random() * 120 + 20,
                age = 0,
                lifetime = 1,
            }
        end
    end

    function displayable:draw(alpha)
        love.graphics.push("all")
        love.graphics.setColor(1, 1, 1, alpha or 1)
        for _, particle in ipairs(self.particles) do
            love.graphics.draw(
                bloodDropImage,
                640 + particle.x,
                360 + particle.y,
                0,
                0.75 * math.max(0, 1 - particle.age / particle.lifetime),
                0.75 * math.max(0, 1 - particle.age / particle.lifetime),
                bloodDropImage:getWidth() / 2,
                bloodDropImage:getHeight() / 2
            )
        end
        love.graphics.pop()
    end

    return displayable
end

imageDisplayables.blood = function()
    return bloodDisplayable({ dripChance = 0.05, burstSize = 100, numSquirts = 4 })
end
imageDisplayables.blood_eye = function()
    return bloodDisplayable({ dripChance = 0.5, burstSize = 100 })
end
imageDisplayables.blood_eye2 = function()
    return bloodDisplayable({ dripChance = 0.005, burstSize = 0 })
end

imageDisplayables.exception_bg = solidColorImage("#dadada")
imageDisplayables.fake_exception = function(settings)
    local x = settings.x or 128
    local y = settings.y or 36
    local displayable = {}

    function displayable:draw(alpha)
        love.graphics.push("all")
        love.graphics.setFont(exceptionTitleFont)
        love.graphics.setColor(0, 0, 0, alpha or 1)
        love.graphics.print("An exception has occurred.", x, y)
        love.graphics.pop()
    end

    return displayable
end
imageDisplayables.fake_exception2 = function(settings)
    local x = settings.x or 128
    local y = settings.y or 108
    local displayable = {}

    function displayable:draw(alpha)
        love.graphics.push("all")
        love.graphics.setFont(exceptionBodyFont)
        love.graphics.setColor(0, 0, 0, alpha or 1)
        love.graphics.print(
            'File "game/script-ch5.rpy", line 307\nSee traceback.txt for details.',
            x,
            y
        )
        love.graphics.pop()
    end

    return displayable
end

imageDisplayables.splash_glitch = function()
    local displayable = { elapsed = 0 }

    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
    end

    function displayable:draw(alpha)
        local elapsed = self.elapsed
        if elapsed < 4 then
            local opacity = elapsed < 0.5 and elapsed / 0.5
                or elapsed < 3.5 and 1
                or math.max(0, 1 - (elapsed - 3.5) / 0.5)
            drawFullScreen(splashGlitchImage, (alpha or 1) * opacity)
            return
        end

        local progress = elapsed - 4
        local xOffset = -((progress % 0.25) / 0.25) * 100
        local yOffset = -500 * math.min(math.max((progress - 1) / 1, 0), 1)
        local opacity = math.min(progress / 0.5, 1)
        love.graphics.push("all")
        love.graphics.setScissor(0, 0, 1280, 720)
        love.graphics.setColor(1, 1, 1, (alpha or 1) * opacity)
        love.graphics.draw(menuBackgroundImage, xOffset, yOffset)
        love.graphics.pop()
    end

    return displayable
end

imageDisplayables.splash_glitch2 = function()
    local displayable = { elapsed = 0 }

    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
    end

    function displayable:draw(alpha)
        local offset = -((self.elapsed % 0.05) / 0.05) * 100
        love.graphics.push("all")
        love.graphics.setScissor(0, 0, 1280, 720)
        love.graphics.setColor(1, 1, 1, alpha or 1)
        love.graphics.draw(menuBackgroundImage, offset, offset)
        love.graphics.pop()
    end

    return displayable
end

for name, image in pairs(menuArtImages) do
    local imageName, menuArtImage = name, image
    imageDisplayables["splash_glitch_" .. imageName] = function()
        local displayable = { elapsed = 0 }

        function displayable:tick(dt)
            self.elapsed = self.elapsed + dt
        end

        function displayable:draw(alpha)
            local x, y = 640, 360
            local opacity = 1
            if imageName == "m" then
                if self.elapsed >= 0.1 then
                    x = 384
                    y = 864
                        - 792 * ((self.elapsed - 0.1) % 0.08) / 0.08
                end
                if self.elapsed >= 0.5 then
                    opacity = 0
                end
            elseif imageName == "n" then
                local positions = {
                    { 1024, 576 },
                    { 256, 504 },
                    { 512, 144 },
                    { 896, 864 },
                    { 128, 720 },
                    { 256, 432 },
                    { 1152, 288 },
                }
                local step = math.floor(math.max(0, self.elapsed - 0.2) / 0.05)
                if self.elapsed >= 0.2 then
                    local position = positions[math.min(step + 1, #positions)]
                    x, y = position[1], position[2]
                end
                if self.elapsed >= 0.55 then
                    opacity = 0
                end
            else
                x = 0.83 * 1280
                    + (math.floor(self.elapsed / 0.02) % 2 == 0 and 0 or -0.04 * 1280)
                y = 1.3 * 720
            end

            love.graphics.setColor(1, 1, 1, (alpha or 1) * opacity)
            love.graphics.draw(
                menuArtImage,
                x - menuArtImage:getWidth() * 0.25,
                y - menuArtImage:getHeight() * 0.25,
                0,
                0.5,
                0.5
            )
        end

        return displayable
    end
end

local function makeTearPiece(startY, endY, offtimeMult, ontimeMult, offsetMin, offsetMax)
    return {
        startY = startY,
        endY = endY,
        offTime = math.max((love.math.random() * 0.2 + 0.2) * offtimeMult, 0.001),
        onTime = math.max((love.math.random() * 0.2 + 0.2) * ontimeMult, 0.001),
        offsetMin = offsetMin,
        offsetMax = offsetMax,
        offset = 0,
        active = false,
    }
end

local function renderTearCanvas(displayable)
    local image = displayable.image
    local sourceWidth, sourceHeight = image:getDimensions()
    local scaleX, scaleY = 1280 / sourceWidth, 720 / sourceHeight

    love.graphics.push("all")
    love.graphics.origin()
    love.graphics.setCanvas(displayable.canvas)
    love.graphics.clear(0, 0, 0, 0)
    love.graphics.setBlendMode("alpha", "alphamultiply")
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(image, 0, 0, 0, scaleX, scaleY)

    for _, piece in ipairs(displayable.pieces) do
        local top = math.floor(piece.startY * sourceHeight / 720)
        local bottom = math.floor(piece.endY * sourceHeight / 720)
        local sourceBandHeight = math.max(bottom - top, 1)
        local quad = love.graphics.newQuad(
            0,
            top,
            sourceWidth,
            sourceBandHeight,
            sourceWidth,
            sourceHeight
        )
        love.graphics.draw(
            image,
            quad,
            piece.offset,
            piece.startY,
            0,
            scaleX,
            scaleY
        )
    end

    love.graphics.pop()
end

imageDisplayables.screen = function(settings)
    settings = settings or {}
    local number = math.max(1, math.floor(tonumber(settings.number) or 10))
    local offtimeMult = tonumber(settings.offtimeMult) or 1
    local ontimeMult = tonumber(settings.ontimeMult) or 1
    local offsetMin = tonumber(settings.offsetMin) or -30
    local offsetMax = tonumber(settings.offsetMax) or 70
    local tearPoints = { 0, 720 }
    for _ = 1, number do
        tearPoints[#tearPoints + 1] = love.math.random(10, 710)
    end
    table.sort(tearPoints)

    local displayable = {
        elapsed = 0,
        image = settings.srf,
        ownsImage = false,
        canvas = love.graphics.newCanvas(1280, 720),
        pieces = {},
        requested = settings.srf ~= nil,
        removed = false,
        dirty = settings.srf ~= nil,
    }
    if displayable.image and displayable.image.getPixel then
        displayable.image = love.graphics.newImage(displayable.image)
        displayable.ownsImage = true
    end

    for index = 1, #tearPoints - 1 do
        displayable.pieces[index] = makeTearPiece(
            tearPoints[index],
            tearPoints[index + 1],
            offtimeMult,
            ontimeMult,
            offsetMin,
            offsetMax
        )
    end

    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
        if not self.requested then
            if screenshotCanvas then
                self.requested = true
                local imageData = screenshot_srf()
                self.image = love.graphics.newImage(imageData)
                self.ownsImage = true
                imageData:release()
                self.dirty = true
            end
        end

        for _, piece in ipairs(self.pieces) do
            local phase = self.elapsed % (piece.offTime + piece.onTime)
            local active = phase > piece.offTime
            if active ~= piece.active then
                piece.active = active
                piece.offset = active
                    and love.math.random(piece.offsetMin, piece.offsetMax)
                    or 0
                self.dirty = true
            end
        end

        if self.image and self.dirty then
            renderTearCanvas(self)
            self.dirty = false
        end
    end

    function displayable:draw(alpha)
        if not self.image then
            return
        end
        love.graphics.setColor(1, 1, 1, alpha or 1)
        love.graphics.draw(self.canvas, 0, 0)
    end

    function displayable:release()
        self.removed = true
        if self.image and self.ownsImage then
            self.image:release()
        end
        self.image = nil
        self.canvas:release()
    end

    return displayable
end

function updateImageDisplayables(dt)
    for _, item in pairs(shownImageDisplayables) do
        if type(item.displayable) == "table" and item.displayable.tick then
            item.displayable:tick(dt)
        end
    end
end

function drawImageDisplayables(layer, behindCharacters)
    local items = {}
    for _, item in pairs(shownImageDisplayables) do
        local matchesBehindPass = behindCharacters == true
            and item.settings.behind == true
            or behindCharacters ~= true
                and item.settings.behind ~= true
        if matchesBehindPass then
            if layer == "front" and item.layer == "front" then
                items[#items + 1] = item
            elseif layer ~= "front" and item.layer ~= "front" then
                items[#items + 1] = item
            end
        end
    end
    table.sort(items, function(first, second)
        if first.zorder ~= second.zorder then
            return first.zorder < second.zorder
        end
        return first.order < second.order
    end)

    for _, item in ipairs(items) do
        local displayable = item.displayable
        local settings = item.settings
        local x = (settings.x or 0) + (settings.xoffset or 0)
        local y = (settings.y or 0) + (settings.yoffset or 0)
        local width = settings.width or 1280
        local height = settings.height or 720
        local zoom = settings.zoom or 1
        local alpha = settings.alpha == nil and 1 or settings.alpha

        love.graphics.push("all")
        if settings.additive then
            love.graphics.setBlendMode("add", "alphamultiply")
            alpha = alpha * math.max(0, math.min(tonumber(settings.additive) or 1, 1))
        end
        love.graphics.translate(x + width / 2, y + height / 2)
        love.graphics.rotate(math.rad(settings.rotate or 0))
        love.graphics.scale(
            width / 1280 * zoom * (settings.xzoom or 1),
            height / 720 * zoom * (settings.ytile or 1)
        )
        love.graphics.translate(-640, -360)
        if settings.ytile and settings.ytile ~= 1 then
            love.graphics.setScissor(0, 0, 1280, 720)
        end
        if type(displayable) == "table" and displayable.draw then
            displayable:draw(alpha)
        else
            love.graphics.setColor(1, 1, 1, alpha)
            love.graphics.draw(
                displayable,
                0,
                0,
                0,
                1280 / displayable:getWidth(),
                720 / displayable:getHeight()
            )
        end
        love.graphics.pop()
    end
end

local function showImageDisplayable(name, settings, instanceName)
    local definition = imageDisplayables[name]
    if not definition then
        return false
    end

    settings = settings or {}
    instanceName = instanceName or settings.alias or name
    local existing = shownImageDisplayables[instanceName]
    if existing and type(existing.displayable) == "table" and existing.displayable.release then
        existing.displayable:release()
    end

    imageDisplayableOrder = imageDisplayableOrder + 1
    local displayable = type(definition) == "function" and definition(settings) or definition
    local itemSettings = {}
    for key, value in pairs(settings) do
        itemSettings[key] = value
    end
    shownImageDisplayables[instanceName] = {
        displayable = displayable,
        zorder = settings.zorder or 0,
        layer = settings.layer or "master",
        order = imageDisplayableOrder,
        settings = itemSettings,
        instanceName = instanceName,
    }
    return true
end

local function hideImageDisplayable(name, callback)
    if not shownImageDisplayables[name] then
        return false
    end
    local item = shownImageDisplayables[name]
    shownImageDisplayables[name] = nil
    if type(item.displayable) == "table" and item.displayable.release then
        item.displayable:release()
    end
    if callback then
        callback()
    end
    return true
end

function getImageDisplayable(name)
    return shownImageDisplayables[name] or cgs.shown[name]
end

bg = nil

---------------- Sayori ----------------
s__1Left = love.graphics.newImage("images/sayori/1l.png")
s__1Right = love.graphics.newImage("images/sayori/1r.png")
s__2Left = s__1Left
s__2Right = love.graphics.newImage("images/sayori/2r.png")
s__3Left = love.graphics.newImage("images/sayori/2l.png")
s__3Right = s__1Right
s__4Left = s__3Left
s__4Right = s__2Right

s__1bLeft = love.graphics.newImage("images/sayori/1bl.png")
s__1bRight = love.graphics.newImage("images/sayori/1br.png")
s__2bLeft = s__1bLeft
s__2bRight = love.graphics.newImage("images/sayori/2br.png")
s__3bLeft = love.graphics.newImage("images/sayori/2bl.png")
s__3bRight = s__2bRight
s__4bLeft = s__3bLeft
s__4bRight = s__2bRight

s_5 = love.graphics.newImage("images/sayori/3a.png")
s_5a = love.graphics.newImage("images/sayori/3a.png")
s_5b = love.graphics.newImage("images/sayori/3b.png")
s_5c = love.graphics.newImage("images/sayori/3c.png")
s_5d = love.graphics.newImage("images/sayori/3d.png")

s__aHead = love.graphics.newImage("images/sayori/a.png")
s__bHead = love.graphics.newImage("images/sayori/b.png")
s__cHead = love.graphics.newImage("images/sayori/c.png")
s__dHead = love.graphics.newImage("images/sayori/d.png")
s__eHead = love.graphics.newImage("images/sayori/e.png")
s__fHead = love.graphics.newImage("images/sayori/f.png")
s__gHead = love.graphics.newImage("images/sayori/g.png")
s__hHead = love.graphics.newImage("images/sayori/h.png")
s__iHead = love.graphics.newImage("images/sayori/i.png")
s__jHead = love.graphics.newImage("images/sayori/j.png")
s__kHead = love.graphics.newImage("images/sayori/k.png")
s__lHead = love.graphics.newImage("images/sayori/l.png")
s__mHead = love.graphics.newImage("images/sayori/m.png")
s__nHead = love.graphics.newImage("images/sayori/n.png")
s__oHead = love.graphics.newImage("images/sayori/o.png")
s__pHead = love.graphics.newImage("images/sayori/p.png")
s__qHead = love.graphics.newImage("images/sayori/q.png")
s__rHead = love.graphics.newImage("images/sayori/r.png")
s__sHead = love.graphics.newImage("images/sayori/s.png")
s__tHead = love.graphics.newImage("images/sayori/t.png")
s__uHead = love.graphics.newImage("images/sayori/u.png")
s__vHead = love.graphics.newImage("images/sayori/v.png")
s__wHead = love.graphics.newImage("images/sayori/w.png")
s__xHead = love.graphics.newImage("images/sayori/x.png")
s__yHead = love.graphics.newImage("images/sayori/y.png")

outfits.sayori["1"] = { s__1Left, s__1Right, s__aHead }
outfits.sayori["1a"] = { s__1Left, s__1Right, s__aHead }
outfits.sayori["1b"] = { s__1Left, s__1Right, s__bHead }
outfits.sayori["1c"] = { s__1Left, s__1Right, s__cHead }
outfits.sayori["1d"] = { s__1Left, s__1Right, s__dHead }
outfits.sayori["1e"] = { s__1Left, s__1Right, s__eHead }
outfits.sayori["1f"] = { s__1Left, s__1Right, s__fHead }
outfits.sayori["1g"] = { s__1Left, s__1Right, s__gHead }
outfits.sayori["1h"] = { s__1Left, s__1Right, s__hHead }
outfits.sayori["1i"] = { s__1Left, s__1Right, s__iHead }
outfits.sayori["1j"] = { s__1Left, s__1Right, s__jHead }
outfits.sayori["1k"] = { s__1Left, s__1Right, s__kHead }
outfits.sayori["1l"] = { s__1Left, s__1Right, s__lHead }
outfits.sayori["1m"] = { s__1Left, s__1Right, s__mHead }
outfits.sayori["1n"] = { s__1Left, s__1Right, s__nHead }
outfits.sayori["1o"] = { s__1Left, s__1Right, s__oHead }
outfits.sayori["1p"] = { s__1Left, s__1Right, s__pHead }
outfits.sayori["1q"] = { s__1Left, s__1Right, s__qHead }
outfits.sayori["1r"] = { s__1Left, s__1Right, s__rHead }
outfits.sayori["1s"] = { s__1Left, s__1Right, s__sHead }
outfits.sayori["1t"] = { s__1Left, s__1Right, s__tHead }
outfits.sayori["1u"] = { s__1Left, s__1Right, s__uHead }
outfits.sayori["1v"] = { s__1Left, s__1Right, s__vHead }
outfits.sayori["1w"] = { s__1Left, s__1Right, s__wHead }
outfits.sayori["1x"] = { s__1Left, s__1Right, s__xHead }
outfits.sayori["1y"] = { s__1Left, s__1Right, s__yHead }

outfits.sayori["2"] = { s__2Left, s__2Right, s__aHead }
outfits.sayori["2a"] = { s__2Left, s__2Right, s__aHead }
outfits.sayori["2b"] = { s__2Left, s__2Right, s__bHead }
outfits.sayori["2c"] = { s__2Left, s__2Right, s__cHead }
outfits.sayori["2d"] = { s__2Left, s__2Right, s__dHead }
outfits.sayori["2e"] = { s__2Left, s__2Right, s__eHead }
outfits.sayori["2f"] = { s__2Left, s__2Right, s__fHead }
outfits.sayori["2g"] = { s__2Left, s__2Right, s__gHead }
outfits.sayori["2h"] = { s__2Left, s__2Right, s__hHead }
outfits.sayori["2i"] = { s__2Left, s__2Right, s__iHead }
outfits.sayori["2j"] = { s__2Left, s__2Right, s__jHead }
outfits.sayori["2k"] = { s__2Left, s__2Right, s__kHead }
outfits.sayori["2l"] = { s__2Left, s__2Right, s__lHead }
outfits.sayori["2m"] = { s__2Left, s__2Right, s__mHead }
outfits.sayori["2n"] = { s__2Left, s__2Right, s__nHead }
outfits.sayori["2o"] = { s__2Left, s__2Right, s__oHead }
outfits.sayori["2p"] = { s__2Left, s__2Right, s__pHead }

outfits.sayori["3"] = { s__3Left, s__3Right, s__aHead }
outfits.sayori["3a"] = { s__3Left, s__3Right, s__aHead }
outfits.sayori["3b"] = { s__3Left, s__3Right, s__bHead }
outfits.sayori["3c"] = { s__3Left, s__3Right, s__cHead }
outfits.sayori["3d"] = { s__3Left, s__3Right, s__dHead }
outfits.sayori["3e"] = { s__3Left, s__3Right, s__eHead }
outfits.sayori["3f"] = { s__3Left, s__3Right, s__fHead }
outfits.sayori["3g"] = { s__3Left, s__3Right, s__gHead }
outfits.sayori["3h"] = { s__3Left, s__3Right, s__hHead }
outfits.sayori["3i"] = { s__3Left, s__3Right, s__iHead }
outfits.sayori["3j"] = { s__3Left, s__3Right, s__jHead }
outfits.sayori["3k"] = { s__3Left, s__3Right, s__kHead }
outfits.sayori["3l"] = { s__3Left, s__3Right, s__lHead }
outfits.sayori["3m"] = { s__3Left, s__3Right, s__mHead }
outfits.sayori["3n"] = { s__3Left, s__3Right, s__nHead }
outfits.sayori["3o"] = { s__3Left, s__3Right, s__oHead }
outfits.sayori["3p"] = { s__3Left, s__3Right, s__pHead }
outfits.sayori["3q"] = { s__3Left, s__3Right, s__qHead }
outfits.sayori["3r"] = { s__3Left, s__3Right, s__rHead }
outfits.sayori["3s"] = { s__3Left, s__3Right, s__sHead }
outfits.sayori["3t"] = { s__3Left, s__3Right, s__tHead }
outfits.sayori["3u"] = { s__3Left, s__3Right, s__uHead }
outfits.sayori["3v"] = { s__3Left, s__3Right, s__vHead }
outfits.sayori["3w"] = { s__3Left, s__3Right, s__wHead }
outfits.sayori["3x"] = { s__3Left, s__3Right, s__xHead }
outfits.sayori["3y"] = { s__3Left, s__3Right, s__yHead }

outfits.sayori["4"] = { s__4Left, s__4Right, s__aHead }
outfits.sayori["4a"] = { s__4Left, s__4Right, s__aHead }
outfits.sayori["4b"] = { s__4Left, s__4Right, s__bHead }
outfits.sayori["4c"] = { s__4Left, s__4Right, s__cHead }
outfits.sayori["4d"] = { s__4Left, s__4Right, s__dHead }
outfits.sayori["4e"] = { s__4Left, s__4Right, s__eHead }
outfits.sayori["4f"] = { s__4Left, s__4Right, s__fHead }
outfits.sayori["4g"] = { s__4Left, s__4Right, s__gHead }
outfits.sayori["4h"] = { s__4Left, s__4Right, s__hHead }
outfits.sayori["4i"] = { s__4Left, s__4Right, s__iHead }
outfits.sayori["4j"] = { s__4Left, s__4Right, s__jHead }
outfits.sayori["4k"] = { s__4Left, s__4Right, s__kHead }
outfits.sayori["4l"] = { s__4Left, s__4Right, s__lHead }
outfits.sayori["4m"] = { s__4Left, s__4Right, s__mHead }
outfits.sayori["4n"] = { s__4Left, s__4Right, s__nHead }
outfits.sayori["4o"] = { s__4Left, s__4Right, s__oHead }
outfits.sayori["4p"] = { s__4Left, s__4Right, s__pHead }
outfits.sayori["4q"] = { s__4Left, s__4Right, s__qHead }
outfits.sayori["4r"] = { s__4Left, s__4Right, s__rHead }
outfits.sayori["4s"] = { s__4Left, s__4Right, s__sHead }
outfits.sayori["4t"] = { s__4Left, s__4Right, s__tHead }
outfits.sayori["4u"] = { s__4Left, s__4Right, s__uHead }
outfits.sayori["4v"] = { s__4Left, s__4Right, s__vHead }
outfits.sayori["4w"] = { s__4Left, s__4Right, s__wHead }
outfits.sayori["4x"] = { s__4Left, s__4Right, s__xHead }
outfits.sayori["4y"] = { s__4Left, s__4Right, s__yHead }

outfits.sayori["5"] = { s_5 }
outfits.sayori["5a"] = { s_5a }
outfits.sayori["5b"] = { s_5b }
outfits.sayori["5c"] = { s_5c }
outfits.sayori["5d"] = { s_5d }

outfits.sayori["1ba"] = { s__1bLeft, s__1bRight, s__aHead }
outfits.sayori["1bb"] = { s__1bLeft, s__1bRight, s__bHead }
outfits.sayori["1bc"] = { s__1bLeft, s__1bRight, s__cHead }
outfits.sayori["1bd"] = { s__1bLeft, s__1bRight, s__dHead }
outfits.sayori["1be"] = { s__1bLeft, s__1bRight, s__eHead }
outfits.sayori["1bf"] = { s__1bLeft, s__1bRight, s__fHead }
outfits.sayori["1bg"] = { s__1bLeft, s__1bRight, s__gHead }
outfits.sayori["1bh"] = { s__1bLeft, s__1bRight, s__hHead }
outfits.sayori["1bi"] = { s__1bLeft, s__1bRight, s__iHead }
outfits.sayori["1bj"] = { s__1bLeft, s__1bRight, s__jHead }
outfits.sayori["1bk"] = { s__1bLeft, s__1bRight, s__kHead }
outfits.sayori["1bl"] = { s__1bLeft, s__1bRight, s__lHead }
outfits.sayori["1bm"] = { s__1bLeft, s__1bRight, s__mHead }
outfits.sayori["1bn"] = { s__1bLeft, s__1bRight, s__nHead }
outfits.sayori["1bo"] = { s__1bLeft, s__1bRight, s__oHead }
outfits.sayori["1bp"] = { s__1bLeft, s__1bRight, s__pHead }
outfits.sayori["1bq"] = { s__1bLeft, s__1bRight, s__qHead }
outfits.sayori["1br"] = { s__1bLeft, s__1bRight, s__rHead }
outfits.sayori["1bs"] = { s__1bLeft, s__1bRight, s__sHead }
outfits.sayori["1bt"] = { s__1bLeft, s__1bRight, s__tHead }
outfits.sayori["1bu"] = { s__1bLeft, s__1bRight, s__uHead }
outfits.sayori["1bv"] = { s__1bLeft, s__1bRight, s__vHead }
outfits.sayori["1bw"] = { s__1bLeft, s__1bRight, s__wHead }
outfits.sayori["1bx"] = { s__1bLeft, s__1bRight, s__xHead }
outfits.sayori["1by"] = { s__1bLeft, s__1bRight, s__yHead }

outfits.sayori["3ba"] = { s__2bLeft, s__1bRight, s__aHead }
outfits.sayori["3bb"] = { s__2bLeft, s__1bRight, s__bHead }
outfits.sayori["3bc"] = { s__2bLeft, s__1bRight, s__cHead }
outfits.sayori["3bd"] = { s__2bLeft, s__1bRight, s__dHead }
outfits.sayori["3be"] = { s__2bLeft, s__1bRight, s__eHead }
outfits.sayori["3bf"] = { s__2bLeft, s__1bRight, s__fHead }
outfits.sayori["3bg"] = { s__2bLeft, s__1bRight, s__gHead }
outfits.sayori["3bh"] = { s__2bLeft, s__1bRight, s__hHead }
outfits.sayori["3bi"] = { s__2bLeft, s__1bRight, s__iHead }
outfits.sayori["3bj"] = { s__2bLeft, s__1bRight, s__jHead }
outfits.sayori["3bk"] = { s__2bLeft, s__1bRight, s__kHead }
outfits.sayori["3bl"] = { s__2bLeft, s__1bRight, s__lHead }
outfits.sayori["3bm"] = { s__2bLeft, s__1bRight, s__mHead }
outfits.sayori["3bn"] = { s__2bLeft, s__1bRight, s__nHead }
outfits.sayori["3bo"] = { s__2bLeft, s__1bRight, s__oHead }
outfits.sayori["3bp"] = { s__2bLeft, s__1bRight, s__pHead }
outfits.sayori["3bq"] = { s__2bLeft, s__1bRight, s__qHead }
outfits.sayori["3br"] = { s__2bLeft, s__1bRight, s__rHead }
outfits.sayori["3bs"] = { s__2bLeft, s__1bRight, s__sHead }
outfits.sayori["3bt"] = { s__2bLeft, s__1bRight, s__tHead }
outfits.sayori["3bu"] = { s__2bLeft, s__1bRight, s__uHead }
outfits.sayori["3bv"] = { s__2bLeft, s__1bRight, s__vHead }
outfits.sayori["3bw"] = { s__2bLeft, s__1bRight, s__wHead }
outfits.sayori["3bx"] = { s__2bLeft, s__1bRight, s__xHead }
outfits.sayori["3by"] = { s__2bLeft, s__1bRight, s__yHead }

outfits.sayori["4ba"] = { s__2bLeft, s__2bRight, s__aHead }
outfits.sayori["4bb"] = { s__2bLeft, s__2bRight, s__bHead }
outfits.sayori["4bc"] = { s__2bLeft, s__2bRight, s__cHead }
outfits.sayori["4bd"] = { s__2bLeft, s__2bRight, s__dHead }
outfits.sayori["4be"] = { s__2bLeft, s__2bRight, s__eHead }
outfits.sayori["4bf"] = { s__2bLeft, s__2bRight, s__fHead }
outfits.sayori["4bg"] = { s__2bLeft, s__2bRight, s__gHead }
outfits.sayori["4bh"] = { s__2bLeft, s__2bRight, s__hHead }
outfits.sayori["4bi"] = { s__2bLeft, s__2bRight, s__iHead }
outfits.sayori["4bj"] = { s__2bLeft, s__2bRight, s__jHead }
outfits.sayori["4bk"] = { s__2bLeft, s__2bRight, s__kHead }
outfits.sayori["4bl"] = { s__2bLeft, s__2bRight, s__lHead }
outfits.sayori["4bm"] = { s__2bLeft, s__2bRight, s__mHead }
outfits.sayori["4bn"] = { s__2bLeft, s__2bRight, s__nHead }
outfits.sayori["4bo"] = { s__2bLeft, s__2bRight, s__oHead }
outfits.sayori["4bp"] = { s__2bLeft, s__2bRight, s__pHead }
outfits.sayori["4bq"] = { s__2bLeft, s__2bRight, s__qHead }
outfits.sayori["4br"] = { s__2bLeft, s__2bRight, s__rHead }
outfits.sayori["4bs"] = { s__2bLeft, s__2bRight, s__sHead }
outfits.sayori["4bt"] = { s__2bLeft, s__2bRight, s__tHead }
outfits.sayori["4bu"] = { s__2bLeft, s__2bRight, s__uHead }
outfits.sayori["4bv"] = { s__2bLeft, s__2bRight, s__vHead }
outfits.sayori["4bw"] = { s__2bLeft, s__2bRight, s__wHead }
outfits.sayori["4bx"] = { s__2bLeft, s__2bRight, s__xHead }
outfits.sayori["4by"] = { s__2bLeft, s__2bRight, s__yHead }
outfits.sayori.glitch1 = { love.graphics.newImage("images/sayori/glitch1.png") }
outfits.sayori.glitch2 = { love.graphics.newImage("images/sayori/glitch2.png") }
outfits.sayori.glitch = outfits.sayori.glitch1

---------------- Natsuki ----------------
n__1left = love.graphics.newImage("images/natsuki/1l.png")
n__1right = love.graphics.newImage("images/natsuki/1r.png")
n__2left = love.graphics.newImage("images/natsuki/2l.png")
n__2right = love.graphics.newImage("images/natsuki/2r.png")
n__3 = love.graphics.newImage("images/natsuki/3.png")
n__1bleft = love.graphics.newImage("images/natsuki/1bl.png")
n__1bright = love.graphics.newImage("images/natsuki/1br.png")
n__2bleft = love.graphics.newImage("images/natsuki/2bl.png")
n__2bright = love.graphics.newImage("images/natsuki/2br.png")
n__3b = love.graphics.newImage("images/natsuki/3b.png")

n__1Head = love.graphics.newImage("images/natsuki/1t.png")
n__aHead = love.graphics.newImage("images/natsuki/a.png")
n__bHead = love.graphics.newImage("images/natsuki/b.png")
n__cHead = love.graphics.newImage("images/natsuki/c.png")
n__dHead = love.graphics.newImage("images/natsuki/d.png")
n__eHead = love.graphics.newImage("images/natsuki/e.png")
n__fHead = love.graphics.newImage("images/natsuki/f.png")
n__gHead = love.graphics.newImage("images/natsuki/g.png")
n__hHead = love.graphics.newImage("images/natsuki/h.png")
n__iHead = love.graphics.newImage("images/natsuki/i.png")
n__jHead = love.graphics.newImage("images/natsuki/j.png")
n__kHead = love.graphics.newImage("images/natsuki/k.png")
n__lHead = love.graphics.newImage("images/natsuki/l.png")
n__mHead = love.graphics.newImage("images/natsuki/m.png")
n__nHead = love.graphics.newImage("images/natsuki/n.png")
n__oHead = love.graphics.newImage("images/natsuki/o.png")
n__pHead = love.graphics.newImage("images/natsuki/p.png")
n__qHead = love.graphics.newImage("images/natsuki/q.png")
n__rHead = love.graphics.newImage("images/natsuki/r.png")
n__sHead = love.graphics.newImage("images/natsuki/s.png")
n__tHead = love.graphics.newImage("images/natsuki/t.png")
n__uHead = love.graphics.newImage("images/natsuki/u.png")
n__vHead = love.graphics.newImage("images/natsuki/v.png")
n__wHead = love.graphics.newImage("images/natsuki/w.png")
n__xHead = love.graphics.newImage("images/natsuki/x.png")
n__yHead = love.graphics.newImage("images/natsuki/y.png")
n__zHead = love.graphics.newImage("images/natsuki/z.png")

outfits.natsuki["11"] = { n__1left, n__1right, n__1Head }
outfits.natsuki["1a"] = { n__1left, n__1right, n__aHead }
outfits.natsuki["1b"] = { n__1left, n__1right, n__bHead }
outfits.natsuki["1c"] = { n__1left, n__1right, n__cHead }
outfits.natsuki["1d"] = { n__1left, n__1right, n__dHead }
outfits.natsuki["1e"] = { n__1left, n__1right, n__eHead }
outfits.natsuki["1f"] = { n__1left, n__1right, n__fHead }
outfits.natsuki["1g"] = { n__1left, n__1right, n__gHead }
outfits.natsuki["1h"] = { n__1left, n__1right, n__hHead }
outfits.natsuki["1i"] = { n__1left, n__1right, n__iHead }
outfits.natsuki["1j"] = { n__1left, n__1right, n__jHead }
outfits.natsuki["1k"] = { n__1left, n__1right, n__kHead }
outfits.natsuki["1l"] = { n__1left, n__1right, n__lHead }
outfits.natsuki["1m"] = { n__1left, n__1right, n__mHead }
outfits.natsuki["1n"] = { n__1left, n__1right, n__nHead }
outfits.natsuki["1o"] = { n__1left, n__1right, n__oHead }
outfits.natsuki["1p"] = { n__1left, n__1right, n__pHead }
outfits.natsuki["1q"] = { n__1left, n__1right, n__qHead }
outfits.natsuki["1r"] = { n__1left, n__1right, n__rHead }
outfits.natsuki["1s"] = { n__1left, n__1right, n__sHead }
outfits.natsuki["1t"] = { n__1left, n__1right, n__tHead }
outfits.natsuki["1u"] = { n__1left, n__1right, n__uHead }
outfits.natsuki["1v"] = { n__1left, n__1right, n__vHead }
outfits.natsuki["1w"] = { n__1left, n__1right, n__wHead }
outfits.natsuki["1x"] = { n__1left, n__1right, n__xHead }
outfits.natsuki["1y"] = { n__1left, n__1right, n__yHead }
outfits.natsuki["1z"] = { n__1left, n__1right, n__zHead }

outfits.natsuki["41"] = { n__2left, n__2right, n__1Head }
outfits.natsuki["4a"] = { n__2left, n__2right, n__aHead }
outfits.natsuki["4b"] = { n__2left, n__2right, n__bHead }
outfits.natsuki["4c"] = { n__2left, n__2right, n__cHead }
outfits.natsuki["4d"] = { n__2left, n__2right, n__dHead }
outfits.natsuki["4e"] = { n__2left, n__2right, n__eHead }
outfits.natsuki["4f"] = { n__2left, n__2right, n__fHead }
outfits.natsuki["4g"] = { n__2left, n__2right, n__gHead }
outfits.natsuki["4h"] = { n__2left, n__2right, n__hHead }
outfits.natsuki["4i"] = { n__2left, n__2right, n__iHead }
outfits.natsuki["4j"] = { n__2left, n__2right, n__jHead }
outfits.natsuki["4k"] = { n__2left, n__2right, n__kHead }
outfits.natsuki["4l"] = { n__2left, n__2right, n__lHead }
outfits.natsuki["4m"] = { n__2left, n__2right, n__mHead }
outfits.natsuki["4n"] = { n__2left, n__2right, n__nHead }
outfits.natsuki["4o"] = { n__2left, n__2right, n__oHead }
outfits.natsuki["4p"] = { n__2left, n__2right, n__pHead }
outfits.natsuki["4q"] = { n__2left, n__2right, n__qHead }
outfits.natsuki["4r"] = { n__2left, n__2right, n__rHead }
outfits.natsuki["4s"] = { n__2left, n__2right, n__sHead }
outfits.natsuki["4t"] = { n__2left, n__2right, n__tHead }
outfits.natsuki["4u"] = { n__2left, n__2right, n__uHead }
outfits.natsuki["4v"] = { n__2left, n__2right, n__vHead }
outfits.natsuki["4w"] = { n__2left, n__2right, n__wHead }
outfits.natsuki["4x"] = { n__2left, n__2right, n__xHead }
outfits.natsuki["4y"] = { n__2left, n__2right, n__yHead }
outfits.natsuki["4z"] = { n__2left, n__2right, n__zHead }

---------------- Yuri ----------------
y__1Left = love.graphics.newImage("images/yuri/1l.png")
y__1Right = love.graphics.newImage("images/yuri/1r.png")
y__2Left = love.graphics.newImage("images/yuri/2l.png")
y__2Right = love.graphics.newImage("images/yuri/2r.png")
y__3 = love.graphics.newImage("images/yuri/3.png")
y__3b = love.graphics.newImage("images/yuri/3b.png")

y__aHead = love.graphics.newImage("images/yuri/a.png")
y__bHead = love.graphics.newImage("images/yuri/b.png")
y__cHead = love.graphics.newImage("images/yuri/c.png")
y__dHead = love.graphics.newImage("images/yuri/d.png")
y__eHead = love.graphics.newImage("images/yuri/e.png")
y__fHead = love.graphics.newImage("images/yuri/f.png")
y__gHead = love.graphics.newImage("images/yuri/g.png")
y__hHead = love.graphics.newImage("images/yuri/h.png")
y__iHead = love.graphics.newImage("images/yuri/i.png")
y__jHead = love.graphics.newImage("images/yuri/j.png")
y__kHead = love.graphics.newImage("images/yuri/k.png")
y__lHead = love.graphics.newImage("images/yuri/l.png")
y__mHead = love.graphics.newImage("images/yuri/m.png")
y__nHead = love.graphics.newImage("images/yuri/n.png")
y__oHead = love.graphics.newImage("images/yuri/o.png")
y__pHead = love.graphics.newImage("images/yuri/p.png")
y__qHead = love.graphics.newImage("images/yuri/q.png")
y__rHead = love.graphics.newImage("images/yuri/r.png")
y__sHead = love.graphics.newImage("images/yuri/s.png")
y__tHead = love.graphics.newImage("images/yuri/t.png")
y__uHead = love.graphics.newImage("images/yuri/u.png")
y__vHead = love.graphics.newImage("images/yuri/v.png")
y__wHead = love.graphics.newImage("images/yuri/w.png")

outfits.yuri["1"] = { y__1Left, y__1Right, y__aHead }
outfits.yuri["2"] = { y__1Left, y__2Right, y__aHead }
outfits.yuri["3"] = { y__2Left, y__2Right, y__aHead }
outfits.yuri["4"] = { y__3, y__aHead }

outfits.yuri["1a"] = { y__1Left, y__1Right, y__aHead }
outfits.yuri["1b"] = { y__1Left, y__1Right, y__bHead }
outfits.yuri["1c"] = { y__1Left, y__1Right, y__cHead }
outfits.yuri["1d"] = { y__1Left, y__1Right, y__dHead }
outfits.yuri["1e"] = { y__1Left, y__1Right, y__eHead }
outfits.yuri["1f"] = { y__1Left, y__1Right, y__fHead }
outfits.yuri["1g"] = { y__1Left, y__1Right, y__gHead }
outfits.yuri["1h"] = { y__1Left, y__1Right, y__hHead }
outfits.yuri["1i"] = { y__1Left, y__1Right, y__iHead }
outfits.yuri["1j"] = { y__1Left, y__1Right, y__jHead }
outfits.yuri["1k"] = { y__1Left, y__1Right, y__kHead }
outfits.yuri["1l"] = { y__1Left, y__1Right, y__lHead }
outfits.yuri["1m"] = { y__1Left, y__1Right, y__mHead }
outfits.yuri["1n"] = { y__1Left, y__1Right, y__nHead }
outfits.yuri["1o"] = { y__1Left, y__1Right, y__oHead }
outfits.yuri["1p"] = { y__1Left, y__1Right, y__pHead }
outfits.yuri["1q"] = { y__1Left, y__1Right, y__qHead }
outfits.yuri["1r"] = { y__1Left, y__1Right, y__rHead }
outfits.yuri["1s"] = { y__1Left, y__1Right, y__sHead }
outfits.yuri["1t"] = { y__1Left, y__1Right, y__tHead }
outfits.yuri["1u"] = { y__1Left, y__1Right, y__uHead }
outfits.yuri["1v"] = { y__1Left, y__1Right, y__vHead }
outfits.yuri["1w"] = { y__1Left, y__1Right, y__wHead }
outfits.yuri["cuts"] = { love.graphics.newImage("images/yuri/cuts.png") }
outfits.yuri["eyesfull"] = { love.graphics.newImage("images/yuri/eyesfull.png") }
outfits.yuri["stab_1"] = { love.graphics.newImage("images/yuri/stab/1.png") }
outfits.yuri["stab_2"] = { love.graphics.newImage("images/yuri/stab/2.png") }
outfits.yuri["stab_3"] = { love.graphics.newImage("images/yuri/stab/3.png") }
outfits.yuri["stab_4"] = { love.graphics.newImage("images/yuri/stab/4.png") }
outfits.yuri["stab_5"] = { love.graphics.newImage("images/yuri/stab/5.png") }
outfits.yuri["stab_6"] = { love.graphics.newImage("images/yuri/stab/6.png") }

---------------- Monika ----------------
m__1Left = love.graphics.newImage("images/monika/1l.png")
m__1Right = love.graphics.newImage("images/monika/1r.png")
m__2Left = love.graphics.newImage("images/monika/2l.png")
m__2Right = love.graphics.newImage("images/monika/2r.png")

m__3a = love.graphics.newImage("images/monika/3a.png")
m__3b = love.graphics.newImage("images/monika/3b.png")

m__aHead = love.graphics.newImage("images/monika/a.png")
m__bHead = love.graphics.newImage("images/monika/b.png")
m__cHead = love.graphics.newImage("images/monika/c.png")
m__dHead = love.graphics.newImage("images/monika/d.png")
m__eHead = love.graphics.newImage("images/monika/e.png")
m__fHead = love.graphics.newImage("images/monika/f.png")
m__gHead = love.graphics.newImage("images/monika/g.png")
m__hHead = love.graphics.newImage("images/monika/h.png")
m__iHead = love.graphics.newImage("images/monika/i.png")
m__jHead = love.graphics.newImage("images/monika/j.png")
m__kHead = love.graphics.newImage("images/monika/k.png")
m__lHead = love.graphics.newImage("images/monika/l.png")
m__mHead = love.graphics.newImage("images/monika/m.png")
m__nHead = love.graphics.newImage("images/monika/n.png")
m__oHead = love.graphics.newImage("images/monika/o.png")
m__pHead = love.graphics.newImage("images/monika/p.png")
m__qHead = love.graphics.newImage("images/monika/q.png")
m__rHead = love.graphics.newImage("images/monika/r.png")

outfits.monika["1"] = { m__1Left, m__1Right, m__aHead }
outfits.monika["1a"] = { m__1Left, m__1Right, m__aHead }
outfits.monika["1b"] = { m__1Left, m__1Right, m__bHead }
outfits.monika["1c"] = { m__1Left, m__1Right, m__cHead }
outfits.monika["1d"] = { m__1Left, m__1Right, m__dHead }
outfits.monika["1e"] = { m__1Left, m__1Right, m__eHead }
outfits.monika["1f"] = { m__1Left, m__1Right, m__fHead }
outfits.monika["1g"] = { m__1Left, m__1Right, m__gHead }
outfits.monika["1h"] = { m__1Left, m__1Right, m__hHead }
outfits.monika["1i"] = { m__1Left, m__1Right, m__iHead }
outfits.monika["1j"] = { m__1Left, m__1Right, m__jHead }
outfits.monika["1k"] = { m__1Left, m__1Right, m__kHead }
outfits.monika["1l"] = { m__1Left, m__1Right, m__lHead }
outfits.monika["1m"] = { m__1Left, m__1Right, m__mHead }
outfits.monika["1n"] = { m__1Left, m__1Right, m__nHead }
outfits.monika["1o"] = { m__1Left, m__1Right, m__oHead }
outfits.monika["1p"] = { m__1Left, m__1Right, m__pHead }
outfits.monika["1q"] = { m__1Left, m__1Right, m__qHead }
outfits.monika["1r"] = { m__1Left, m__1Right, m__rHead }

outfits.monika["2"] = { m__1Left, m__2Right, m__aHead }
outfits.monika["2a"] = { m__1Left, m__2Right, m__aHead }
outfits.monika["2b"] = { m__1Left, m__2Right, m__bHead }
outfits.monika["2c"] = { m__1Left, m__2Right, m__cHead }
outfits.monika["2d"] = { m__1Left, m__2Right, m__dHead }
outfits.monika["2e"] = { m__1Left, m__2Right, m__eHead }
outfits.monika["2f"] = { m__1Left, m__2Right, m__fHead }
outfits.monika["2g"] = { m__1Left, m__2Right, m__gHead }
outfits.monika["2h"] = { m__1Left, m__2Right, m__hHead }
outfits.monika["2i"] = { m__1Left, m__2Right, m__iHead }
outfits.monika["2j"] = { m__1Left, m__2Right, m__jHead }
outfits.monika["2k"] = { m__1Left, m__2Right, m__kHead }
outfits.monika["2l"] = { m__1Left, m__2Right, m__lHead }
outfits.monika["2m"] = { m__1Left, m__2Right, m__mHead }
outfits.monika["2n"] = { m__1Left, m__2Right, m__nHead }
outfits.monika["2o"] = { m__1Left, m__2Right, m__oHead }
outfits.monika["2p"] = { m__1Left, m__2Right, m__pHead }
outfits.monika["2q"] = { m__1Left, m__2Right, m__qHead }
outfits.monika["2r"] = { m__1Left, m__2Right, m__rHead }

outfits.monika["3"] = { m__2Left, m__1Right, m__aHead }
outfits.monika["3a"] = { m__2Left, m__1Right, m__aHead }
outfits.monika["3b"] = { m__2Left, m__1Right, m__bHead }
outfits.monika["3c"] = { m__2Left, m__1Right, m__cHead }
outfits.monika["3d"] = { m__2Left, m__1Right, m__dHead }
outfits.monika["3e"] = { m__2Left, m__1Right, m__eHead }
outfits.monika["3f"] = { m__2Left, m__1Right, m__fHead }
outfits.monika["3g"] = { m__2Left, m__1Right, m__gHead }
outfits.monika["3h"] = { m__2Left, m__1Right, m__hHead }
outfits.monika["3i"] = { m__2Left, m__1Right, m__iHead }
outfits.monika["3j"] = { m__2Left, m__1Right, m__jHead }
outfits.monika["3k"] = { m__2Left, m__1Right, m__kHead }
outfits.monika["3l"] = { m__2Left, m__1Right, m__lHead }
outfits.monika["3m"] = { m__2Left, m__1Right, m__mHead }
outfits.monika["3n"] = { m__2Left, m__1Right, m__nHead }
outfits.monika["3o"] = { m__2Left, m__1Right, m__oHead }
outfits.monika["3p"] = { m__2Left, m__1Right, m__pHead }
outfits.monika["3q"] = { m__2Left, m__1Right, m__qHead }
outfits.monika["3r"] = { m__2Left, m__1Right, m__rHead }

outfits.monika["4"] = { m__2Left, m__2Right, m__aHead }
outfits.monika["4a"] = { m__2Left, m__2Right, m__aHead }
outfits.monika["4b"] = { m__2Left, m__2Right, m__bHead }
outfits.monika["4c"] = { m__2Left, m__2Right, m__cHead }
outfits.monika["4d"] = { m__2Left, m__2Right, m__dHead }
outfits.monika["4e"] = { m__2Left, m__2Right, m__eHead }
outfits.monika["4f"] = { m__2Left, m__2Right, m__fHead }
outfits.monika["4g"] = { m__2Left, m__2Right, m__gHead }
outfits.monika["4h"] = { m__2Left, m__2Right, m__hHead }
outfits.monika["4i"] = { m__2Left, m__2Right, m__iHead }
outfits.monika["4j"] = { m__2Left, m__2Right, m__jHead }
outfits.monika["4k"] = { m__2Left, m__2Right, m__kHead }
outfits.monika["4l"] = { m__2Left, m__2Right, m__lHead }
outfits.monika["4m"] = { m__2Left, m__2Right, m__mHead }
outfits.monika["4n"] = { m__2Left, m__2Right, m__nHead }
outfits.monika["4o"] = { m__2Left, m__2Right, m__oHead }
outfits.monika["4p"] = { m__2Left, m__2Right, m__pHead }
outfits.monika["4q"] = { m__2Left, m__2Right, m__qHead }
outfits.monika["4r"] = { m__2Left, m__2Right, m__rHead }

outfits.monika["5"] = { m__3a }
outfits.monika["5a"] = { m__3a }
outfits.monika["5b"] = { m__3b }

local characterImageCache = {
    sayori = {
        ["1l.png"] = s__1Left,
        ["2r.png"] = s__2Right,
        ["1bl.png"] = s__1bLeft,
        ["2br.png"] = s__2bRight,
    },
    natsuki = {
        ["1l.png"] = n__1left,
        ["1r.png"] = n__1right,
        ["2l.png"] = n__2left,
        ["2r.png"] = n__2right,
        ["1bl.png"] = n__1bleft,
        ["1br.png"] = n__1bright,
        ["2bl.png"] = n__2bleft,
        ["2br.png"] = n__2bright,
        ["1t.png"] = n__1Head,
        ["3.png"] = n__3,
        ["3b.png"] = n__3b,
    },
    yuri = {
        ["1l.png"] = y__1Left,
        ["1r.png"] = y__1Right,
        ["2l.png"] = y__2Left,
        ["2r.png"] = y__2Right,
        ["3.png"] = y__3,
    },
    monika = {},
}

for _, letter in ipairs({
    "a",
    "b",
    "c",
    "d",
    "e",
    "f",
    "g",
    "h",
    "i",
    "j",
    "k",
    "l",
    "m",
    "n",
    "o",
    "p",
    "q",
    "r",
    "s",
    "t",
    "u",
    "v",
    "w",
    "x",
    "y",
    "z",
}) do
    if letter <= "y" then
        characterImageCache.sayori[letter .. ".png"] = _G["s__" .. letter .. "Head"]
    end
    characterImageCache.natsuki[letter .. ".png"] = _G["n__" .. letter .. "Head"]
    if letter <= "w" then
        characterImageCache.yuri[letter .. ".png"] = _G["y__" .. letter .. "Head"]
    end
end

local function characterImage(who, file)
    local cache = characterImageCache[who]
    if not cache[file] then
        cache[file] = love.graphics.newImage("images/" .. who .. "/" .. file)
    end
    return cache[file]
end

local function defineComposite(who, name, layers)
    local outfit = {}
    for _, layer in ipairs(layers) do
        outfit[#outfit + 1] = {
            image = characterImage(who, layer[1]),
            x = layer[2],
            y = layer[3],
        }
    end
    outfits[who][name] = outfit
end

local function outfitLayerImage(layer)
    if type(layer) == "table" and layer.image then
        return layer.image
    end
    return layer
end

local function defineCompositeRange(who, keyPrefix, suffixes, layers, imagePrefix, imageSuffix)
    for suffix in suffixes:gmatch(".") do
        local compositeLayers = {}
        for _, layer in ipairs(layers) do
            local file = layer[1] == "*"
                and (imagePrefix or "") .. suffix .. (imageSuffix or "") .. ".png"
                or layer[1]
            compositeLayers[#compositeLayers + 1] = { file, layer[2], layer[3] }
        end
        defineComposite(who, keyPrefix .. suffix, compositeLayers)
    end
end

local alphabet = "abcdefghijklmnopqrstuvwxyz"

defineCompositeRange("sayori", "2", "qrstuvwxy", {
    { "1l.png", 0, 0 },
    { "2r.png", 0, 0 },
    { "*", 0, 0 },
})
defineCompositeRange("sayori", "2b", "abcdefghijklmnopqrstuvwxy", {
    { "1bl.png", 0, 0 },
    { "2br.png", 0, 0 },
    { "*", 0, 0 },
})

defineCompositeRange("natsuki", "1b", alphabet, {
    { "1bl.png", 0, 0 },
    { "1br.png", 0, 0 },
    { "*", 0, 0 },
})
defineCompositeRange("natsuki", "12b", "abcdefghi", {
    { "1bl.png", 0, 0 },
    { "1br.png", 0, 0 },
    { "*", 0, 0 },
}, "2bt")
defineCompositeRange("natsuki", "4b", alphabet, {
    { "2bl.png", 0, 0 },
    { "2br.png", 0, 0 },
    { "*", 0, 0 },
})
defineCompositeRange("natsuki", "42b", "abcdefghi", {
    { "2bl.png", 0, 0 },
    { "2br.png", 0, 0 },
    { "*", 0, 0 },
}, "2bt")
defineCompositeRange("natsuki", "5", alphabet, {
    { "*", 18, 22 },
    { "3.png", 0, 0 },
})
defineCompositeRange("natsuki", "5b", alphabet, {
    { "*", 18, 22 },
    { "3b.png", 0, 0 },
})
defineCompositeRange("natsuki", "2", alphabet, {
    { "1l.png", 0, 0 },
    { "2r.png", 0, 0 },
    { "*", 0, 0 },
})
defineCompositeRange("natsuki", "3", alphabet, {
    { "2l.png", 0, 0 },
    { "1r.png", 0, 0 },
    { "*", 0, 0 },
})
defineCompositeRange("natsuki", "12", "abcdefghi", {
    { "1l.png", 0, 0 },
    { "1r.png", 0, 0 },
    { "*", 0, 0 },
}, "2t")
defineCompositeRange("natsuki", "42", "abcdefghi", {
    { "2l.png", 0, 0 },
    { "2r.png", 0, 0 },
    { "*", 0, 0 },
}, "2t")
defineComposite("natsuki", "1", {
    { "1l.png", 0, 0 },
    { "1r.png", 0, 0 },
    { "1t.png", 0, 0 },
})
defineComposite("natsuki", "2", {
    { "1l.png", 0, 0 },
    { "2r.png", 0, 0 },
    { "1t.png", 0, 0 },
})
defineComposite("natsuki", "21", {
    { "1l.png", 0, 0 },
    { "2r.png", 0, 0 },
    { "1t.png", 0, 0 },
})
defineComposite("natsuki", "3", {
    { "2l.png", 0, 0 },
    { "1r.png", 0, 0 },
    { "1t.png", 0, 0 },
})
defineComposite("natsuki", "31", {
    { "2l.png", 0, 0 },
    { "1r.png", 0, 0 },
    { "1t.png", 0, 0 },
})
defineComposite("natsuki", "4", {
    { "2l.png", 0, 0 },
    { "2r.png", 0, 0 },
    { "1t.png", 0, 0 },
})
defineComposite("natsuki", "5", {
    { "1t.png", 18, 22 },
    { "3.png", 0, 0 },
})
defineComposite("natsuki", "51", {
    { "1t.png", 18, 22 },
    { "3.png", 0, 0 },
})
defineComposite("natsuki", "12", {
    { "1l.png", 0, 0 },
    { "1r.png", 0, 0 },
    { "2t.png", 0, 0 },
})
defineComposite("natsuki", "42", {
    { "2l.png", 0, 0 },
    { "2r.png", 0, 0 },
    { "2t.png", 0, 0 },
})
defineComposite("natsuki", "scream", {
    { "1l.png", 0, 0 },
    { "1r.png", 0, 0 },
    { "scream.png", 0, 0 },
})
defineCompositeRange("natsuki", "2b", alphabet, {
    { "1bl.png", 0, 0 },
    { "2br.png", 0, 0 },
    { "*", 0, 0 },
})
defineCompositeRange("natsuki", "3b", alphabet, {
    { "2bl.png", 0, 0 },
    { "1br.png", 0, 0 },
    { "*", 0, 0 },
})

defineCompositeRange("yuri", "2", "abcdefghijklmnopqrstuvw", {
    { "1l.png", 0, 0 },
    { "2r.png", 0, 0 },
    { "*", 0, 0 },
})
defineCompositeRange("yuri", "3", "abcdefghijklmnopqrstuvw", {
    { "2l.png", 0, 0 },
    { "2r.png", 0, 0 },
    { "*", 0, 0 },
})
defineCompositeRange("yuri", "1y", "1234567", {
    { "1l.png", 0, 0 },
    { "1r.png", 0, 0 },
    { "*", 0, 0 },
}, "y")
defineCompositeRange("yuri", "2y", "1234567", {
    { "1l.png", 0, 0 },
    { "2r.png", 0, 0 },
    { "*", 0, 0 },
}, "y")
defineCompositeRange("yuri", "3y", "1234567", {
    { "2l.png", 0, 0 },
    { "2r.png", 0, 0 },
    { "*", 0, 0 },
}, "y")
defineCompositeRange("yuri", "1b", "abcdefghijklmnopqrstuvw", {
    { "*", 0, 0 },
    { "1bl.png", 0, 0 },
    { "1br.png", 0, 0 },
})
defineCompositeRange("yuri", "2b", "abcdefghijklmnopqrstuvw", {
    { "*", 0, 0 },
    { "1bl.png", 0, 0 },
    { "2br.png", 0, 0 },
})
defineCompositeRange("yuri", "3b", "abcdefghijklmnopqrstuvw", {
    { "*", 0, 0 },
    { "2bl.png", 0, 0 },
    { "2br.png", 0, 0 },
})
defineCompositeRange("yuri", "4", "abcde", {
    { "3.png", 0, 0 },
    { "*", 0, 0 },
}, nil, "2")
defineCompositeRange("yuri", "4b", "abcde", {
    { "*", 0, 0 },
    { "3b.png", 0, 0 },
}, nil, "2")

local function defineSingleImageOutfit(who, name, file)
    outfits[who][name] = { characterImage(who, file) }
end

defineSingleImageOutfit("sayori", "end-glitch1", "end-glitch1.png")
defineSingleImageOutfit("sayori", "end-glitch2", "end-glitch2.png")
outfits.sayori["end-glitch"] = outfits.sayori["end-glitch1"]

defineSingleImageOutfit("natsuki", "ghost_base", "ghost1.png")
defineSingleImageOutfit("natsuki", "ghost1", "ghost1.png")
defineSingleImageOutfit("natsuki", "ghost2", "ghost2.png")
defineSingleImageOutfit("natsuki", "ghost3", "ghost3.png")
defineSingleImageOutfit("natsuki", "ghost4", "ghost3.png")
defineSingleImageOutfit("natsuki", "glitch1", "glitch1.png")
defineSingleImageOutfit("natsuki", "vomit", "vomit.png")
defineComposite("yuri", "stab_6", {
    { "stab/6-mask.png", 0, 0 },
    { "stab/6-eyes.png", 0, 0 },
    { "stab/6.png", 0, 0 },
})
defineSingleImageOutfit("yuri", "stab_6_eyes", "stab/6-eyes.png")
defineComposite("yuri", "oneeye", {
    { "1l.png", 0, 0 },
    { "1r.png", 0, 0 },
    { "oneeye.png", 0, 0 },
    { "oneeye2.png", 0, 0 },
})
defineSingleImageOutfit("yuri", "oneeye2", "oneeye2.png")
defineSingleImageOutfit("yuri", "eyes_base", "eyes1.png")
defineComposite("yuri", "eyes", {
    { "eyes1.png", 0, 0 },
    { "eyes2.png", 0, 0 },
})
defineComposite("yuri", "dragon", {
    { "2l.png", 0, 0 },
    { "2r.png", 0, 0 },
    { "a.png", 0, 0 },
    { "dragon1.png", 0, 0 },
})
defineSingleImageOutfit("yuri", "glitch", "glitch1.png")
defineSingleImageOutfit("yuri", "glitch2", "0a.png")
defineSingleImageOutfit("monika", "g1", "g1.png")
defineSingleImageOutfit("monika", "g2", "g2.png")

local spriteDisplayableImages = {}

local function makeSpriteDisplayable(files, interval, x, y, scale)
    local frames = {}
    for _, file in ipairs(files) do
        if not spriteDisplayableImages[file] then
            spriteDisplayableImages[file] = love.graphics.newImage(file)
        end
        frames[#frames + 1] = spriteDisplayableImages[file]
    end
    local displayable = { elapsed = 0, frames = frames, interval = interval or 0 }

    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
    end

    function displayable:draw(alpha)
        local index = self.interval > 0
            and math.floor(self.elapsed / self.interval) % #self.frames + 1
            or 1
        love.graphics.setColor(1, 1, 1, alpha or 1)
        love.graphics.draw(self.frames[index], x or 0, y or 0, 0, scale or 1, scale or 1)
        love.graphics.setColor(1, 1, 1, 1)
    end

    return displayable
end

local mouthData = love.image.newImageData(20, 25)
for y = 4, 20 do
    for x = 3, 16 do
        if y == 4 or y == 20 or x == 3 or x == 16 or (x + y) % 4 == 0 then
            mouthData:setPixel(x, y, 0, 0, 0, 1)
        end
    end
end
local mouthCluster = love.graphics.newImage(mouthData)
mouthData:release()
imageDisplayables.n_rects_mouth = function()
    return {
        draw = function(_, alpha)
            love.graphics.setColor(1, 1, 1, alpha or 1)
            love.graphics.draw(mouthCluster, 0, 0)
            love.graphics.setColor(1, 1, 1, 1)
        end,
    }
end
outfits.natsuki.mouth = {
    { image = characterImage("natsuki", "0.png"), x = 0, y = 0 },
    { image = mouthCluster, x = 390, y = 340 },
    { image = mouthCluster, x = 480, y = 334 },
}

imageDisplayables.natsuki_ghost_blood = function()
    return makeSpriteDisplayable({ "images/natsuki/ghost_blood.png" }, 0, 620, 320, 0.8)
end
imageDisplayables.n_moving_mouth = function()
    return makeSpriteDisplayable({ "images/natsuki/mouth.png" }, 0, 615, 305)
end
imageDisplayables.n_blackeyes = function()
    return makeSpriteDisplayable({ "images/natsuki/blackeyes.png" }, 0, 160, 0)
end
imageDisplayables.n_eye = function()
    return makeSpriteDisplayable({ "images/natsuki/eye.png" }, 0, 160, 0)
end
imageDisplayables.y_glitch_head = function()
    return makeSpriteDisplayable({
        "images/yuri/za.png",
        "images/yuri/zb.png",
        "images/yuri/zc.png",
        "images/yuri/zd.png",
    }, 0.15, 160, 0)
end
imageDisplayables.yuripupils = function()
    return makeSpriteDisplayable({ "images/yuri/eyes2.png" })
end

bgAlpha = 1
bgTransitionAlpha = 0

charsOnScreen = {}
local additionalCharacterLayers = {}

function getCharactersOnLayer(layer)
    layer = layer or "master"
    if layer == "master" then
        return charsOnScreen
    end

    additionalCharacterLayers[layer] = additionalCharacterLayers[layer] or {}
    return additionalCharacterLayers[layer]
end

function getCharacterLayerTables()
    local layers = { master = charsOnScreen }
    for layer, characters in pairs(additionalCharacterLayers) do
        layers[layer] = characters
    end
    return layers
end

function clearCharacterLayers()
    additionalCharacterLayers = {}
end

audio = {}

function defineMusic(name, file, loop, from, to)
    if loop == nil and to == nil then
        loop = 0
    end

    audio[name] = {
        kind = "music",
        audio = love.audio.newSource("audio/bgm/" .. file .. ".ogg", "stream"),
        file = file,
        loop = loop,
        from = from,
        to = to,
    }
end

function defineSound(name, file)
    audio[name] = {
        kind = "sound",
        file = file,
        path = "audio/" .. file,
    }
end

-- takes a string like this and returns the music table instead of adding to dict
--"<from " .. tostring(currentpos) .. " to 39.817 loop 0>bgm/6r.ogg"
function defineMusicString(str)
    local from, to, loop, file = str:match("<from (%d+%.?%d*) to (%d+%.?%d*) loop (%d+)>(.*)")
    if from then
        from = tonumber(from)
        to = tonumber(to)
        loop = tonumber(loop)
        file = file:gsub("bgm/", "")
        return {
            audio = love.audio.newSource("audio/bgm/" .. file .. ".ogg", "stream"),
            file = file,
            loop = loop,
            from = from,
            to = to,
        }
    end
end
defineMusic("t1", "1", 22.073)
defineMusic("t2", "2", 4.499)
defineMusic("t2g", "2g", 0)
defineMusic("t2g2", "2", 4.499, 4.499)
defineMusic("t2g3", "2g2", 4.492)
defineMusic("t3", "3", 4.618)
defineMusic("t3g", "3g", nil, nil, 15.255)
defineMusic("t3g2", "3", 4.618, 15.255)
defineMusic("t3g3", "3g2", 4.618)
defineMusic("t3m", "3", 4.618)
defineMusic("t4", "4", 19.451)
defineMusic("t4g", "4g", 1.000)
defineMusic("t5", "5", 4.444)
defineMusic("t5b", "5", 4.444)
defineMusic("t5c", "5", 4.444)
defineMusic("bgm/5_sayori.ogg", "5_sayori", 4.444)
defineMusic("bgm/5_yuri.ogg", "5_yuri", 4.444)
defineMusic("bgm/5_yuri2.ogg", "5_yuri2", 4.444)
defineMusic("bgm/5_natsuki.ogg", "5_natsuki", 4.444)
defineMusic("bgm/5_monika.ogg", "5_monika", 4.444)
defineMusic("t6", "6", 10.893)
defineMusic("t6g", "6g", 10.893)
defineMusic("t6r", "6r", 0, nil, 39.817)
defineMusic("t6s", "6s", 43.572)
defineMusic("t7", "7", 2.291)
defineMusic("t7a", "7", 4.316, nil, 12.453)
defineMusic("t7g", "7g", 31.880)
defineMusic("t8", "8", 9.938)
defineMusic("t9", "9", 3.172)
defineMusic("t9g", "9g", 1.532)
defineMusic("t10", "10", 5.861)
defineMusic("t10y", "10-yuri", 0)
defineMusic("td", "d", 36.782)
defineMusic("m1", "m1", 0)
defineMusic("mend", "monika-end", 6.424)
defineMusic("ghostmenu", "ghostmenu", 0)
defineMusic("g1", "g1", 0)
defineMusic("g2", "g2", 0)
defineMusic("hb", "heartbeat", 0)
defineSound("closet_open", "sfx/closet-open.ogg")
defineSound("closet_close", "sfx/closet-close.ogg")
defineSound("page_turn", "sfx/pageflip.ogg")
defineSound("fall", "sfx/fall.ogg")
defineMusic("bgm/monika-start.ogg", "monika-start", 0)
defineMusic("bgm/monika-end.ogg", "monika-end", 6.424)
defineMusic("bgm/credits.ogg", "credits", 0)
defineMusic("bgm/end-voice.ogg", "end-voice", 0)
defineMusic("bgm/s_kill_early.ogg", "s_kill_early", 0)

local ats = {}

local transformKinds = {
    t = "common",
    i = "instant",
    f = "focus",
    s = "sink",
    h = "hop",
    hf = "hopfocus",
    d = "dip",
    l = "leftin",
}

local transformRows = {
    { row = 4, x = { 200, 493, 786, 1080 } },
    { row = 3, x = { 240, 640, 1040 } },
    { row = 2, x = { 400, 880 } },
    { row = 1, x = { 640 } },
}

for prefix, kind in pairs(transformKinds) do
    for _, row in ipairs(transformRows) do
        for column, x in ipairs(row.x) do
            ats[prefix .. row.row .. column] = {
                kind = kind,
                x = x,
                zoom = (kind == "focus" or kind == "hopfocus") and 0.84 or 0.80,
            }
        end
    end
end

ats.hop = { kind = "hop", x = 640, zoom = 0.80 }
ats.sink = { kind = "sink", x = 640, zoom = 0.80 }
ats.face = { kind = "face", x = 640, yoffset = 500, zoom = 1.6 }
ats.tcommon = { kind = "common", x = 640, zoom = 0.80 }
ats.tinstant = { kind = "instant", x = 640, zoom = 0.80 }
ats.focus = { kind = "focus", x = 640, zoom = 0.84 }
ats.hopfocus = { kind = "hopfocus", x = 640, zoom = 0.84 }
ats.dip = { kind = "dip", x = 640, zoom = 0.80 }
ats.leftin = { kind = "leftin", x = 640, zoom = 0.80 }
ats.panic = { kind = "panic", x = 640, zoom = 0.80 }
ats.thide = { kind = "thide" }
ats.lhide = { kind = "lhide" }

local characterOrder = 0

local function cancelCharacterAnimation(character)
    for _, timer in ipairs(character.transformTimers or {}) do
        Timer.cancel(timer)
    end

    character.transformTimers = {}
    character.transformGeneration = (character.transformGeneration or 0) + 1
end

local function tweenCharacter(character, duration, target, easing, callback)
    local timer = Timer.tween(duration, character, target, easing, callback)
    table.insert(character.transformTimers, timer)
    return timer
end

local function baselineY()
    return love.graphics.getHeight() * 1.03
end

local function runPanicTransform(who, character, x, y, moveCallback)
    local generation = character.transformGeneration

    local function isCurrent()
        return getCharactersOnLayer(character.layer)[who] == character
            and character.transformGeneration == generation
    end

    Timer.script(function(wait)
        while isCurrent() do
            tweenCharacter(character, 1.2, { y = y + 25 }, "in-out-cubic")
            wait(1.2)
            if not isCurrent() then
                return
            end

            tweenCharacter(character, 1.2, { y = y }, "in-out-cubic")
            wait(1.2)
            if moveCallback and isCurrent() then
                moveCallback()
                moveCallback = nil
            end
        end
    end)

    Timer.script(function(wait)
        while isCurrent() do
            tweenCharacter(character, 0.3, { x = x + 20 }, "in-cubic")
            wait(0.3)
            if not isCurrent() then
                return
            end

            tweenCharacter(character, 0.6, { x = x - 20 }, "in-out-cubic")
            wait(0.6)
            if not isCurrent() then
                return
            end

            tweenCharacter(character, 0.3, { x = x }, "out-cubic")
            wait(0.3)
        end
    end)
end

local function removeCharacter(who, character, callback)
    local characters = getCharactersOnLayer(character.layer)
    if characters[who] == character then
        characters[who] = nil
    end

    if callback then
        callback()
    end
end

function _show(who, outfit, settings)
    if not who then
        return
    end

    settings = settings or {}
    if who == "layer" then
        local transform = resetLayerTransform(outfit or "master")
        for key, value in pairs(settings.transform or {}) do
            transform[key] = value
        end
        return
    end
    if who == "bg" and outfit and showImageDisplayable(outfit, settings, "bg") then
        return
    end
    if cgs.hasImage(who) then
        cgs.show(who, settings)
        return
    end
    if showImageDisplayable(who, settings, settings.alias) then
        return
    end

    local layer = settings.layer or "master"
    local characters = getCharactersOnLayer(layer)
    local existing = characters[who]
    if not existing then
        for existingLayer, otherCharacters in pairs(getCharacterLayerTables()) do
            if existingLayer ~= layer and otherCharacters[who] then
                existing = otherCharacters[who]
                otherCharacters[who] = nil
                existing.layer = layer
                characters[who] = existing
                break
            end
        end
    end
    outfit = outfit or (existing and existing.outfitName) or "1"

    local preserveTransform = existing ~= nil and settings.at == nil
    local transformName = settings.at or (existing and existing.at) or "t11"
    local transform = not preserveTransform and ats[transformName] or nil

    if not preserveTransform and not transform then
        print("Unknown transform: " .. tostring(transformName))
        return
    end

    if not outfits[who] or not outfits[who][outfit] then
        return
    end

    local firstImage = outfitLayerImage(outfits[who][outfit][1])
    local isNew = existing == nil

    if preserveTransform then
        existing.outfit = outfits[who][outfit]
        existing.outfitName = outfit
        existing.offsetX = firstImage:getWidth() / 2
        existing.offsetY = firstImage:getHeight()

        if settings.zorder ~= nil then
            existing.zorder = settings.zorder
        end
        if settings.behind ~= nil then
            existing.behind = settings.behind
        end
        if settings.moveCallback then
            settings.moveCallback()
        end

        return
    end

    if isNew and (transform.kind == "thide" or transform.kind == "lhide") then
        return
    end

    local character = existing or {
        transformTimers = {},
    }

    cancelCharacterAnimation(character)

    character.who = who
    character.outfit = outfits[who][outfit]
    character.outfitName = outfit
    character.zorder = settings.zorder or (existing and existing.zorder) or 0
    character.behind = settings.behind
    character.layer = layer
    character.at = transformName
    character.offsetX = firstImage:getWidth() / 2
    character.offsetY = firstImage:getHeight()
    character.transformTimers = character.transformTimers or {}

    characterOrder = characterOrder + 1
    character.order = characterOrder

    characters[who] = character

    if transform.kind == "thide" or transform.kind == "lhide" then
        return
    end

    local x = transform.x
    local y = baselineY()
    local zoom = transform.zoom or 0.80
    local moveCallback = settings.moveCallback

    if transform.kind == "common" or transform.kind == "focus" then
        if isNew then
            character.x = x
            character.y = y - 20
            character.scale = 0.80 * 0.95
            character.alpha = 0

            tweenCharacter(character, 0.25, {
                y = y,
                scale = zoom,
                alpha = 1,
            }, "in-cubic", moveCallback)
        else
            character.alpha = 1

            tweenCharacter(character, 0.25, {
                x = x,
                scale = zoom,
            }, "in-cubic", moveCallback)

            tweenCharacter(character, 0.15, {
                y = y,
            }, "in-cubic")
        end
    elseif transform.kind == "instant" then
        character.x = x
        character.y = y
        character.scale = zoom
        character.alpha = 1

        if moveCallback then
            moveCallback()
        end
    elseif transform.kind == "face" then
        character.x = x
        character.y = y + (transform.yoffset or 0)
        character.scale = zoom
        character.alpha = 1

        if moveCallback then
            moveCallback()
        end
    elseif transform.kind == "leftin" then
        character.x = -300
        character.y = y
        character.scale = zoom
        character.alpha = 1

        tweenCharacter(character, 0.25, {
            x = x,
        }, "in-cubic", moveCallback)
    elseif transform.kind == "sink" then
        character.x = x
        character.y = isNew and y or character.y
        character.scale = zoom
        character.alpha = 1

        tweenCharacter(character, 0.5, {
            y = y + love.graphics.getHeight() * 0.03,
        }, "in-cubic", moveCallback)
    elseif transform.kind == "hop" or transform.kind == "hopfocus" then
        character.x = x
        character.y = y
        character.scale = zoom
        character.alpha = 1

        tweenCharacter(character, 0.1, {
            y = y - (transform.kind == "hopfocus" and 21 or 20),
        }, "in-cubic", function()
            tweenCharacter(character, 0.1, {
                y = y,
            }, "out-cubic", moveCallback)
        end)
    elseif transform.kind == "dip" then
        character.x = x
        character.y = y
        character.scale = zoom
        character.alpha = 1

        tweenCharacter(character, 0.25, {
            y = y + 25,
        }, "in-cubic", function()
            tweenCharacter(character, 0.25, {
                y = y,
            }, "out-cubic", moveCallback)
        end)
    elseif transform.kind == "panic" then
        character.x = x
        character.y = y
        character.scale = zoom
        character.alpha = 1
        runPanicTransform(who, character, x, y, moveCallback)
    end

    local alpha = settings.alpha
    if type(alpha) == "function" then
        alpha = alpha()
    end
    if alpha ~= nil then
        character.alpha = alpha
    end
end

function _hide(who, options, callback)
    if type(options) == "function" then
        callback = options
        options = nil
    end
    options = options or {}

    if who == "layer" then
        resetLayerTransform(options.layer or "master")
        if callback then
            callback()
        end
        return
    end
    if cgs.hide(who, callback) then
        return
    end
    if hideImageDisplayable(who, callback) then
        return
    end

    local characters = getCharactersOnLayer(options.layer)
    local character = characters[who]

    if not character then
        if callback then
            callback()
        end
        return
    end

    local hideTransform = ats[character.at]

    if not hideTransform or (hideTransform.kind ~= "thide" and hideTransform.kind ~= "lhide") then
        cancelCharacterAnimation(character)
        removeCharacter(who, character, callback)
        return
    end

    cancelCharacterAnimation(character)

    if hideTransform.kind == "thide" then
        tweenCharacter(character, 0.25, {
            y = character.y - 20,
            scale = 0.76,
            alpha = 0,
        }, "in-cubic", function()
            removeCharacter(who, character, callback)
        end)
    else
        tweenCharacter(character, 0.25, {
            x = -300,
        }, "out-cubic", function()
            removeCharacter(who, character, callback)
        end)
    end
end

function Gradient(dir, ...)
    -- Check for direction
    local isHorizontal = true
    if dir == "vertical" then
        isHorizontal = false
    elseif dir ~= "horizontal" then
        error("bad argument #1 to 'gradient' (invalid value)", 2)
    end

    -- Check for colors
    local colorLen = select("#", ...)
    if colorLen < 2 then
        error("color list is less than two", 2)
    end

    -- Generate mesh
    local meshData = {}
    if isHorizontal then
        for i = 1, colorLen do
            local color = select(i, ...)
            local x = (i - 1) / (colorLen - 1)

            meshData[#meshData + 1] = { x, 1, x, 1, color[1], color[2], color[3], color[4] or (1) }
            meshData[#meshData + 1] = { x, 0, x, 0, color[1], color[2], color[3], color[4] or (1) }
        end
    else
        for i = 1, colorLen do
            local color = select(i, ...)
            local y = (i - 1) / (colorLen - 1)

            meshData[#meshData + 1] = { 1, y, 1, y, color[1], color[2], color[3], color[4] or (1) }
            meshData[#meshData + 1] = { 0, y, 0, y, color[1], color[2], color[3], color[4] or (1) }
        end
    end

    -- Resulting Mesh has 1x1 image size
    return love.graphics.newMesh(meshData, "strip", "static")
end

local wipeleftImg = nil

function createWipeleftGradient()
    local leftColor = { 0, 0, 0, 1 }
    local rightColor = { 0, 0, 0, 0 }
    return Gradient("horizontal", leftColor, rightColor)
end

stopDialogue = false

bgTransition = nil
bgTransitionAlpha = 1
bgTransitionX = 0
bgTransitionY = 0
bgTransitionAsset = nil
fullSceneTransition = false
fullSceneTransitionMode = nil
fullSceneTransitionMask = nil
captureFullSceneTransition = false

wipeleftShader = love.graphics.newShader([[
extern Image oldBG;
extern Image newBG;
extern Image mask;
extern float progress;

vec4 effect(vec4 color, Image texture, vec2 texCoords, vec2 screen_coords)
{
    vec4 oldColor = Texel(oldBG, texCoords);
    vec4 newColor = Texel(newBG, texCoords);
    vec4 maskColor = Texel(mask, texCoords);

    float factor = clamp(maskColor.r - (1.0 - progress), 0.0, 1.0);

    return mix(oldColor, newColor, factor);
}
]])

local wipeLeftMask = love.graphics.newImage("images/menu/wipeleft.png")

local pendingSceneTransition = nil

local function finishSceneTransition(newBackground, callback)
    bg = newBackground
    bgTransition = nil
    bgTransitionAlpha = 1
    fullSceneTransition = false
    fullSceneTransitionMode = nil
    fullSceneTransitionMask = nil
    captureFullSceneTransition = false
    oldBG = nil
    newBG = nil
    bgTransitionMask = nil
    wipeProgress = 0
    stopDialogue = false

    if callback then
        callback()
    end
end

local function startWipe(oldBackground, newBackground, duration, callback)
    oldBG = cgs.texture(oldBackground) or oldBackground or black
    newBG = cgs.texture(newBackground) or newBackground or black
    bgTransitionMask = wipeLeftMask
    wipeProgress = 0

    Timer.tween(duration, _G, { wipeProgress = 3 }, "linear", callback)
end

local wholeSceneTransitionNames = {
    wipeleft = true,
    wipeleft_scene = true,
    dissolve = true,
    dissolve_cg = true,
    dissolve_scene = true,
    dissolve_scene_full = true,
    dissolve_scene_half = true,
}

local function runSceneTransition(oldBackground, newBackground, name, callback)
    oldBackground = oldBackground or black
    newBackground = newBackground or black
    stopDialogue = true

    if name == "None" then
        finishSceneTransition(newBackground, callback)
        return
    end

    if wholeSceneTransitionNames[name] then
        fullSceneTransition = true
        captureFullSceneTransition = true
        fullSceneTransitionMask = wipeLeftMask
        fullSceneTransitionMode = (name == "wipeleft" or name == "wipeleft_scene")
            and "wipe"
            or "fade"

        if fullSceneTransitionMode == "wipe" then
            wipeProgress = 0
            local duration = name == "wipeleft_scene" and 1.25 or 0.5
            Timer.tween(duration, _G, { wipeProgress = 3 }, "linear", function()
                finishSceneTransition(newBackground, callback)
            end)
        else
            bgTransitionAlpha = 0
            local duration = name == "dissolve" and 0.25
                or name == "dissolve_cg" and 0.75
                or name == "dissolve_scene_full" and 3
                or 1
            Timer.tween(duration, _G, { bgTransitionAlpha = 1 }, "linear", function()
                finishSceneTransition(newBackground, callback)
            end)
        end

        return
    end

    if name == "wipeleft" then
        startWipe(oldBackground, newBackground, 0.5, function()
            finishSceneTransition(newBackground, callback)
        end)
    elseif name == "wipeleft_scene" then
        startWipe(oldBackground, black, 0.5, function()
            Timer.after(0.25, function()
                startWipe(black, newBackground, 0.5, function()
                    finishSceneTransition(newBackground, callback)
                end)
            end)
        end)
    elseif name == "dissolve_scene_full" then
        bg = oldBackground
        bgTransition = black
        bgTransitionAlpha = 0

        Timer.tween(1, _G, { bgTransitionAlpha = 1 }, "linear", function()
            bg = black
            bgTransition = nil

            Timer.after(1, function()
                bgTransition = newBackground
                bgTransitionAlpha = 0

                Timer.tween(1, _G, { bgTransitionAlpha = 1 }, "linear", function()
                    finishSceneTransition(newBackground, callback)
                end)
            end)
        end)
    elseif name == "dissolve_scene_half" then
        bg = black

        Timer.after(1, function()
            bgTransition = newBackground
            bgTransitionAlpha = 0

            Timer.tween(1, _G, { bgTransitionAlpha = 1 }, "linear", function()
                finishSceneTransition(newBackground, callback)
            end)
        end)
    elseif name == "dissolve" or name == "dissolve_cg" or name == "dissolve_scene" then
        local duration = name == "dissolve" and 0.25
            or name == "dissolve_cg" and 0.75
            or 1

        bg = oldBackground
        bgTransition = newBackground
        bgTransitionAlpha = 0

        Timer.tween(duration, _G, { bgTransitionAlpha = 1 }, "linear", function()
            finishSceneTransition(newBackground, callback)
        end)
    else
        print("[Transition] ERROR: Unknown transition: " .. tostring(name))
        finishSceneTransition(newBackground, callback)
    end
end

function _scene(sceneName, transitionName, callback)
    local resolver = backgroundResolvers[sceneName]
    local nextBackground = resolver and resolver()
        or sceneName == "black" and black
        or bgs[sceneName]
    if not nextBackground then
        nextBackground = cgs.sceneBackground(sceneName)
    end

    if not nextBackground then
        print("[Scene] ERROR: Background not found: " .. tostring(sceneName))
        if callback then
            callback()
        end
        return
    end

    for who, character in pairs(charsOnScreen) do
        cancelCharacterAnimation(character)
        charsOnScreen[who] = nil
    end
    if clearDisplayMenu then
        clearDisplayMenu()
    end
    cgs.clear("master")
    for name, item in pairs(shownImageDisplayables) do
        if item.layer ~= "front" then
            if type(item.displayable) == "table" and item.displayable.release then
                item.displayable:release()
            end
            shownImageDisplayables[name] = nil
        end
    end

    local previousBackground = bg or black
    pendingSceneTransition = nil

    if transitionName then
        runSceneTransition(previousBackground, nextBackground, transitionName, callback)
    else
        bg = nextBackground
        pendingSceneTransition = {
            old = previousBackground,
            new = nextBackground,
        }

        if callback then
            callback()
        end
    end
end

function _transition(name, callback)
    local pending = pendingSceneTransition
    pendingSceneTransition = nil

    runSceneTransition(
        pending and pending.old or bg,
        pending and pending.new or bg,
        name,
        callback
    )
end

function _clearPendingSceneTransition()
    pendingSceneTransition = nil
end

function getBGFromData(bgData)
    for _, img in pairs(bgs) do
        if img == bgData then
            return img
        end
    end
end

function getBGData()
    return bg
end

local currentSong = nil
local musicFadeTimer = nil
local musicRangeLoopTimer = nil
local musicGeneration = 0
local musicQueue = {}
activeMusicSource = nil
musicFadeSource = nil

local function cancelMusicRangeLoop()
    if musicRangeLoopTimer then
        Timer.cancel(musicRangeLoopTimer)
        musicRangeLoopTimer = nil
    end
end

local function detachMusicLoop(source)
    local playback = love.audio.playing and love.audio.playing.bgm
    if playback and playback.source == source then
        playback.callback = nil
    end
end

local function stopAudioSource(source)
    if not source then
        return
    end

    detachMusicLoop(source)
    source:stop()
    source:seek(0)
    source:setVolume(bgmVolume or 1)
end

local function cancelMusicFade()
    local source = musicFadeSource

    if musicFadeTimer then
        Timer.cancel(musicFadeTimer)
        musicFadeTimer = nil
    end

    musicFadeSource = nil

    if source then
        stopAudioSource(source)
        if activeMusicSource == source then
            activeMusicSource = nil
        end
    end
end

local function fadeAudioSource(source, duration, from, to, callback)
    if duration <= 0 then
        source:setVolume(to)
        if callback then
            callback()
        end
        return
    end

    local elapsed = 0
    musicFadeSource = source
    musicFadeTimer = Timer.during(duration, function(dt)
        elapsed = math.min(duration, elapsed + dt)
        source:setVolume(from + (to - from) * (elapsed / duration))
    end, function()
        source:setVolume(to)
        musicFadeTimer = nil
        if musicFadeSource == source then
            musicFadeSource = nil
        end
        if callback then
            callback()
        end
    end)
end

function _playMusic(music, options, callback, continuingQueue)
    options = type(options) == "table" and options
        or type(options) == "number" and { delay = options }
        or {}
    local shouldLoop = options.loop ~= false

    if not continuingQueue then
        musicQueue = {}
    end

    local track = audio[music]
    if not track then
        print("[Music] ERROR: Track not found: " .. tostring(music))
        return
    end
    if type(track) ~= "table" or track.kind == "sound" then
        print("[Music] ERROR: Sound effect cannot be played as music: " .. tostring(music))
        return
    end

    if options.if_changed and currentSong and currentSong.key == music then
        if callback then
            callback(track.audio)
        end
        return
    end

    musicGeneration = musicGeneration + 1
    local generation = musicGeneration
    cancelMusicFade()
    cancelMusicRangeLoop()

    local previousSource = currentSong and currentSong.source
    if not previousSource and bgm and bgm:isPlaying() then
        previousSource = bgm
    end
    currentSong = nil

    local function startTrack()
        if generation ~= musicGeneration then
            return
        end

        if bgm and bgm ~= track.audio and bgm:isPlaying() then
            stopAudioSource(bgm)
        end

        local source = track.audio
        source:stop()
        source:seek(tonumber(options.from) or track.from or 0)
        source:setVolume((tonumber(options.fadein) or 0) > 0 and 0 or (bgmVolume or 1))

        local song = {
            key = music,
            source = source,
            track = track,
            rangeWrapped = not (tonumber(options.to or track.to)
                and tonumber(options.from or track.from or 0)
                    > tonumber(options.to or track.to)),
        }
        currentSong = song
        activeMusicSource = source

        local rangeEnd = tonumber(options.to) or track.to
        if shouldLoop and rangeEnd and (track.rangeLoop or options.to ~= nil) then
            musicRangeLoopTimer = Timer.every(0.01, function()
                if currentSong ~= song then
                    musicRangeLoopTimer = nil
                    return false
                end

                if song.rangeWrapped and source:isPlaying()
                    and source:tell() >= rangeEnd then
                    source:seek(
                        tonumber(options.loopStart)
                            or track.loop
                            or track.from
                            or 0
                    )
                end
            end)
        end

        local function trackEnded(endedSource)
            if currentSong ~= song then
                return
            end

            local queuedTrack = table.remove(musicQueue, 1)
            if queuedTrack then
                _playMusic(
                    queuedTrack.track,
                    queuedTrack.options,
                    nil,
                    true
                )
                return
            end

            if (track.loop ~= nil or options.loopStart ~= nil) and shouldLoop then
                song.rangeWrapped = true
                endedSource:seek(tonumber(options.loopStart) or track.loop)
                love.audio.play(endedSource, trackEnded, "bgm", false)
                return
            end

            currentSong = nil
            if activeMusicSource == endedSource then
                activeMusicSource = nil
            end
        end

        love.audio.play(source, trackEnded, "bgm", false)

        local fadein = tonumber(options.fadein) or 0
        if fadein > 0 then
            fadeAudioSource(source, fadein, 0, bgmVolume or 1)
        end

        if callback then
            callback(source)
        end
    end

    local fadeout = tonumber(options.fadeout) or 0
    if previousSource and previousSource:isPlaying() and fadeout > 0 then
        detachMusicLoop(previousSource)
        activeMusicSource = previousSource
        fadeAudioSource(previousSource, fadeout, previousSource:getVolume(), 0, function()
            stopAudioSource(previousSource)
            if activeMusicSource == previousSource then
                activeMusicSource = nil
            end
            startTrack()
        end)
    else
        if previousSource then
            stopAudioSource(previousSource)
            if activeMusicSource == previousSource then
                activeMusicSource = nil
            end
        end

        local delay = tonumber(options.delay) or 0
        if delay > 0 then
            Timer.after(delay, startTrack)
        else
            startTrack()
        end
    end
end

function getPlayingTrack()
    return currentSong and currentSong.source
end

function playMusicString(trackExpression)
    local expression = tostring(trackExpression)
    local startPosition, endPosition, loopPosition, file = expression:match(
        "^<from%s+([%d%.]+)%s+to%s+([%d%.]+)%s+loop%s+([%d%.]+)>(bgm/[^%s>]+)%.ogg$"
    )
    if not startPosition then
        startPosition, loopPosition, file = expression:match(
            "^<from%s+([%d%.]+)%s+loop%s+([%d%.]+)>(bgm/[^%s>]+)%.ogg$"
        )
    end
    if not startPosition then
        loopPosition, file = expression:match(
            "^<loop%s+([%d%.]+)>(bgm/[^%s>]+)%.ogg$"
        )
        startPosition = 0
    end
    assert(
        startPosition and loopPosition and file,
        "unsupported dynamic music expression: " .. tostring(trackExpression)
    )

    local fileName = file:match("([^/]+)$")
    local trackName
    for name, track in pairs(audio) do
        if track.file == fileName then
            trackName = name
            break
        end
    end
    -- doesn't exist? add it
    if not trackName then
        trackName = fileName
        defineMusic(trackName, fileName, 0, 0, 0)
    end

    local track = audio[trackName]
    track.from = tonumber(startPosition)
    track.loop = tonumber(loopPosition)
    if endPosition then
        track.to = tonumber(endPosition)
        track.rangeLoop = true
    end

    _playMusic(trackName, {
        from = tonumber(startPosition),
        loopStart = tonumber(loopPosition),
        to = tonumber(endPosition),
    })
    return track
end

function playSoundString(expression)
    if type(expression) == "table" and expression.kind == "sound" then
        playSound(expression.path)
        return
    end
    if type(expression) == "table" then
        local silence = tostring(expression[1] or ""):match("^<silence%s+([%d%.]+)>$")
        if silence and expression[2] then
            Timer.after(tonumber(silence), function()
                playSoundString(expression[2])
            end)
            return
        end
        error("unsupported sound sequence")
    end
    expression = tostring(expression)
    local definedSound = audio[expression]
    if definedSound and definedSound.kind == "sound" then
        playSound(definedSound.path)
        return
    end

    local startPosition, endPosition, file

    startPosition, endPosition, file = expression:match(
        "^<from%s+([%d%.]+)%s+to%s+([%d%.]+)>([^%s>]+)$"
    )
    if not file then
        startPosition, file = expression:match(
            "^<from%s+([%d%.]+)>([^%s>]+)$"
        )
    end
    if not file then
        endPosition, file = expression:match(
            "^<to%s+([%d%.]+)>([^%s>]+)$"
        )
    end
    if not file then
        file = expression
    end

    local soundPath = file:match("^assets/audio/sfx/(.+%.ogg)$")
        or file:match("^audio/sfx/(.+%.ogg)$")
        or file:match("^sfx/(.+%.ogg)$")
    if not soundPath or soundPath:find("..", 1, true) then
        error("unsupported sound expression: " .. tostring(expression))
    end

    startPosition = tonumber(startPosition) or 0
    file = "audio/sfx/" .. soundPath
    playSound(file, {
        from = startPosition,
        to = tonumber(endPosition),
    })
end

local activeSoundSources = {}

function setSoundVolume(volume)
    for index = #activeSoundSources, 1, -1 do
        local source = activeSoundSources[index]
        if source:isPlaying() then
            source:setVolume(volume)
        else
            table.remove(activeSoundSources, index)
        end
    end
end

function playSound(file, options)
    options = type(options) == "table" and options or {}
    if pageTurnSoundSuppressed and tostring(file):match("pageflip%.ogg$") then
        return
    end
    for index = #activeSoundSources, 1, -1 do
        if not activeSoundSources[index]:isPlaying() then
            table.remove(activeSoundSources, index)
        end
    end
    local source = love.audio.newSource(file, "static")
    local soundVolume = 1
    if settings then
        soundVolume = settings.muteAll and 0 or (tonumber(settings.soundVolume) or 1)
    end
    source:setVolume(soundVolume)
    if options.from then
        source:seek(options.from)
    end
    source:play()
    activeSoundSources[#activeSoundSources + 1] = source

    if options.to then
        local stopAfter = options.to - (options.from or 0)
        if stopAfter > 0 then
            Timer.after(stopAfter, function()
                source:stop()
            end)
        else
            source:stop()
        end
    end
    return source
end

function stopSound()
    for index = #activeSoundSources, 1, -1 do
        activeSoundSources[index]:stop()
        activeSoundSources[index] = nil
    end
end

function _queueMusic(music, options)
    if not audio[music] then
        print("[Music] ERROR: Track not found: " .. tostring(music))
        return
    end

    if currentSong and currentSong.source:isPlaying() then
        musicQueue[#musicQueue + 1] = {
            track = music,
            options = options,
        }
        return
    end

    _playMusic(music, options)
end

function get_pos()
    local source = getPlayingTrack()
    return source and source:tell() or 0
end

function playMusicSegment(name, file, startPosition, endPosition)
    startPosition = tonumber(startPosition)
    endPosition = tonumber(endPosition)
    assert(
        startPosition and endPosition and endPosition > startPosition,
        "music segment requires an end position after its start position"
    )

    defineMusic(name, file, startPosition, startPosition, endPosition)
    audio[name].rangeLoop = true
    _playMusic(name, { loop = true })
end

function _stopMusic(options, callback)
    options = type(options) == "table" and options or {}
    musicGeneration = musicGeneration + 1
    cancelMusicFade()
    cancelMusicRangeLoop()
    musicQueue = {}

    local source = currentSong and currentSong.source
    if not source and bgm and bgm:isPlaying() then
        source = bgm
    end
    currentSong = nil

    if not source then
        if callback then
            callback()
        end
        return
    end

    detachMusicLoop(source)
    activeMusicSource = source

    local fadeout = tonumber(options.fadeout) or 0
    if fadeout > 0 and source:isPlaying() then
        fadeAudioSource(source, fadeout, source:getVolume(), 0, function()
            stopAudioSource(source)
            if activeMusicSource == source then
                activeMusicSource = nil
            end
            if callback then
                callback()
            end
        end)
    else
        stopAudioSource(source)
        if activeMusicSource == source then
            activeMusicSource = nil
        end
        if callback then
            callback()
        end
    end
end

function delete_character(name)
    love.filesystem.remove("characters/" .. name .. ".chr")
end

function renpyQuit()
    __canQuit = true
    love.event.quit()
end

function restore_all_characters()
    for _, name in pairs({ "monika", "sayori", "natsuki", "yuri" }) do
        if not love.filesystem.getInfo("characters/" .. name .. ".chr") then
            love.filesystem.write("characters/" .. name .. ".chr", love.filesystem.read("assets/data/" .. name .. ".chr"))
        end
    end
end

function restore_relevant_characters()
    restore_all_characters()

    if persistent.playthrough == 1 or persistent.playthrough == 2 then
        delete_character("sayori")
    elseif persistent.playthrough == 3 then
        delete_character("sayori")
        delete_character("natsuki")
        delete_character("yuri")
    elseif persistent.playthrough == 4 then
        delete_character("monika")
    end
end
