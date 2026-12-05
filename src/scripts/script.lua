label("start")

callback(function()
    anticheat = persistent.anticheat
end)

callback(function()
    chapter = 0
end)

callback(function()
    _dismiss_pause = config.developer
end)

callback(function()
    s_name = "???"
end)
callback(function()
    m_name = "Girl 3"
end)
callback(function()
    n_name = "Girl 2"
end)
callback(function()
    y_name = "Girl 1"
end)

callback(function()
    quick_menu = true
end)
callback(function()
    style.say_dialogue = style.normal
end)
callback(function()
    in_sayori_kill = nil
end)
callback(function()
    allow_skipping = true
end)
callback(function()
    config.allow_skipping = true
end)

callback(function()
    if persistent.playthrough == 0 then
        call("__rpy_if_5cf894b91b5bcff8", nil, true)
    elseif persistent.playthrough == 1 then
        call("__rpy_if_a9417dc120c15879", nil, true)
    elseif persistent.playthrough == 2 then
        call("__rpy_if_bd662aaca04ac32f", nil, true)
    elseif persistent.playthrough == 3 then
        call("__rpy_if_7411f137f0c44054", nil, true)
    elseif persistent.playthrough == 4 then
        call("__rpy_if_5424daea32502849", nil, true)
    end
end)
label("__rpy_if_5cf894b91b5bcff8")

callback(function()
    chapter = 0
end)
call("ch0_main")

call("poem")

callback(function()
    chapter = 1
end)
call("ch1_main")
call("poemresponse_start")
call("ch1_end")

call("poem")

callback(function()
    chapter = 2
end)
call("ch2_main")
call("poemresponse_start")
call("ch2_end")

call("poem")

callback(function()
    chapter = 3
end)
call("ch3_main")
call("poemresponse_start")
call("ch3_end")

callback(function()
    chapter = 4
end)
call("ch4_main")

-- ADVANCED RENPY: python:
-- PYTHON: try: renpy.file(config.basedir + "/hxppy thxughts.png")
-- PYTHON: except: open(config.basedir + "/hxppy thxughts.png", "wb").write(renpy.file("hxppy thxughts.png").read())
callback(function()
    love.filesystem.write("hxppy thxughts.png", love.filesystem.read("assets/hxppy thxughts.png"))
    chapter = 5
end)
call("ch5_main")

call("endgame")

returnDialogue()
returnDialogue(true)
label("__rpy_if_a9417dc120c15879")
callback(function()
    chapter = 0
end)
call("ch10_main")
jump("playthrough2")

returnDialogue(true)
label("__rpy_if_bd662aaca04ac32f")

callback(function()
    chapter = 0
end)
call("ch20_main")

jump("playthrough2")
label("playthrough2")

call("poem")
-- ADVANCED RENPY: python:
-- PYTHON: try: renpy.file(config.basedir + "/CAN YOU HEAR ME.txt")
-- PYTHON: except: open(config.basedir + "/CAN YOU HEAR ME.txt", "wb").write(renpy.file("CAN YOU HEAR ME.txt").read())
callback(function()
    love.filesystem.write("CAN YOU HEAR ME.txt", love.filesystem.read("assets/data/CAN YOU HEAR ME.txt"))
    chapter = 1
end)
call("ch21_main")
call("poemresponse_start")
call("ch21_end")

call("poem", { false })
-- ADVANCED RENPY: python:
-- PYTHON: try: renpy.file(config.basedir + "/iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii.txt")
-- PYTHON: except: open(config.basedir + "/iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii.txt", "wb").write(renpy.file("iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii.txt").read())
callback(function()
    love.filesystem.write("iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii.txt", love.filesystem.read("assets/data/iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii.txt"))
    chapter = 2
end)
call("ch22_main")
call("poemresponse_start")
call("ch22_end")

call("poem", { false })

callback(function()
    chapter = 3
end)
call("ch23_main")
callback(function()
    if y_appeal >= 3 then
        call("__rpy_if_fec43d9e097988af", nil, true)
    else
        call("__rpy_if_32ac80c14fa551e1", nil, true)
    end
end)
label("__rpy_if_fec43d9e097988af")
call("poemresponse_start2")
returnDialogue(true)
label("__rpy_if_32ac80c14fa551e1")
call("poemresponse_start")
returnDialogue(true)
label("playthrough2")
callback(function()
    if persistent.demo then
        call("__rpy_if_f264b637a39be0f3", nil, true)
    end
end)
label("__rpy_if_f264b637a39be0f3")
stopMusic({ fadeout = 2.0 })
scene("black", "dissolve_cg")
say(nil, "End of demo")
returnDialogue()
returnDialogue(true)
label("playthrough2")
call("ch23_end")

returnDialogue()
returnDialogue(true)
label("__rpy_if_7411f137f0c44054")
jump("ch30_main")
returnDialogue(true)
label("__rpy_if_5424daea32502849")

callback(function()
    chapter = 0
end)
call("ch40_main")
jump("credits")
returnDialogue(true)
label("start")
jump("endgame")
label("endgame", { "pause_length" }, { pause_length = 4.0 })
callback(function()
    quick_menu = false
end)
stopMusic({ fadeout = 2.0 })
scene("black")
show("end", nil, {})
transition("dissolve_scene_full")
--pause(pause_length)
callback(function()
    -- quick_menu = true
    -- state.switch(splashScreen)
    Timer.after(pause_length, function()
        quick_menu = true
        state.switch(splashScreen)
    end)
end)
returnDialogue()
-- RENPY: # Decompiled by unrpyc: https://github.com/CensoredUsername/unrpyc
