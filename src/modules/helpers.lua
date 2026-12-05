local utf8 = require("utf8")

function ParticleBurst(img, explodeTime, numParticles, particleTime, particleXSpeed, particleYSpeed)
    local particle = {}
    particle.image = img
    particle.x, particle.y = 0, 0
    particle.scale = 1
    particle.alpha = 1
    particle.particles = {}
    particle.explodeTime = explodeTime
    particle.numParticles = numParticles
    particle.particleTime = particleTime
    particle.particleXSpeed = particleXSpeed
    particle.particleYSpeed = particleYSpeed
    particle.update = function(self, dt)
        if self.explodeTime > 0 then
            self.explodeTime = self.explodeTime - dt
        else
            for i = 1, self.numParticles do
                local p = {}
                p.x = 224
                p.y = 104
                -- circular explosion based off particleXSpeed and particleYSpeed
                local angle = love.math.random() * math.pi * 2
                local speed = love.math.random() * math.sqrt(self.particleXSpeed ^ 2 + self.particleYSpeed ^ 2)
                p.vx = math.cos(angle) * speed
                p.vy = math.sin(angle) * speed
                p.timer = 0
                table.insert(self.particles, p)
                self.numParticles = self.numParticles - 1
            end
            self.explodeTime = -1
        end

        for i, v in ipairs(self.particles) do
            v.x = v.x + v.vx
            v.y = v.y + v.vy
            v.timer = v.timer + dt
            if v.timer > self.particleTime then
                table.remove(self.particles, i)
            end
        end
    end
    particle.draw = function(self)
        for i, v in ipairs(self.particles) do
            love.graphics.push()
            love.graphics.scale(self.scale)
            love.graphics.translate(self.x, self.y)
            love.graphics.setColor(1, 1, 1, self.alpha)
            love.graphics.draw(self.image, v.x, v.y)
            love.graphics.setColor(1, 1, 1)
            love.graphics.pop()
        end
    end

    particle_fadeout(particle)
    return particle
end

function TextButton(text, action)
    local button = {}
    button.x, button.y = 0, 0
    button.text = text
    button.action = action
    button.hover = false
    button.idleInner = { 1, 1, 1 }
    button.idleOuter = { 190 / 255, 93 / 255, 158 / 255 }
    button.hoverInner = { 1, 1, 1 }
    button.hoverOuter = { 1, 170 / 255, 204 / 255 }
    button.width = 0
    button.height = 0
    button.font = nameFont
    button.hoverSound = hoverSound
    button.playedHoverSound = false
    button.thickness = 3

    button.update = function(self, dt)
        self.width = self.font:getWidth(self.text) * 1.15
        self.height = self.font:getHeight() * 1.15
        local mx, my = love.mouse.getPosition()
        if mx > self.x and mx < self.x + self.width and my > self.y and my < self.y + self.height then
            self.hover = true
            if not self.playedHoverSound then
                self.hoverSound:clone():play()
                self.playedHoverSound = true
            end
        else
            self.hover = false
            self.playedHoverSound = false
        end
    end

    button.draw = function(self)
        local lastFont = love.graphics.getFont()
        love.graphics.setFont(self.font)
        for i = -self.thickness, self.thickness do
            for j = -self.thickness, self.thickness do
                love.graphics.setColor(self.hover and self.hoverOuter or self.idleOuter)
                love.graphics.print(self.text, self.x + i, self.y + j, 0, 1.15, 1.15)
            end
        end

        love.graphics.setColor(self.hover and self.hoverInner or self.idleInner)
        love.graphics.print(self.text, self.x, self.y, 0, 1.15, 1.15)

        love.graphics.setColor(1, 1, 1)
        love.graphics.setFont(lastFont)
    end

    return button
end

function Text(text)
    local t = {}
    t.x, t.y = 0, 0
    t.text = text
    t.inner = { 1, 1, 1 }
    t.outer = { 0, 0, 0 }
    t.width = 0
    t.height = 0
    t.font = nameFont
    t.thickness = 3

    t.update = function(self, dt)
        self.width = self.font:getWidth(self.text) * 1.15
        self.height = self.font:getHeight() * 1.15
    end

    t.draw = function(self)
        if self.text == "" then
            return
        end
        local lastFont = love.graphics.getFont()
        love.graphics.setFont(self.font)
        if self.thickness > 0 then
            for i = -self.thickness, self.thickness do
                for j = -self.thickness, self.thickness do
                    love.graphics.setColor(self.outer)
                    if not self.align then
                        love.graphics.print(self.text, self.x + i, self.y + j, 0, 1.15, 1.15)
                    else
                        love.graphics.printf(self.text, self.x + i, self.y + j, love.graphics.getWidth(), self.align)
                    end
                end
            end
        end
        love.graphics.setColor(self.inner)
        if not self.align then
            love.graphics.print(self.text, self.x, self.y, 0, 1.15, 1.15)
        else
            love.graphics.printf(self.text, self.x, self.y, love.graphics.getWidth(), self.align)
        end

        love.graphics.setColor(1, 1, 1)
        love.graphics.setFont(lastFont)
    end

    return t
