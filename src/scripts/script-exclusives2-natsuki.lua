-- ADVANCED RENPY: init python
-- PYTHON: class RectCluster(object):
-- PYTHON: def __init__(self, theDisplayable, numRects=12, areaWidth = 30, areaHeight = 30):
-- PYTHON: self.sm = SpriteManager(update=self.update)
-- PYTHON: self.rects = [ ]
-- PYTHON: self.displayable = theDisplayable
-- PYTHON: self.numRects = numRects
-- PYTHON: self.areaWidth = areaWidth
-- PYTHON: self.areaHeight = areaHeight
-- PYTHON
-- PYTHON: for i in range(self.numRects):
-- PYTHON: self.add(self.displayable)
-- PYTHON
-- PYTHON: def add(self, d):
-- PYTHON: s = self.sm.create(d)
-- PYTHON: s.x = (random.random() - 0.5) * self.areaWidth * 2
-- PYTHON: s.y = (random.random() - 0.5) * self.areaHeight * 2
-- PYTHON: s.width = random.random() * self.areaWidth / 2
-- PYTHON: s.height = random.random() * self.areaHeight / 2
-- PYTHON: self.rects.append(s)
-- PYTHON
-- PYTHON: def update(self, st):
-- PYTHON: for s in self.rects:
-- PYTHON: s.x = (random.random() - 0.5) * self.areaWidth * 2
-- PYTHON: s.y = (random.random() - 0.5) * self.areaHeight * 2
-- PYTHON: s.width = random.random() * self.areaWidth / 2
-- PYTHON: s.height = random.random() * self.areaHeight / 2
-- PYTHON: return 0
-- PYTHON
-- ADVANCED RENPY: image n_rects_ghost1:
-- ADVANCED RENPY: image n_rects_ghost2:
-- ADVANCED RENPY: image n_rects_ghost3:
-- ADVANCED RENPY: image n_rects_ghost4:
-- ADVANCED RENPY: image n_rects_ghost5:
local function makeRectCluster(x, y, fadesIn, jumps)
    local displayable = { elapsed = 0, rectangles = {} }

    local function randomizeRectangles()
        for index = 1, 4 do
            displayable.rectangles[index] = {
                x = (love.math.random() - 0.5) * 30,
                y = (love.math.random() - 0.5) * 10,
                width = love.math.random() * 7.5,
                height = love.math.random() * 2.5,
            }
        end
    end

    randomizeRectangles()

    function displayable:tick(dt)
        self.elapsed = self.elapsed + dt
        randomizeRectangles()
    end

    function displayable:draw(alpha)
        local opacity = 1
        if fadesIn then
            local progress = math.max(0, math.min((self.elapsed - 8) / 12, 1))
            opacity = 1 - (1 - progress) ^ 3
        end

        local zoom, offsetX, offsetY = 1, 0, 0
        if jumps then
            local progress = math.max(0, math.min((self.elapsed - 0.5) / 0.25, 1))
            local eased = 1 - (1 - progress) ^ 3
            zoom = 1 + 3.5 * eased
            offsetX = 250 * eased
            offsetY = jumps * eased
        end

        love.graphics.push()
        love.graphics.translate(x + offsetX, y + offsetY)
        love.graphics.scale(zoom, zoom)
        love.graphics.setColor(0, 0, 0, (alpha or 1) * opacity)
        for _, rectangle in ipairs(self.rectangles) do
            love.graphics.rectangle(
                "fill",
                rectangle.x,
                rectangle.y,
                rectangle.width,
                rectangle.height
            )
        end
        love.graphics.pop()
    end

    return displayable
end

registerImageDisplayable("n_rects_ghost1", function()
    return makeRectCluster(580, 270, true)
end)
registerImageDisplayable("n_rects_ghost2", function()
    return makeRectCluster(652, 264, true)
end)
registerImageDisplayable("n_rects_ghost3", function()
    return makeRectCluster(616, 310, true)
end)
registerImageDisplayable("n_rects_ghost4", function()
    return makeRectCluster(735, 310, false, -250)
end)
registerImageDisplayable("n_rects_ghost5", function()
    return makeRectCluster(740, 376, false, -100)
end)

