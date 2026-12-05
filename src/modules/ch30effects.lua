local ch30effects = {}

local monikaPath = "images/cg/monika/"
local images = {}

local function loadImage(name, path)
    images[name] = love.graphics.newImage(path)
    registerImageDisplayable(name, images[name])
    return images[name]
end

local function fullScreenImage(image, alpha)
    love.graphics.setColor(1, 1, 1, alpha)
    love.graphics.draw(
        image,
        0,
        0,
        0,
        1280 / image:getWidth(),
        720 / image:getHeight()
    )
end

local function animatedImage(sequence)
    local frames = {}
    for _, frame in ipairs(sequence) do
        frames[#frames + 1] = {
            image = love.graphics.newImage(monikaPath .. frame[1]),
            duration = frame[2] or math.huge,
        }
    end

    return function()
        local displayable = { elapsed = 0 }

        function displayable:tick(dt)
            self.elapsed = self.elapsed + dt
        end

        function displayable:draw(alpha)
            local elapsed = self.elapsed
            local frame = frames[#frames]
            local cumulative = 0
            for _, candidate in ipairs(frames) do
                cumulative = cumulative + candidate.duration
                if elapsed < cumulative then
                    frame = candidate
                    break
                end
                elapsed = elapsed - candidate.duration
            end
            fullScreenImage(frame.image, alpha)
        end

        return displayable
    end
end

local function pulsingImage(image)
    return function()
        local displayable = { elapsed = 0 }

        function displayable:tick(dt)
            self.elapsed = self.elapsed + dt
        end

        function displayable:draw(alpha)
            local pulse = math.abs(math.sin(self.elapsed / 8)) ^ 64 * 1.4
            fullScreenImage(image, math.min(pulse, 1) * alpha)
        end

        return displayable
    end
end

local maskShader = love.graphics.newShader([[
extern Image maskTexture;
extern Image maskBTexture;
extern vec4 tintColor;
extern number elapsed;
extern number startValue;
extern number rampLength;
extern number mirrorX;

vec4 effect(vec4 color, Image unused, vec2 texture_coords, vec2 screen_coords)
{
    vec2 uv = vec2(fract(texture_coords.x + elapsed * 0.0390625), texture_coords.y);
    vec2 uvb = vec2(fract(texture_coords.x + 0.5), texture_coords.y);

    if (mirrorX > 0.5) {
        uv.x = 1.0 - uv.x;
    }

    vec4 a = Texel(maskTexture, uv);
    vec4 b = Texel(maskBTexture, uvb);
    number maskValue = b.r * b.a + a.r * a.a * (1.0 - b.a);
    number wave = pow(abs(sin(elapsed / 8.0)), 64.0) * 0.5;
    number cutoff = startValue + wave;
    number dissolveStart = 1.0 - cutoff;
    number ramp = rampLength / 255.0;
    number alpha = smoothstep(dissolveStart - ramp, dissolveStart, maskValue);

    return vec4(tintColor.rgb, tintColor.a * alpha * color.a);
}
]])

local maskImage = love.graphics.newImage(monikaPath .. "mask.png")
local maskBImage = love.graphics.newImage(monikaPath .. "maskb.png")
maskImage:setWrap("repeat", "clamp")
maskBImage:setWrap("repeat", "clamp")

local function animatedMask(color, startValue, rampLength, mirrorX)
    local displayable = {
        elapsed = 0,
        color = color,
        startValue = startValue,
        rampLength = rampLength,
        mirrorX = mirrorX and 1 or 0,
    }

    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
    end

    function displayable:draw(alpha)
        maskShader:send("maskTexture", maskImage)
        maskShader:send("maskBTexture", maskBImage)
        maskShader:send("tintColor", { self.color[1], self.color[2], self.color[3], alpha })
        maskShader:send("elapsed", self.elapsed)
        maskShader:send("startValue", self.startValue)
        maskShader:send("rampLength", self.rampLength)
        maskShader:send("mirrorX", self.mirrorX)
        love.graphics.setShader(maskShader)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.rectangle("fill", 0, 0, 1280, 720)
        love.graphics.setShader()
    end

    return displayable
end

local function maskComposite(mirrorX)
    local first = animatedMask({ 1, 96 / 255, 0 }, 0.10, 32, mirrorX)
    local second = animatedMask({ 1, 1, 1 }, 0.03, 16, mirrorX)
    local displayable = {}

    function displayable:tick(dt)
        first:tick(dt)
        second:tick(dt)
    end

    function displayable:draw(alpha)
        first:draw(alpha)
        second:draw(alpha)
    end

    return displayable
end

local function scrollingMask(path, duration)
    local image = love.graphics.newImage(monikaPath .. path)
    local displayable = { elapsed = 0, image = image, duration = duration }

    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
    end

    function displayable:draw(alpha)
        local offset = 1280 - (self.elapsed / self.duration * 1280) % 1280
        love.graphics.setColor(1, 1, 1, alpha)
        for tile = -1, 3 do
            love.graphics.draw(
                self.image,
                (tile * 1280) - offset,
                0
            )
        end
    end

    function displayable:release()
        self.image:release()
    end

    return displayable
end

local function rectangleStatic(path, crop, count)
    local image = path and love.graphics.newImage(path) or nil
    local quad = crop and love.graphics.newQuad(crop[1], crop[2], crop[3], crop[4], image:getDimensions())
    local displayable = { elapsed = 0, image = image, quad = quad, count = count, rectangles = {} }

    local function randomize(rectangle)
        rectangle.x = love.math.random(0, 40) * 32
        rectangle.y = love.math.random(0, 23) * 32
        rectangle.remaining = love.math.random() * 0.4 + 0.1
    end

    for index = 1, count do
        displayable.rectangles[index] = {}
        randomize(displayable.rectangles[index])
    end

    function displayable:tick(dt)
        for _, rectangle in ipairs(self.rectangles) do
            rectangle.remaining = rectangle.remaining - dt
            if rectangle.remaining <= 0 then
                randomize(rectangle)
            end
        end
    end

    function displayable:draw(alpha)
        love.graphics.setColor(1, 1, 1, alpha)
        for _, rectangle in ipairs(self.rectangles) do
            if self.image then
                love.graphics.draw(
                    self.image,
                    self.quad,
                    rectangle.x,
                    rectangle.y,
                    0,
                    32 / crop[3],
                    32 / crop[4]
                )
            else
                love.graphics.setColor(0, 0, 0, alpha)
                love.graphics.rectangle("fill", rectangle.x, rectangle.y, 32, 32)
            end
        end
    end

    function displayable:release()
        if self.image then
            self.image:release()
        end
    end

    return displayable
end

loadImage("mask_child", monikaPath .. "child_2.png")
loadImage("mask_mask", monikaPath .. "mask.png")
loadImage("mask_mask_flip", monikaPath .. "mask.png")
loadImage("maskb", monikaPath .. "maskb.png")
registerImageDisplayable("mask_test", function()
    return animatedMask({ 1, 96 / 255, 0 }, 0.10, 32, false)
end)
registerImageDisplayable("mask_test2", function()
    return animatedMask({ 1, 1, 1 }, 0.03, 16, false)
end)
registerImageDisplayable("mask_test3", function()
    return animatedMask({ 1, 96 / 255, 0 }, 0.10, 32, true)
end)
registerImageDisplayable("mask_test4", function()
    return animatedMask({ 1, 1, 1 }, 0.03, 16, true)
end)
registerImageDisplayable("mask_2", function()
    return scrollingMask("mask_2.png", 1200)
end)
registerImageDisplayable("mask_3", function()
    return scrollingMask("mask_3.png", 180)
end)

loadImage("monika_room", monikaPath .. "monika_room.png")
registerImageDisplayable("monika_room_highlight", pulsingImage(
    love.graphics.newImage(monikaPath .. "monika_room_highlight.png")
))
loadImage("monika_bg", monikaPath .. "monika_bg.png")
registerImageDisplayable("monika_bg_highlight", pulsingImage(
    love.graphics.newImage(monikaPath .. "monika_bg_highlight.png")
))
loadImage("monika_scare", monikaPath .. "monika_scare.png")
registerImageDisplayable("monika_body_glitch1", animatedImage({
    { "monika_glitch1.png", 0.15 },
    { "monika_glitch2.png", 0.15 },
    { "monika_glitch1.png", 0.15 },
    { "monika_glitch2.png", 1.00 },
    { "monika_glitch1.png", 0.15 },
    { "monika_glitch2.png", 0.15 },
    { "monika_glitch1.png", 0.15 },
    { "monika_glitch2.png" },
}))
registerImageDisplayable("monika_body_glitch2", animatedImage({
{ "monika_glitch3.png", 0.15 },
    { "monika_glitch4.png", 0.15 },
    { "monika_glitch3.png", 0.15 },
    { "monika_glitch4.png", 1.00 },
    { "monika_glitch3.png", 0.15 },
    { "monika_glitch4.png", 0.15 },
    { "monika_glitch3.png", 0.15 },
    { "monika_glitch4.png" },
}))
loadImage("room_glitch", monikaPath .. "monika_bg_glitch.png")
registerImageDisplayable("room_mask", function()
    return maskComposite(false)
end)
registerImageDisplayable("room_mask2", function()
    return maskComposite(true)
end)
loadImage("splash-glitch2", "images/bg/splash-glitch2.png")
registerImageDisplayable("m_rectstatic", function()
    return rectangleStatic(nil, nil, 32)
end)
registerImageDisplayable("m_rectstatic2", function()
    return rectangleStatic("gui/logo.png", { 100, 100, 128, 128 }, 2)
end)
registerImageDisplayable("m_rectstatic3", function()
    return rectangleStatic("gui/menu_art_s.png", { 100, 100, 64, 64 }, 2)
end)
registerImageDisplayable("fake_skip_indicator", function()
    local font = love.graphics.newFont(20)
    local displayable = { elapsed = 0, font = font }

    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
    end

    function displayable:draw(alpha)
        love.graphics.setFont(self.font)
        love.graphics.setColor(1, 1, 1, alpha)
        love.graphics.print("Skipping", 1080, 22)
        for index = 1, 3 do
            local phase = (self.elapsed - (index - 1) * 0.2) % 0.6
            love.graphics.setColor(1, 1, 1, alpha * (phase < 0.3 and 1 or 0.35))
            love.graphics.print(">", 1165 + index * 14, 22)
        end
    end

    function displayable:release()
        self.font:release()
    end

    return displayable
end)

return ch30effects