end

-- DialogueText, has value for limit (same code as Text), if limit is 0, then set to default (love.graphics.getWidth())
function DialogueText(text, limit)
    local t = {}
    t.x, t.y = 0, 0
    t.text = text
    t.inner = { 1, 1, 1 }
    t.outer = { 0, 0, 0 }
    t.width = 0
    t.height = 0
    t.font = nameFont
    t.thickness = 3
    t.limit = limit or love.graphics.getWidth()
    t.align = "left"

    local function addLetterSpacing(value, spacing)
        if not spacing or spacing <= 0 or value == "" then
            return value
        end

        -- printf has no tracking support, so use hair spaces for its outline pass.
        local spacer = "\226\128\138\226\128\138\226\128\138"
        local parts = {}
        local count, invalidByte = utf8.len(value)
        assert(count, "dialogue text contains invalid UTF-8 at byte " .. tostring(invalidByte))
        for index = 1, count do
            local startByte = utf8.offset(value, index)
            local nextByte = utf8.offset(value, index + 1)
            parts[#parts + 1] = value:sub(startByte, (nextByte or (#value + 1)) - 1)
            if index < count then
                parts[#parts + 1] = spacer
            end
        end
        return table.concat(parts)
    end

    local function applyLetterSpacing(value, spacing)
        if type(value) ~= "table" then
            return addLetterSpacing(value, spacing)
        end

        local formatted = {}
        for _, segment in ipairs(value) do
            if type(segment) == "table" then
                formatted[#formatted + 1] = segment
            else
                formatted[#formatted + 1] = addLetterSpacing(segment, spacing)
            end
        end
        return formatted
    end

    local function drawTaggedText(self, overrideColor, offsetX, offsetY)
        if self.align ~= "left" then
            love.graphics.setColor(overrideColor or self.inner)
            love.graphics.printf(
                self.richText or self.text,
                self.x + (offsetX or 0),
                self.y + (offsetY or 0),
                self.limit,
                self.align
            )
            return
        end

        local spans = self.italicSpans or {}
        local colorSpans = self.colorSpans or {}
        local italicIndex = 1
        local colorIndex = 1
        local originX = self.x + (offsetX or 0)
        local x = originX
        local y = self.y + (offsetY or 0)
        local previousCharacter = ""
        local count, invalidByte = utf8.len(self.text)
        assert(count, "dialogue text contains invalid UTF-8 at byte " .. tostring(invalidByte))

        for index = 1, count do
            local startByte = utf8.offset(self.text, index)
            local nextByte = utf8.offset(self.text, index + 1)
            local character = self.text:sub(startByte, (nextByte or (#self.text + 1)) - 1)

            if character == "\n" then
                x = originX
                y = y + self.font:getHeight()
                previousCharacter = ""
            else
                local kerning = 0
                if previousCharacter ~= "" and self.font.getKerning then
                    kerning = self.font:getKerning(previousCharacter, character)
                end

                local characterWidth = self.font:getWidth(character)
                if x > originX and x - originX + kerning + characterWidth > self.limit then
                    x = originX
                    y = y + self.font:getHeight()
                    previousCharacter = ""
                    kerning = 0
                end

                x = x + kerning
                while spans[italicIndex] and spans[italicIndex].last < index do
                    italicIndex = italicIndex + 1
                end
                while colorSpans[colorIndex] and colorSpans[colorIndex].last < index do
                    colorIndex = colorIndex + 1
                end

                local isItalic = spans[italicIndex]
                    and spans[italicIndex].first <= index
                    and spans[italicIndex].last >= index
                local color = colorSpans[colorIndex]
                    and colorSpans[colorIndex].first <= index
                    and colorSpans[colorIndex].last >= index
                    and colorSpans[colorIndex].color
                love.graphics.setColor(overrideColor or color or self.inner)

                if isItalic then
                    love.graphics.push()
                    love.graphics.translate(x, y)
                    love.graphics.shear(-0.2, 0)
                    love.graphics.print(character, 0, 0)
                    love.graphics.pop()
                else
                    love.graphics.print(character, x, y)
                end

                x = x + characterWidth + (self.letterSpacing or 0)
                previousCharacter = character
            end
        end
    end

    t.update = function(self, dt)
        local content = applyLetterSpacing(self.text, self.letterSpacing)
        self.width = type(content) == "string" and self.font:getWidth(content) * 1.15 or 0
        self.height = self.font:getHeight() * 1.15
    end

    t.draw = function(self)
        if self.text == "" or self.text == nil then
            return
        end
        local lastFont = love.graphics.getFont()
        love.graphics.setFont(self.font)
        local plainText = applyLetterSpacing(self.text, self.letterSpacing)
        local formattedText = applyLetterSpacing(self.richText or self.text, self.letterSpacing)
        local hasCustomFormatting = (self.italicSpans and #self.italicSpans > 0)
            or (self.letterSpacing and self.letterSpacing > 0)
        if self.thickness > 0 then
            if hasCustomFormatting then
                if self.thickness <= 3 then
                    for i = -self.thickness, self.thickness do
                        for j = -self.thickness, self.thickness do
                            drawTaggedText(self, self.outer, i, j)
                        end
                    end
                else
                    local radii = { self.thickness * 0.25, self.thickness * 0.5, self.thickness * 0.75, self.thickness }
                    for _, radius in ipairs(radii) do
                        for direction = 0, 7 do
                            local angle = direction * math.pi / 4
                            local offsetX = math.floor(math.cos(angle) * radius + 0.5)
                            local offsetY = math.floor(math.sin(angle) * radius + 0.5)
                            drawTaggedText(self, self.outer, offsetX, offsetY)
                        end
                    end
                end
            elseif self.thickness <= 3 then
                for i = -self.thickness, self.thickness do
                    for j = -self.thickness, self.thickness do
                        love.graphics.setColor(self.outer)
                        love.graphics.printf(plainText, self.x + i, self.y + j, self.limit, t.align)
                    end
                end
            else
                local radii = { self.thickness * 0.25, self.thickness * 0.5, self.thickness * 0.75, self.thickness }
                for _, radius in ipairs(radii) do
                    for direction = 0, 7 do
                        local angle = direction * math.pi / 4
                        local offsetX = math.floor(math.cos(angle) * radius + 0.5)
                        local offsetY = math.floor(math.sin(angle) * radius + 0.5)
                        love.graphics.setColor(self.outer)
                        love.graphics.printf(plainText, self.x + offsetX, self.y + offsetY, self.limit, t.align)
                    end
                end
            end
        end
        love.graphics.setColor(self.inner)
        if hasCustomFormatting then
            drawTaggedText(self)
        else
            love.graphics.printf(formattedText, self.x, self.y, self.limit, t.align)
        end

        love.graphics.setColor(1, 1, 1)
        love.graphics.setFont(lastFont)
    end

    return t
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

local function concat(table, sep)
    local str = ""
    for i, v in ipairs(table) do
        str = str .. tostring(v)
        if i < #table then
            str = tostring(str) .. sep
        end
    end
    return str
end

function savePersistent()
    persistent.sname = sayers["s"]
    persistent.mname = sayers["m"]
    persistent.nname = sayers["n"]
    persistent.yname = sayers["y"]

    local persistentString = ""

    for k, v in pairs(persistent) do
        --[[ persistentString = persistentString .. k .. "=" .. tostring(v) .. "\n" ]]
        if type(v) == "table" then
            local value
            if k == "special_poems" then
                value = concat({ v[0], v[1], v[2] }, ",")
            else
                value = concat(v, ",")
            end
            persistentString = persistentString .. k .. "=" .. value .. "\n"
        else
            persistentString = persistentString .. k .. "=" .. tostring(v) .. "\n"
        end
    end

    love.filesystem.write("persistent", persistentString)

    print("Saved persistent data.")

    return true
end

function loadPersistent()
    if not love.filesystem.getInfo("persistent") then
        print("No persistent data found.")
        return false
    end

    local persistentString = love.filesystem.read("persistent")

    for line in persistentString:gmatch("[^\r\n]+") do
        local key, value = line:match("([^=]+)=([^=]+)")
        if not value then
            key = line:match("([^=]+)=")
            value = nil
            goto continue
        end
        if value:find(",") then
            local tbl = {}
            for v in value:gmatch("([^,]+)") do
                if tonumber(v) then
                    table.insert(tbl, tonumber(v))
                elseif v == "true" then
                    table.insert(tbl, true)
                elseif v == "false" then
                    table.insert(tbl, false)
                else
                    table.insert(tbl, v)
                end
            end
            if key == "special_poems" then
                local zeroBased = {}
                for i, poem in ipairs(tbl) do
                    zeroBased[i - 1] = poem
                end
                tbl = zeroBased
            end
            persistent[key] = tbl
        else
            if tonumber(value) then
                persistent[key] = tonumber(value)
            elseif value == "true" then
                persistent[key] = true
            elseif value == "false" then
                persistent[key] = false
            else
                persistent[key] = value
            end
        end

        ::continue::
        persistent[key] = persistent[key] or nil
    end

    print("Loaded persistent data.")

    return true
end