label("natsuki_exclusive2_1")
scene("club_day")
transition("wipeleft_scene")
say("n", "Ugh...!")
say(nil, "I hear Natsuki utter an exasperated sigh from within the closet.")
say(nil, "She seems to be annoyed by something.")
say(nil, "I approach her, in case she needs a hand.")
playMusic("t6", { fadeout = 1 })
scene("closet")
show("natsuki", "4r", { zorder = 2, at = "t11" })
transition("wipeleft_scene")
callback(function()
    style.say_dialogue = style.normal
end)
say("mc", "You looking for something in there?")
callback(function()
    style.say_dialogue = style.edited
end)
say("n", "fucking monikammmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmm", "4x")
callback(function()
    style.say_dialogue = style.normal
end)
-- RENPY: $ _history_list[-1].what = "Freaking Monika..."
callback(function()
    _history_list[-1].what = "Freaking Monika..."
end)
say("n", "She never puts my stuff back in the right spot!")
say("n", "What's the point in keeping your collection organized if someone else is just gonna mess it up?")
say(nil, "Natsuki slides a bunch of stacked books and boxes across the shelf.")
say("mc", "Manga...")
say("n", "You read manga, right?", "2c")
say("mc", "Ah--")
say("mc", "...Sometimes...")
say(nil, "Manga is one of those things where you can't admit you're really into it until you figure out where the other person stands.")
say("mc", "...How did you know, anyway?")
say("n", "I heard you bring it up at some point.", "2k")
say("n", "Besides, it's kind of written on your face.")
say(nil, "What's that supposed to mean...?")
say("mc", "I-I see...")
say(nil, "There's a lone volume of manga amidst a stack of various books on the side of one of the shelves.")
say(nil, "Curious, I pull it out of the stack.")
say("n", "{i}There{/i} it is!", "1b")
say(nil, "Natsuki snatches it out of my hand.")
say(nil, "She then turns to a box of manga and slips the volume right into the middle of the rest.")
say("n", "Aah, much better!", "4d")
say("n", "Seeing a box set with one book missing is probably the most irritating sight in the world.")
say("mc", "I know that feel...")
say(nil, "I get a closer look at the box set she's admiring.")
say("mc", "Parfait Girls...?")
say(nil, "It's a series I've never heard of in my life.")
say(nil, "That probably means it's either way out of my demographic, or it's simply terrible.")
say("n", "If you're gonna judge, you can go do it through the glass on that door.", "5g")
say(nil, "She points to the classroom door.")
say("mc", "H-Hey, I wasn't judging anything...!")
say("mc", "I didn't even say anything.")
say("n", "It was the tone of your voice.", "5c")
callback(function()
    style.say_dialogue = style.normal
end)
say("n", "But I'll tell you one thing, [player].")
say("n", "Consider this a lesson straight from the Literature Club:{nw}", "4l")
-- RENPY: $ _history_list[-1].what = "Consider this a lesson straight from the Literature Club: Don't judge a book by its cover!"
callback(function()
    _history_list[-1].what = "Consider this a lesson straight from the Literature Club: Don't judge a book by its cover!"
end)
callback(function()
    style.say_dialogue = style.edited
end)
say("n", "don't judge a bookkkkkkkkkkkkkkkkk kkkkk kk{space=20}k{space=40}k{space=120}k{space=160}k{space=200}k")
callback(function()
    style.say_dialogue = style.normal
end)
callback(function()
    _history_list.pop()
end)
say("n", "In fact--")
say(nil, "Natsuki pulls out the first volume of Parfait Girls from the box.")
say("n", "I'm gonna show you exactly why!")
say(nil, "She shoves the book right into my hands.")
say("mc", "Ah...")
say(nil, "I stare at the cover.")
say(nil, "It features four girls in colorful attire striking animated feminine poses.")
say(nil, "It's...exceedingly \"moe\".")
say("n", "Don't just stand there!", "4b")
say("mc", "Uwa--")
show("natsuki", nil, { zorder = 1, at = "thide" })
hide("natsuki")
say(nil, "Natsuki grabs my arm and pulls me out of the closet.")
say(nil, "She then takes a seat against the wall, beneath the windowsills.")
say(nil, "She pats on the ground next to her, signaling me to sit there.")
show("bg", "club_day", {})
show("natsuki", "2a", { zorder = 2, at = "t11" })
transition("wipeleft")
say("mc", "Wouldn't chairs be more comfortable...?")
say(nil, "I take my seat.")
say("n", "Chairs wouldn't work.", "2k")
say("n", "We can't read at the same time like that.")
say("mc", "Eh? Why's that?")
say("mc", "Ah...I guess it's easier to be close together like this...")
say("n", "--!", "2o")
say("n", "D-Don't just say that!", "5r")
say("n", "You'll make me feel weird about it!")
say(nil, "Natsuki crosses her arms and scootches an inch away from me.")
say("mc", "Sorry...")
show("natsuki", "5g", {})
say(nil, "I didn't exactly expect to be sitting this close to her, either...")
say(nil, "Not that I can say it's a particularly bad thing.")
say(nil, "I open the book.")
say(nil, "It's only a few seconds before Natsuki once again inches closer, reclaiming the additional space while she hopes I won't notice.")
say(nil, "I can feel her peering over my shoulder, much more eager to begin reading than I am.")
say("n", "Wow, how long has it been since I read the beginning...?", "1k")
say("mc", "Hm?")
say("mc", "You don't go back and flip through the older volumes every now and then?")
say("n", "Not really.", "2k")
say("n", "Maybe sometimes after I've already finished the series.")
say("n", "Hey, are you paying attention?", "2c")
say("mc", "Uh...")
say(nil, "I am, but nothing's really happened yet, so I can talk at the same time.")
say(nil, "It looks like it's about a bunch of friends in high school.")
say(nil, "Typical slice-of-life affair.")
say(nil, "I kind of grew out of these, since it's rare for the writing to be entertaining enough to make up for the lack of plot.")
callback(function()
    persistent.clear[1] = true
end)
callback(function()
    renpy.save_persistent()
end)
scene("n_cg1_bg")
show("n_cg1_base", nil, {})
transition("dissolve_cg")
say("mc", "...Are you sure this isn't boring for you?")
say("n", "It's not!")
say("mc", "Even though you're just watching me read?")
say("n", "Well...!")
say("n", "I'm...fine with that.")
say("mc", "If you say so...")
say("mc", "...I guess it's fun sharing something you like with someone else.")
say("mc", "I always get excited when I convince any of my friends to pick up a series I enjoy.")
say("mc", "You know what I mean?")
say("n", "...?")
say("mc", "Hm?")
say("mc", "You don't?")
show("n_cg1_exp2", nil, { at = "cgfade" })
say("n", "Um...")
say("n", "That's not...")
say("n", "Well, I wouldn't really know.")
say("mc", "...What do you mean?")
say("mc", "Don't you share your manga with your friends?")
hide("n_cg1_exp2")
show("n_cg1_exp3", nil, { at = "cgfade" })
say("n", "Could you not rub it in?")
say("n", "Jeez...")
say("mc", "Ah... Sorry...")
say("n", "Hmph.")
say("n", "Like I could ever get my friends to read this...")
say("n", "They just think manga is for kids.")
say("n", "I can't even bring it up without them being all like...")
say("n", "'Eh? You still haven't grown out of that yet?'")
say("n", "Makes me want to punch them in the face...")
say("mc", "Urgh, I know those kinds of people...")
say("mc", "Honestly, it takes a lot of effort to find friends who don't judge, much less friends who are also into it...")
say("mc", "I'm already kind of a loser, so I guess I gravitated toward the other losers over time.")
say("mc", "But it's probably harder for someone like you...")
hide("n_cg1_exp3")
say("n", "Hm.")
say("n", "Yeah, that's pretty accurate.")
say(nil, "{i}...Wait, which part??{/i}")
callback(function()
    style.say_dialogue = style.normal
end)
say("n", "I mean, I feel like I can't even keep it in my own room...")

