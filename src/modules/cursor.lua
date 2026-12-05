local cursor = {}

local frames = {}
local generation = 0

local animation = {
    active = nil,
    index = 1,
    timer = 0,
    interval = 0.1,
}

local function loadFrame(frame)
    assert(type(frame) == "table", "cursor frame must be a table")

    local path = frame[1]
    local hotspotX = frame[2] or 0
    local hotspotY = frame[3] or 0

    assert(type(path) == "string", "cursor frame requires an image path")

    local key = path .. "\0" .. hotspotX .. "\0" .. hotspotY

    if frames[key] then
        return frames[key]
    end

    local imageData = love.image.newImageData("assets/" .. path)
    local nativeCursor = love.mouse.newCursor(imageData, hotspotX, hotspotY)

    imageData:release()

    frames[key] = nativeCursor
    return nativeCursor
end

local function setFrame(index)
    if not animation.active then
        return
    end

    animation.index = index
    love.mouse.setCursor(animation.active[index])
end

function cursor.setAnimation(frameList, interval)
    assert(
        type(frameList) == "table" and #frameList > 0,
        "cursor animation requires frames"
    )

    generation = generation + 1

    animation.active = {}

    for index, frame in ipairs(frameList) do
        animation.active[index] = loadFrame(frame)
    end

    animation.index = 1
    animation.timer = 0
    animation.interval = interval or 0.1

    assert(animation.interval > 0, "cursor animation interval must be positive")

    love.mouse.setVisible(true)
    setFrame(1)
end

function cursor.update(dt)
    if not animation.active then
        return
    end

    animation.timer = animation.timer + dt

    while animation.timer >= animation.interval do
        animation.timer = animation.timer - animation.interval

        local nextIndex = animation.index % #animation.active + 1
        setFrame(nextIndex)
    end
end

function cursor.reset()
    generation = generation + 1

    animation.active = nil
    animation.index = 1
    animation.timer = 0

    love.mouse.setCursor()
    love.mouse.setVisible(true)
end

return cursor
