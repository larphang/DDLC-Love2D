label("after_load")

callback(function()
    if anticheat == 0 then
        anticheat = persistent.anticheat
    end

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
        discardLoadedDialogueResume()
        jump(persistent.autoload)

        return
    elseif anticheat ~= persistent.anticheat then
        print(anticheat, persistent.anticheat)
        stopMusic()
        scene("black")
        say(nil, "The save file could not be loaded.")
        say(nil, "Are you trying to cheat?")
        show("monika", "1", { at = "t11" })
        say("Monika", "You're so funny" .. (persistent.playername == "" and "." or ", [persistent.playername]."))
        callback(function()
            __canQuit = true
            love.event.push("quit", "restart")
        end)

        return
    end

    if persistent.autoload ~= "" then
        s_name = "Sayori"
        n_name = "Natsuki"
        y_name = "Yuri"
        m_name = "Monika"
    end

    if resumeLoadedDialogue() then
        return
    end

    jump(persistent.autoload ~= "" and persistent.autoload or "start")
end)