callback(function()
    style.say_dialogue = style.edited
end)
say("n", "My dad would beat the shit out of me if he found this.")
callback(function()
    style.say_dialogue = style.normal
end)
-- RENPY: $ _history_list[-1].what = "I don't even know what my dad would do if he found this."
say("n", "At least it's safe here in the clubroom.")
show("n_cg1_exp3", nil, { at = "cgfade" })
say("n", "'Cept Monika's kind of a jerk about it...")
say("n", "Ugh! I just can't win, can I?")
say("mc", "Well, it paid off in the end, didn't it?")
say("mc", "I mean, here I am, reading it.")
say("n", "Well, it's not like that solves any of my problems.")
say("mc", "Maybe...")
say("mc", "But at least you're enjoying yourself, right?")
hide("n_cg1_exp3")
show("n_cg1_exp2", nil, { at = "cgfade" })
say("n", "--")
say("n", "...")
say("n", "...So?")
say("mc", "Ahaha.")
hide("n_cg1_exp2")
show("n_cg1_exp3", nil, { at = "cgfade" })
say("n", "Jeez, that's enough!")
say("n", "Are you gonna keep reading, or what?")
say("mc", "Yeah, yeah...")
say(nil, "I flip the page.")
show("black", "with", {})
say(nil, "...")
say(nil, "...")
say(nil, ".....")
say(nil, ".......")
say(nil, ".........")
say(nil, "Time passes.")
hide("n_cg1_exp3")
show("n_cg1_exp4", nil, { at = "cgfade", behind = "black" })
say(nil, "Natsuki is strangely quiet now.")
say(nil, "I glance over at her.")
hide("black")
say(nil, "It looks like she's started to fall asleep.")
say("mc", "Hey, Natsuki...")
hide("n_cg1_exp4")
show("n_cg1_exp5", nil, { at = "cgfade" })
say("n", "Y-Yeah...?")
say(nil, "Suddenly, Natsuki collapses straight into me.")
callback(function()
    playSoundString("sfx/fall2.ogg")
end)
callback(function()
    style.say_dialogue = style.normal
end)
say("mc", "H-Hey--")
show("n_cg1_exp5", nil, {})
hide("n_cg1_exp5")

