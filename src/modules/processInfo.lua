local processInfo = {}

local function run(command)
    local pipe, openError = io.popen(command, "r")
    if not pipe then
        return nil, tostring(openError)
    end

    local output = pipe:read("*a")
    local succeeded, reason, code = pipe:close()
    if not succeeded then
        return nil, string.format("%s (%s)", tostring(reason), tostring(code))
    end

    return output
end

local function normalizeProcessName(name)
    return name:lower():gsub("^.*\\", ""):gsub("%s+", "")
end

local function parseWmic(output)
    local processes = {}
    for line in output:gmatch("[^\r\n]+") do
        local name = normalizeProcessName(line)
        if name:match("%.exe$") then
            processes[#processes + 1] = name
        end
    end
    return processes
end

local function parseTasklist(output)
    local processes = {}
    for line in output:gmatch("[^\r\n]+") do
        local name = line:match('^"([^"]+)"')
        if name then
            processes[#processes + 1] = normalizeProcessName(name)
        end
    end
    return processes
end

function processInfo.initialize()
    local processes = {}
    local currentUser = ""

    if love.system.getOS() == "Windows" then
        local output, wmicError = run("wmic process get Description 2>NUL")
        if output then
            processes = parseWmic(output)
        end

        if #processes == 0 then
            local tasklistOutput, tasklistError = run("tasklist /FO CSV /NH")
            if tasklistOutput then
                processes = parseTasklist(tasklistOutput)
            else
                print("[Startup] Unable to enumerate processes with WMIC or tasklist: "
                    .. tostring(wmicError) .. "; " .. tostring(tasklistError))
            end
        end

        for _, name in ipairs({ "LOGNAME", "USER", "LNAME", "USERNAME" }) do
            local user = os.getenv(name)
            if user and user ~= "" then
                currentUser = user
                break
            end
        end
    end

    process_list = processes
    currentuser = currentUser
    return processes, currentUser
end

function processInfo.containsAny(processes, names)
    local present = {}
    for _, name in ipairs(processes or {}) do
        present[normalizeProcessName(tostring(name))] = true
    end
    for _, name in ipairs(names or {}) do
        if present[normalizeProcessName(name)] then
            return true
        end
    end
    return false
end

return processInfo
