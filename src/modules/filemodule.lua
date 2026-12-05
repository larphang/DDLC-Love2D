local filesystem = love.filesystem

if not filesystem.isFused() then
    return
end

local baseDirectory = filesystem.getSourceBaseDirectory()
local separator = package.config:sub(1, 1)
local original = {
    createDirectory = filesystem.createDirectory,
    getInfo = filesystem.getInfo,
    getSaveDirectory = filesystem.getSaveDirectory,
    read = filesystem.read,
    remove = filesystem.remove,
    write = filesystem.write,
}

local function resolvePath(name)
    if type(name) ~= "string" or name == "" or name:find("%z") then
        return nil, "path must be a non-empty relative string"
    end

    name = name:gsub("\\", "/")
    if name:sub(1, 1) == "/" or name:match("^%a:") then
        return nil, "absolute paths are not allowed"
    end

    local parts = {}
    for part in name:gmatch("[^/]+") do
        if part == ".." then
            return nil, "path must stay inside the game directory"
        elseif part ~= "." then
            parts[#parts + 1] = part
        end
    end
    if #parts == 0 then
        return nil, "path must name a file or directory"
    end

    return baseDirectory .. separator .. table.concat(parts, separator)
end

local function getNativeInfo(path)
    local file = io.open(path, "rb")
    if file then
        local size = file:seek("end")
        file:close()
        return {
            type = "file",
            size = size or 0,
        }
    end

    local exists = os.rename(path, path)
    if exists then
        return {
            type = "directory",
            size = 0,
        }
    end
    return nil
end

local function readNative(path, size)
    local file, message = io.open(path, "rb")
    if not file then
        return nil, message
    end

    local contents, readMessage = file:read(size or "*a")
    file:close()
    if contents == nil then
        return nil, readMessage
    end
    return contents, #contents
end

local function getString(data)
    if type(data) == "string" then
        return data
    end
    if type(data) == "userdata" and data.getString then
        return data:getString()
    end
    return nil, "data must be a string or FileData"
end

local function writeNative(path, data, size)
    local contents, message = getString(data)
    if not contents then
        return false, message
    end
    if size then
        contents = contents:sub(1, size)
    end

    local file, openMessage = io.open(path, "wb")
    if not file then
        return false, openMessage
    end

    local success, writeMessage = file:write(contents)
    if not success then
        file:close()
        return false, writeMessage
    end

    local closeSuccess, closeMessage = file:close()
    if not closeSuccess then
        return false, closeMessage
    end
    return true, #contents
end

local function shellQuote(path)
    if separator == "\\" then
        return '"' .. path:gsub('"', '""') .. '"'
    end
    return "'" .. path:gsub("'", "'\\''") .. "'"
end

local function createNativeDirectory(path)
    local command
    if separator == "\\" then
        command = "mkdir " .. shellQuote(path) .. " >NUL 2>NUL"
    else
        command = "mkdir -p " .. shellQuote(path) .. " >/dev/null 2>&1"
    end
    local result, reason, code = os.execute(command)

    local info = getNativeInfo(path)
    if info and info.type == "directory" then
        return true
    end
    if result == true or result == 0 or code == 0 then
        return true
    end
    return false, reason or ("unable to create directory (exit code " .. tostring(code) .. ")")
end

filesystem.getSaveDirectory = function()
    local path = baseDirectory
    -- remove *.exe from the end of the path if it exists
    path = path:gsub("%.[Ee][Xx][Ee]$", "")
    return path
end

filesystem.read = function(name, size)
    local path, message = resolvePath(name)
    if not path then
        return nil, message
    end

    local contents, readMessage = readNative(path, size)
    if contents ~= nil then
        return contents, readMessage
    end
    if getNativeInfo(path) then
        return nil, readMessage
    end
    return original.read(name, size)
end

filesystem.write = function(name, data, size)
    local path, message = resolvePath(name)
    if not path then
        return false, message
    end
    return writeNative(path, data, size)
end

filesystem.getInfo = function(name, filter)
    local path = resolvePath(name)
    if path then
        local info = getNativeInfo(path)
        if info then
            if filter and not filter(info) then
                return nil
            end
            return info
        end
    end
    return original.getInfo(name, filter)
end

filesystem.remove = function(name)
    local path, message = resolvePath(name)
    if not path then
        return false, message
    end
    return os.remove(path)
end

filesystem.createDirectory = function(name)
    local path, message = resolvePath(name)
    if not path then
        return false, message
    end
    return createNativeDirectory(path)
end

return filesystem