show("n_cg1b", nil, {})
hide("n_cg1_base")

callback(function()
    currentpos = get_pos()
end)
callback(function()
    audio.t6g = "<from " .. tostring(currentpos) .. " loop 10.893>bgm/6g.ogg"
end)
playMusic("t6g", {})
callback(function()
    ntext = glitchtext(96)
end)
callback(function()
    style.say_dialogue = style.edited
end)
say("n", "{color=#000}[ntext]{/color}")
callback(function()
    ntext = glitchtext(96)
end)
say("n", "{color=#000}[ntext]{/color}")
callback(function()
    style.say_dialogue = style.normal
end)

stopMusic({})
-- ADVANCED RENPY: window hide(None)
hideWindow()
-- ADVANCED RENPY: window auto
windowAuto()
scene("club_day")
show("monika", "1r", { zorder = 2, at = "t11" })
say("m", "Oh jeez...")
say("m", "Natsuki, are you okay?", "1d")
show("monika", nil, { zorder = 2, at = "t21" })
show("natsuki", "12b", { zorder = 3, at = "f22" })
say("n", "...")
show("natsuki", nil, { zorder = 2, at = "t22" })
show("monika", nil, { zorder = 3, at = "f21" })
say("m", "Here...", "1a")
show("monika", nil, { zorder = 2, at = "t21" })
say(nil, "Monika reaches into her bag and pulls out some kind of protein bar.")
say(nil, "She throws it in Natsuki's direction.")
say(nil, "Natsuki's eyes suddenly light up again.")
say(nil, "She snatches the bar from the floor and immediately tears off the wrapper.")
show("natsuki", nil, { zorder = 3, at = "f22" })
say("n", "I told you not to give mmph...", "1s")
show("natsuki", nil, { zorder = 2, at = "t22" })
say(nil, "She doesn't even finish her sentence before stuffing it into her mouth.")
show("natsuki", nil, { zorder = 1, at = "thide" })
hide("natsuki")
show("monika", "3b", { zorder = 2, at = "t11" })
say("m", "Don't worry, [player].")
say("m", "She's fine.")
say("m", "It just happens every now and then.")
say("m", "That's why I always keep a snack in my bag for her.", "1a")
say("m", "Anyway...!", "5a")
say("m", "Why don't we all share poems now?")

returnDialogue()
-- RENPY: # Decompiled by unrpyc: https://github.com/CensoredUsername/unrpyc
