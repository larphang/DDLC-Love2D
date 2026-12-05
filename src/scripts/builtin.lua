label("after_load")

callback(function()
    if persistent.playthrough == 0 then
        restore_all_characters()
    end

    if persistent.yuri_kill > 0 and persistent.autoload == "yuri_kill_2" then
        if persistent.yuri_kill >= 1380 then
            persistent.yuri_kill = 1440
        elseif persistent.yuri_kill >= 1180 then
            persistent.yuri_kill = 1380
        elseif persistent.yuri_kill >= 1120 then
            persistent.yuri_kill = 1180
        elseif persistent.yuri_kill >= 920 then
            persistent.yuri_kill = 1120
        elseif persistent.yuri_kill >= 720 then
            persistent.yuri_kill = 920
        elseif persistent.yuri_kill >= 660 then
            persistent.yuri_kill = 720
        elseif persistent.yuri_kill >= 460 then
            persistent.yuri_kill = 660
        elseif persistent.yuri_kill >= 260 then
            persistent.yuri_kill = 460
        elseif persistent.yuri_kill >= 200 then
            persistent.yuri_kill = 260
        else
            persistent.yuri_kill = 200
        end
        jump(persistent.autoload)

        return
        --[[ elseif (anticheat or persistent.anticheat) ~= persistent.anticheat then
        stopMusic()
        scene("black")
        say(nil, "The save file could not be loaded.")
        say(nil, "Are you trying to cheat?")
        callback(function()
            m_name = "Monika"
        end)
        show("monika", "1", { at = "t11" })
        say("m", "You're so funny" .. (persistent.playername == "" and "." or ", [persistent.playername]."))
        callback(function()
            __canQuit = true
            love.event.push("quit", "restart")
        end)

        return ]]
    end

    jump("start")
end)
