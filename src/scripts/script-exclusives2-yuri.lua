label("yuri_exclusive2_1")
scene("club_day")
transition("wipeleft_scene")
say(nil, "I'm really curious to talk to Yuri a little bit more...")
say(nil, "But at the same time, I would feel bad for distracting her from reading.")
say(nil, "I catch a glimpse of the cover of her book.")
say(nil, "It looks like the same book that she lent to me...")
say(nil, "More than that, she seems to be on the first few pages.")
playMusic("t6", { fadeout = 1.0 })
show("yuri", "4a", { zorder = 2, at = "t11" })
say("y", "Ah...")
say(nil, "Crap--")
say(nil, "I think she noticed me looking at her...")
say(nil, "She sneaks another glance at me, and our eyes meet for a split second.")
say("y", "...", "4b")
say(nil, "But that only makes her hide her face deeper in her book.")
say("mc", "Sorry...")
say("mc", "I was just spacing out...")
say(nil, "I mutter this, sensing I made her uncomfortable.")
say("y", "Oh...", "oneeye")
say("y", "It's fine...")
say("y", "If I was focused, then I probably wouldn't have noticed in the first place.")
say("y", "But I'm just re-reading a bit of this, so...")
say("mc", "That's the book that you gave me, right?")
say("y", "Mhm.")
say("y", "I wanted to re-read some of it.")
say("y", "Not for any particular reason...!", "2q")
say("mc", "Just curious, how come you have two copies of the same book?")
say("y", "Ah...")
say("y", "Well, when I stopped at the bookstore yesterday--")
say("y", "Ah, that's not what I meant...", "3o")
say("y", "I mean--")
say("y", "I...just happened to buy two of them.", "1w")
say("mc", "Ah, I see.")
say(nil, "There's something fairly obvious here that Yuri isn't telling me, but I decide to let it go.")
say("mc", "I'll definitely start reading it soon!")
say("y", "I'm glad to hear...", "2u")
say("y", "Once it starts to pick up, you might have a hard time putting it down.")
say("y", "It's a very engaging and relatable story.", "2c")
say("mc", "Is that so...?")
jump("yuri_exclusive2_1_ch22")
label("yuri_exclusive2_1_ch22")
say("mc", "What's the story about, anyway?")
say("y", "Well...", "1f")
say("y", "Mmm...")
say(nil, "I look at the cover of the book.")
say(nil, "The book is titled \"Portrait of Markov\".")
say(nil, "There's an ominous-looking eye symbol on the front cover.")
say("y", "Basically, it's about this religious camp that was turned into a human experiment prison...", "1a")
say("y", "And the people trapped there have this trait that turns them into killing machines that lust for blood.")
say("y", "But the facility gets even worse, and they start selectively breeding people by cutting off their limbs and affixing them to--", "1m")
say("y", "O-Oh, that might be a little bit of a spoiler...", "1q")
say("y", "But anyway, I-I'm really into it!", "3q")
say("y", "...The book, I mean!", "3n")
say("y", "N-Not the thing about the limbs...", "3q")
say("mc", "That's kind of--!")
say(nil, "That's kind of dark, isn't it?")
say(nil, "Yuri made it sound like it was going to be a nice story, so that dark turn came from nowhere.")
say("y", "Ah...", "1s")
say("y", "Are you not a fan of that sort of thing, [player]?")
say("mc", "No, it's not that...")
say("mc", "I mean, I can definitely enjoy those kinds of stories, so don't worry.")
say("y", "I hope so...", "2u")
say(nil, "Yeah... I totally forgot that Yuri is into those things.")
say(nil, "She's so shy and reclusive on the outside, but her mind seems to be completely different.")
say("y", "It's just that this kind of story...")
say("y", "It's the kind that challenges you to look at life from a strange new perspective.", "1a")
callback(function()
    style.say_dialogue = style.normal
end)
say("y", "When horrible things happen not just because someone wants to be evil...")
callback(function()
    style.say_dialogue = style.edited
end)
say("y", "But because the world is full of horrible people, and we're all worthless anyway.")
say("y", "Then, suddenlyyyyyyyyyyyyyyyyyyyyyy yyyyyyyyyyyyyyyyyyyy{nw}")
callback(function()
    style.say_dialogue = style.normal
end)
say("y", "I'm...I'm rambling, aren't I...?", "3v")
say("y", "Not again...")
say("y", "I'm sorry...", "4b")
say("mc", "Hey, don't apologize...!")
say("mc", "I haven't lost interest or anything.")
say("y", "Well...")
say("y", "I guess it's alright, then...")
say("y", "But I feel like I should let you know that I have this problem...", "4a")
callback(function()
    style.say_dialogue = style.normal
end)
say("y", "When I let things like books and writing fill my thoughts...")
callback(function()
    gtext = glitchtext(24)
end)
callback(function()
    style.say_dialogue = style.edited
end)
say("y", "my whole body gets incredibly [gtext]{nw}")
callback(function()
    style.say_dialogue = style.normal
end)
callback(function()
    _history_list.pop()
end)
say("y", "I kind of forget to pay attention to other people...")
say("y", "So I'm sorry if I end up saying something strange!", "3t")
say("y", "And please stop me if I start talking too much!")
say("mc", "That's--")
say("mc", "I really don't think you need to worry...")
say("mc", "That just means you're passionate about reading.")
say("mc", "The least I can do is listen.")
say("mc", "It's a literature club, after all...")
say("y", "Ah--", "4a")
say("y", "That's...")
say("y", "Well, that's true...")
say("mc", "In fact...")
say("mc", "I might as well get started reading it, right?")
say("play", "sfx/glitch3.ogg", "sound")
say("y", "Y-Yes!", "dragon")
say("y", "I-I mean, you don't have to, but...!", "3n")
say("mc", "Ahaha, what are you saying?")
say("y", "...", "3o")
say("mc", "Let me just get the book...")
say(nil, "I quickly retrieve the book that I had put into my bag.")
say("mc", "Alright...it's fine if I sit here, right?")
say(nil, "I slip into the seat next to Yuri's.")
say("y", "Ah...!", "3n")
say("y", "Yeah...")
say("mc", "Are you sure?")
say("mc", "You seem a little apprehensive...")
say("y", "That's...")
say("y", "I'm sorry...", "4b")
say("y", "It's not that I don't want you to!")
say("y", "It's just something I'm not very used to...")
say("y", "That is, reading in company with someone.")
say("mc", "I see...")
say("mc", "Well, just tell me if I end up distracting you or anything.")
say("y", "A-Alright...")
show("yuri", nil, { zorder = 1, at = "thide" })
hide("yuri")
say(nil, "I open the book and start the prologue.")
say(nil, "I soon understand what Yuri means about reading in company.")
say(nil, "It's as if I can feel her presence over my shoulder as I read.")
say(nil, "It's not a particularly bad thing.")
say(nil, "Maybe a little distracting, but the feeling is somewhat comforting.")
say(nil, "Yuri is in the corner of my eye.")
say(nil, "I realize that she's not actually looking at her own book.")
say(nil, "I glance over.")
say(nil, "It looks like she's reading from my book instead--")
show("yuri", "3n", { zorder = 2, at = "t11" })
say("y", "S-Sorry!")
callback(function()
    style.say_dialogue = style.normal
end)
say("y", "I was just--!{nw}")
callback(function()
    style.say_dialogue = style.edited
end)
say("y", "I was just{fast} bathing in the feeling of your body heat tttttttttttttheat eattttttt{nw}")
callback(function()
    style.say_dialogue = style.normal
end)
callback(function()
    _history_list.pop()
end)

say("mc", "Yuri, you really apologize a lot, don't you?")
say("y", "I...I do?")
say("y", "I don't really mean to...", "4a")
say("y", "Sorry...")
say("y", "I mean--!", "4c")
say("mc", "Ahaha.")
say("mc", "Here, this should work, right?")
say(nil, "I slide my desk until it's up against Yuri's, then hold my book more between the two of them.")
say("y", "Ah...", "2v")
say("y", "I-I suppose so...")
say(nil, "Yuri timidly closes her own copy.")
say(nil, "Once we each lean in a little bit, our shoulders are almost touching.")
say(nil, "It feels like my left arm is in the way, so instead I use my right hand to hold the book open.")
say("mc", "Ah, I guess that makes it kind of difficult to turn the page...")
say("y", "Here...")
callback(function()
    persistent.clear[3] = true
end)
callback(function()
    renpy.save_persistent()
end)
scene("y_cg1_base", "dissolve_cg")
say(nil, "Yuri takes her left arm and holds the left side of the book between her thumb and forefinger.")
say("mc", "Ah...")
say(nil, "I do the same with my right arm, on the right side of the book.")
say(nil, "That way, I turn a page, and Yuri slides it under her thumb after it flips to her side.")
say(nil, "But in holding it like this...")
say(nil, "We're huddled even closer together than before.")
say(nil, "It's actually kind of distracting me...!")
say(nil, "It's as if I can feel the warmth of Yuri's face, and she's in the corner of my vision...")
show("y_cg1_exp1", nil, { at = "cgfade" })
say("y", "...Are you ready?")
say("mc", "Eh?")
say("y", "To turn the page...")
say("mc", "Ah...sorry!")
say("mc", "I think I got a bit distracted for a second...")
say(nil, "I glance over at Yuri's face again, and our eyes meet.")
say(nil, "I don't know how I'll be able to keep up with her...")
say("y", "Ah...")
show("y_cg1_exp2", nil, { at = "cgfade" })
say("y", "That's okay.")
say("y", "You're not as used to reading, right?")
say("y", "I don't mind being patient if it takes you a bit longer...")
say("y", "It's probably the least I can do...")
say("y", "Since you've been so patient with me...")
say("mc", "Y-Yeah...")
say("mc", "Thanks.")
hide("y_cg1_exp1")
hide("y_cg1_exp2")
say(nil, "We continue reading.")
say(nil, "Yuri no longer asks me if I'm ready to turn the page.")
say(nil, "Instead, I just assume that she finishes the page before me, so I turn it by my own volition.")
say(nil, "We continue the first chapter in silence.")
say(nil, "Even so, turning each page almost feels like an intimate exchange...")
say(nil, "My thumb gently letting go of the page, letting it flutter over to her side as she catches it under her own thumb.")
say("mc", "Hey, Yuri...")
say("mc", "This might be a silly thought, but...")
say("mc", "The main character kind of reminds me of you a little bit.")
show("y_cg1_exp3", nil, { at = "cgfade" })
say("y", "E-Eh??")
say("y", "N-No, I don't relate to this character at all!")
say("y", "Definitely not!")
say("mc", "Really...?")
say("mc", "I was just thinking the way she second-guesses things she says, and all that...")
show("y_cg1_exp1", nil, { at = "cgfade" })
say("y", "A-Ah...")
say("y", "That's what you were talking about...")
hide("y_cg1_exp3")
hide("y_cg1_exp1")
show("y_cg1_exp2", nil, { at = "cgfade" })
say("y", "Sorry...")
say("y", "I thought you meant...something else about her.")
say("mc", "Something else...?")
hide("y_cg1_exp2")
show("y_cg1_exp3", nil, { at = "cgfade" })
say("y", "N-Never mind!")
say("y", "We didn't even get that far yet...")
say("y", "So I don't know why that came into my head...")
say("y", "Ahaha!")
say("mc", "Yuri, are you feeling alright?")
hide("y_cg1_exp3")
show("y_cg1_exp1", nil, { at = "cgfade" })
say("y", "Eh--?")
say(nil, "Yuri's been a little fidgety ever since we started reading...")
say("mc", "You can rest if you're feeling sick or something.")
say("mc", "Your breathing is a little...")
say("y", "My breathing...?")
hide("y_cg1_exp1")
say(nil, "Yuri puts her hands on her chest, as if to feel her heartbeat.")
say("y", "I-I didn't...even notice...")
show("y_cg1_exp3", nil, { at = "cgfade" })
say("y", "...Anyway, I'm fine!")
say("y", "I just need some water...!")
say("mc", "Alright...don't push yourself.")
scene("club_day")
transition("dissolve_cg")
say(nil, "Yuri stands up and practically rushes out of the classroom.")
say("mc", "What on Earth was that about...?")
show("monika", "1d", { zorder = 2, at = "t11" })
say("m", "[player]?")
say("m", "Did something happen just now?")
say("mc", "Eh?")
say("mc", "I have no idea...")
say("mc", "Yuri was acting a little strange, I guess...")
say("m", "So you don't know anything...", "1r")
say("mc", "Sorry, I can't say I do.")
say("mc", "Are you worried about her?")
say("m", "Oh...no, not really.", "1a")
say("m", "I was just making sure that you didn't do anything to her.")
say("mc", "N-No, nothing!")
say("m", "Ahaha, don't worry...I believe you, silly.", "5")
say("m", "Yuri just does this sometimes, so it's nothing alarming.")
say("mc", "Alright...if you say so.")
say("m", "Anyway, why don't we start with sharing our poems with each other?", "2b")
say("mc", "Eh?")
say("mc", "Shouldn't we wait for Yuri?")
say("m", "Well, she might be a while, so I just figured we'd get started without her.", "2a")
say("m", "Is that okay?")
say("mc", "Yeah, I was just asking...")
say(nil, "I stand up.")
say(nil, "I make a mental note of where I left off in the book, then slip it back into my bag.")
callback(function()
    y_ranaway = true
end)
returnDialogue()

jump("yuri_exclusive2_2")
label("yuri_exclusive2_2")
callback(function()
    y_exclusivewatched = true
end)
playMusic("t6", { fadeout = 1.0 })
scene("club_day")
transition("wipeleft_scene")
say("mc", "Hey, Yuri.")
show("yuri", "2f", { zorder = 2, at = "t11" })
say("y", "Eh?")
say("mc", "Ah...")
say(nil, "I suddenly notice that Yuri is reading a different book from the one we've been reading together.")
say("mc", "Sorry! I didn't mean to interrupt...")
say("y", "Ah, no...", "2m")
say("y", "I was kind of just waiting for you...")
show("yuri", "2a", {})
say("mc", "Ah, if that's the case...")
say("mc", "Why don't we go ahead and get started?")
say("y", "Yes, let's!", "2c")
jump("yuri_exclusive2_2_ch22")
label("yuri_exclusive2_2_ch22")
say("y", "Actually, I have a request...", "3a")
say("y", "...Do you mind if I make some tea first?")
say("mc", "Not at all.")
say("y", "Thanks very much.", "1c")
say("y", "If there's one thing that can make my reading time here any better, it's a nice cup of tea.", "1a")
say("y", "Not to mention for yourself, as well.")
show("yuri", nil, { zorder = 1, at = "thide" })
hide("yuri")
say(nil, "Yuri stands up and makes her way to the closet.")
say(nil, "I follow and watch as she retrieves a small water pitcher from the shelf - the kind with a filter inside.")
show("yuri", "1f", { zorder = 2, at = "t11" })
say("y", "Can you hold this for a second?")
say("mc", "Sure...")
say(nil, "Yuri hands me the water pitcher and also fetches an electric kettle.")
say("y", "I'm going to plug this in at the teacher's desk, and then I'll go get some water.")
show("yuri", nil, { zorder = 1, at = "thide" })
hide("yuri")
say(nil, "She walks past me and sets the kettle down on the teacher's desk.")
say(nil, "I simply watch her movements.")
say(nil, "To my surprise, the way she moves really contrasts her speaking mannerisms.")
say(nil, "Especially because of her long legs, Yuri appears elegant and methodical.")
show("yuri", "1f", { zorder = 2, at = "t11" })
say("y", "Okay, may I have the water pitcher?")
say("y", "Thanks. I'll be right back.", "1a")
say("mc", "Ah, I might as well walk with you...")
say("y", "T-That's okay!", "1q")
say("y", "You stay here...")
say("y", "It won't take long.")
show("yuri", nil, { zorder = 1, at = "thide" })
hide("yuri")
say(nil, "Pitcher in hand, Yuri hurries out of the classroom.")
show("monika", "2i", { zorder = 2, at = "t11" })
say("m", "Ah...")
say("m", "Did Yuri leave you again?")
say("mc", "No, it's not like that this time.")
say("mc", "She's just filling up the water pitcher to make tea.")
say("m", "Oh, okay!", "5")
say("m", "Sorry for misunderstanding~")

scene("club_day")
transition("wipeleft_scene")

say(nil, "...")
say(nil, "Ten minutes pass.")
say(nil, "Yuri said it wouldn't take long...")
say(nil, "Is something holding her up?")
say(nil, "I'm bored just waiting here, so I decide to go look for her.")
scene("corridor")
transition("wipeleft_scene")
callback(function()
    currentpos = get_pos()
end)
callback(function()
    playMusicString("<from " .. tostring(currentpos) .. " loop 10.893>bgm/6o.ogg")
end)
say("mc", "Let's see...")
say(nil, "The most logical place for Yuri to be would be the nearest water fountain...")
callback(function()
    y_name = "Yuri"
end)
say(nil, "I start heading down the hallway.")
callback(function()
    y_name = "???"
end)
say("y", "Haah.....haah....")
say("y", "....Haah.....haah....")
say(nil, "...What's that noise?")
say(nil, "It's coming from around the corner...")
say(nil, "It sounds like breathing.")
say("y", "Khhhhh--")
say(nil, "A sharp inhale, like someone is sucking the air through their teeth.")
say(nil, "Are they in pain...?")
say(nil, "I reach the corner and peer around it.")
say("mc", "Yuri...?")
callback(function()
    y_name = "Yuri"
end)
show("yuri", "cuts", { zorder = 2, at = "t11" })
say("y", "Kya--!")

callback(function()
    currentpos = 45.264 - (get_pos() / 2.0)
end)
callback(function()
    audio.t6r = "<from " .. tostring(currentpos) .. " to 39.817 loop 0>bgm/6r.ogg"
end)
callback(function()
    quick_menu = false
end)
playMusic("t6r", {})
show("yuri", nil, { zorder = 1, at = "thide" })
hide("yuri")
show("noise", nil, { zorder = 100, at = "noise_alpha" })
show("vignette", nil, { zorder = 100, at = "vignetteflicker(-2.030)" })
show("layer", "master", { at = "rewind" })
callback(function()
    y_name = "???"
end)
say("mc", "{cps=150}Yuri...?{/cps}{nw}")
say(nil, "{cps=150}I reach the corner and peer around it.{/cps}{nw}")
say(nil, "{cps=150}Are they in pain...?{/cps}{nw}")
say(nil, "{cps=150}A sharp inhale, like someone is sucking the air through their teeth.{/cps}{nw}")
say("y", "{cps=150}Khhhhh--{/cps}{nw}")
say(nil, "{cps=150}It sounds like breathing.{/cps}{nw}")
say(nil, "{cps=150}It's coming from around the corner...{/cps}{nw}")
say(nil, "{cps=150}...What's that noise?{/cps}{nw}")
say("y", "{cps=150}....Haah.....haah....{/cps}{nw}")
say("y", "{cps=150}Haah.....haah....{/cps}{nw}")
callback(function()
    y_name = "Yuri"
end)
say(nil, "{cps=150}I start heading down the hallway.{/cps}{nw}")
say(nil, "{cps=150}The most logical place for Yuri to be would be the nearest water fountain...{/cps}{nw}")
say("mc", "{cps=150}Let's see...{/cps}{nw}")
hideWindow()
windowAuto()
scene("club_day")
show("noise", nil, { zorder = 100, at = "noise_alpha" })
show("vignette", nil, { zorder = 100, at = "vignetteflicker(-2.030)" })
show("layer", "master", { at = "rewind" })
say(nil, "{cps=150}I'm bored just waiting here, so I decide to go look for her.{/cps}{nw}")
say(nil, "{cps=150}Is something holding her up?{/cps}{nw}")
say(nil, "{cps=150}Yuri said it wouldn't take long...{/cps}{nw}")
say(nil, "{cps=150}Ten minutes pass.{/cps}{nw}")
say(nil, "{cps=150}...{/cps}{nw}")

callback(function()
    removeDialogueHistory(37)
end)
callback(function()
    if poemwinner[0] == "yuri" and chapter == 3 then
        call("__rpy_if_fe3a7c8719c6d8f7", nil, true)
    end
end)
label("__rpy_if_fe3a7c8719c6d8f7")
jump("yuri_exclusive2_2_ch23")
returnDialogue(true)
label("yuri_exclusive2_2_ch22")
callback(function()
    currentpos = 90.528 - (get_pos() * 2.0)
end)
callback(function()
    audio.t6r = "<from " .. tostring(currentpos) .. " loop 10.893>bgm/6.ogg"
end)
callback(function()
    quick_menu = true
end)
playMusic("t6r", {})
hide("noise")
hide("vignette")
show("layer", "master", {})
show("yuri", "1a", { zorder = 2, at = "t11" })
say("y", "I'm back.")
say("y", "Thanks for waiting patiently.")
say("y", "[player], do you like oolong tea?")
say("mc", "Ah, yeah.")
say("mc", "Anything is fine.")
say("y", "Very well.")
say(nil, "Yuri sets the temperature on the kettle to 200 degrees.")
say("y", "Now it's time to get the teapot.", "1f")
say("mc", "You really do this properly, don't you?")
say("y", "Of course...", "1u")
say("y", "I shouldn't do any less when I'm making tea for others.")
say("mc", "Even if I'm not an expert on tea or anything...?")
say("y", "Huhu.", "2m")
say("y", "In that case, you'll only be even more impressed.", "2a")
say("mc", "Ah...perhaps I will!")
show("yuri", nil, { zorder = 1, at = "thide" })
hide("yuri")
say(nil, "Yuri fetches the teapot and begins measuring the tea leaves.")
say(nil, "To my surprise, she even starts humming a little to herself.")
show("yuri", "1c", { zorder = 2, at = "t11" })
say("mc", "You must be in a good mood now...")
say("y", "Is that so?", "1a")
say("y", "I was letting it show...")
say("y", "And you noticed.")
say("y", "I was doing a bit of thinking...", "2u")
say("y", "And I decided that I would try expressing myself a little bit more.")
say("y", "It turns out it's not very hard for me to do...")
say("y", "When it's you who's around, anyway.", "1c")
show("yuri", "1a", {})
say("mc", "Ah...")
say("mc", "That's great, Yuri!")
say("mc", "Just don't push yourself too much.")
say("y", "You're always worrying about me, [player]...", "3u")
say("y", "It's very endearing.")
say("mc", "That's...")
say(nil, "Yuri wasn't kidding...")
say(nil, "I don't even know if I can keep up with this...!")
say(nil, "I watch Yuri pour a cup of tea for each of us.")
say("y", "[player], I have another request.", "1a")
say("y", "Do you mind if we sit on the floor today?")
say("mc", "Eh? Why's that?")
say("y", "It's a little bit easier on my back...", "1h")
say("y", "I can read with my back against the wall rather than bending over at my desk.")
say("mc", "Ah, sorry, I didn't realize.")
say("y", "No worries.", "1a")
say("y", "I just have back pain fairly regularly, so I do my best to manage it.")
say("mc", "Is that so?")
say("mc", "I wonder why that is...")
say("y", "It's most likely because my--", "1f")
say("y", "Ah--", "1n")
say("y", "M-My...", "1o")
say("mc", "Your posture, right?")
say("mc", "Always hunched over like that while reading...")
say("y", "Yes!", "2p")
say("y", "I have terrible reading posture!", "2q")
say("y", "So that's why we should sit on the floor.")
say("mc", "Fair enough.")
say("mc", "I'll go ahead and get the book.")
show("yuri", nil, { zorder = 1, at = "thide" })
hide("yuri")
say(nil, "I retrieve the book from my bag.")
say("mc", "Ah, I have some chocolate as well...")
say(nil, "It's a bag of small chocolate candies.")
say(nil, "I take it, since it'll go well with the tea.")
say(nil, "Yuri and I then sit against the wall, teacups at our sides.")
say(nil, "As if in sync, we assume the same reading position as last time, each holding one half of the book.")
say(nil, "Except this time...")
say(nil, "Our bodies are even closer to each other.")
show("yuri", "2h", { zorder = 2, at = "t11" })
say("y", "I can't see too well...")
say("mc", "--!")
show("yuri", "2e", { at = "d11" })
say(nil, "Yuri slides closer until our shoulders are touching.")
say(nil, "How am I supposed to focus on reading like this...?!")
say(nil, "Yuri was always kind of cute, but...")
say(nil, "When she's being less apprehensive, it's almost more than I can handle!")
say("y", "Your teacup...", "2f")
say(nil, "Yuri hands me my teacup.")
say(nil, "Holding it with my hand that's not holding the book, I end up in a position that makes it even harder to focus.")
say(nil, "Because now I need to worry about making sure I don't accidentally touch her chest...!")
say(nil, "Meanwhile, Yuri hasn't noticed a single thing.")
say(nil, "She wears her intense reading expression, and I can only presume the world around her has faded away.")
say(nil, "I use all of my willpower to focus on reading.")
say(nil, "...")
say(nil, "After a few minutes, I finally manage to relax a little.")
say(nil, "I put the teacup between my legs and fumble with the chocolate wrapper.")
say("mc", "Ah, sorry...")
say(nil, "I briefly let go of the book to finish opening the wrapper.")
say("mc", "You can have as much as you want.")
say("y", "Ah, that's...", "2s")
say("y", "That's okay, I won't take any...")
say("mc", "Eh? Are you sure?")
say("y", "Well...", "2v")
say("y", "If I touch it, then it might get smudges on the pages...")
say("mc", "Ah, you're right...")
say("mc", "I didn't even think about that.")
say("mc", "My bad...")
say("y", "No need to apologize.", "2a")
say("y", "I'll hold the book, okay?")
say("mc", "Are you sure...?")
say("y", "Of course.")
callback(function()
    persistent.clear[4] = true
end)
callback(function()
    renpy.save_persistent()
end)
scene("y_cg2_bg")
show("y_cg2_base", nil, {})
show("y_cg2_details", nil, {})
show("y_cg2_nochoc", nil, {})
show("y_cg2_dust1", nil, {})
show("y_cg2_dust2", nil, {})
show("y_cg2_dust3", nil, {})
show("y_cg2_dust4", nil, {})
transition("dissolve_cg")
say(nil, "Yuri opens the book with both hands.")
say(nil, "She holds it so that I don't have any harder of a time reading from it.")
say(nil, "But as a result, her left arm is practically resting on top of my leg.")
say("mc", "Well, in that case...")
say(nil, "Yuri is already totally focused on reading again.")
say(nil, "I take a chocolate candy and pop it into my mouth.")
say(nil, "Then, I take another chocolate...")
say(nil, "And I hold it up to Yuri.")
say(nil, "She doesn't even look away from the book.")
say(nil, "She simply parts her lips, as if this situation was completely natural.")
say(nil, "But that means I can't stop here!")
hide("y_cg2_nochoc")
say(nil, "I apprehensively place the chocolate in her mouth.")
say(nil, "Just like that, Yuri closes her lips over it.")
say("y", "Eh...?")
show("y_cg2_exp2", nil, {})
say(nil, "Yuri's expression suddenly breaks.")
say("y", "Did...")
say("y", "Did I just...")
say(nil, "Yuri looks at me like she needs to confirm what just happened.")
show("y_cg2_exp3", nil, {})
show("y_cg2_nochoc", nil, { alpha = 0 })
callback(function()
    local noChocolate = getImageDisplayable("y_cg2_nochoc")
    if noChocolate then
        Timer.tween(0.5, noChocolate.settings, { alpha = 1 }, "linear")
    end
end)
hide("y_cg2_exp2")
say("y", "U-Um...")
say("y", "[player]...")
say("mc", "S-Sorry!")
say("mc", "I guess I shouldn't have done that...")
stopMusic({})
say("y", "A-Ah...")
say(nil, "Yuri starts to breathe heavily.")
say("y", "I...")
say("y", "I can't...")
say("y", "[player]...")
say(nil, "Suddenly, Yuri forcefully grabs my arm and jerks me to my feet.")
say(nil, "My teacup gets knocked over.")
scene("closet")
show("yuri", "2t", { zorder = 2, at = "t11" })
transition("wipeleft")
say("y", "[player]...")
callback(function()
    playSoundString("closet_close")
end)
show("dark", nil, { zorder = 100 })
transition("wipeleft")
say("y", "My heart...")
say("y", "My heart won't stop pounding, [player]...", "2y6")
say("y", "I can't calm down.")
say("y", "I can't focus on anything anymore...!")
say("y", "Can you feel it, [player]?")
say(nil, "Yuri suddenly presses my hand against her chest.")
playMusic("hb", {})
show("layer", "master", { at = "heartbeat" })
say("y", "Why is this happening to me?", "3t")
say("y", "I feel like I'm losing my mind...")
say("y", "I can't make it stop.", "3y4")
say("y", "It even makes me not want to read...", "3y6")
say("y", "I just want...")
say("y", "...to look...", "3s")
say("y", "...at you.")
hide("yuri")
show("yuri", "eyes", {})
callback(function()
    pause(3.0)
end)
say("y", "...Haah...")
callback(function()
    pause(3.0)
end)
say("y", "...Haah...")
callback(function()
    pause(3.0)
end)
say("y", "...Haah...")
callback(function()
    pause(3.0)
end)
callback(function()
    playSoundString("closet_open")
end)
stopMusic({})
show("layer", "master", {})
hide("yuripupils")
show("yuri", "1n", { at = "face" })
transition("None")
show("yuri", "3n", { at = "t32" })
hide("dark")
show("monika", "3l", { zorder = 3, at = "f31" })
transition("wipeleft")
say("m", "U-Um...")
say("m", "It's...time to share poems...")

returnDialogue()

jump("yuri_exclusive2_2_ch23")
label("yuri_exclusive2_2_ch23")
callback(function()
    config.skipping = false
end)
scene("black")
transition("None")
callback(function()
    audio.t6g = "<loop 10.893>bgm/6g.ogg"
end)
playMusic("t6g", {})
callback(function()
    pause(4.62)
end)
scene("corridor")
show("yuri", "eyes_base", {})
callback(function()
    pause(1.0)
end)
show("bg", "glitch", { yoffset = 480, ytile = 2 })
callback(function()
    local glitchBackground = getImageDisplayable("bg")
    if not glitchBackground then
        return
    end

    local function dropBackground()
        if getImageDisplayable("bg") ~= glitchBackground then
            return
        end
        glitchBackground.settings.yoffset = 480
        Timer.tween(0.25, glitchBackground.settings, { yoffset = 0 }, "linear", dropBackground)
    end

    Timer.tween(0.25, glitchBackground.settings, { yoffset = 0 }, "linear", dropBackground)
end)
show("yuri", "glitch", { at = "i11" })
callback(function()
    gtext = glitchtext(80)
end)
callback(function()
    currentpos = get_pos()
end)
playMusic("g1", {})
say("y", "{cps=70}[gtext]{nw}")
stopMusic({})
scene("corridor")
show("yuri", "2n", { at = "i11" })
callback(function()
    quick_menu = true
end)
say("y", "Um...")
say("y", "Wait...")
say("y", "How did I...", "2o")
say("y", "...Sorry, I just had a really weird déjà vu...", "2y6")
say("y", "This hasn't happened before or anything...right?")
say("y", "My head has been a little fuzzy lately...", "2t")
say("y", "I hope it hasn't really been showing or anything!", "3t")
say("y", "I would hate for you to think I'm weird just after we started spending time together...")
say("y", "I mean...")
show("bg", "corridor", {})
callback(function()
    local background = getImageDisplayable("bg")
    if not background then
        return
    end

    local function shakeBackground()
        Timer.after(0.36, function()
            if getImageDisplayable("bg") ~= background then
                return
            end
            background.settings.xoffset = 1
            Timer.after(0.49, function()
                if getImageDisplayable("bg") ~= background then
                    return
                end
                background.settings.xoffset = 0
                shakeBackground()
            end)
        end)
    end

    shakeBackground()
end)
show("black", nil, { zorder = 5, alias = "yuri_glitch_black", alpha = 0.5 })
callback(function()
    local blackOverlay = getImageDisplayable("yuri_glitch_black")
    if not blackOverlay then
        return
    end

    local function pulseBlackOverlay()
        Timer.after(0.36, function()
            if getImageDisplayable("yuri_glitch_black") ~= blackOverlay then
                return
            end
            blackOverlay.settings.alpha = 0.5
            Timer.after(0.49, function()
                if getImageDisplayable("yuri_glitch_black") ~= blackOverlay then
                    return
                end
                blackOverlay.settings.alpha = 0.475
                pulseBlackOverlay()
            end)
        end)
    end

    pulseBlackOverlay()
end)
playMusic("t9", {})
say("y", "Everyone has a few unusual things about them.")
say("y", "But expressing those things so soon after meeting someone is usually seen as inappropriate...or unlikable.", "1v")
say("y", "At least, that's what I've discovered.")
say("y", "When I was a bit younger, I think I would come on really strongly and get a little too intense...")
say("y", "It made people not want to be around me.")
say("y", "So...I started hating those things about myself.", "2w")
say("y", "My obsession with certain hobbies.")
say("y", "And the way I can't control myself when I get too excited about something.")
say("y", "So...")
say("y", "I eventually stopped trying to talk to people.", "1v")
say("y", "If nobody could ever like me for the things that matter most to me...")
say("y", "...Then it's just easier if I close myself off.", "1u")
say("y", "But recently, something's been wrong.", "1h")
say("y", "I don't know what it is.")
say("y", "But every time we come to the club, my heart starts to go crazy.", "2y6")
say("y", "Like it's going to rip out of my chest.")
say("y", "It overwhelms me with energy and emotions that I can't let out.")
say("y", "It's been making me do weird things.")
say("y", "I don't know why it's happening!", "2t")
stopMusic({})
say("y", "[player]...", "1t")
say("y", "Is it just me, or has Monika been acting a little off lately?")
say("y", "She's always been a sweetheart ever since I joined the club...", "1v")
say("y", "But recently, I've been feeling something sharp whenever she's around.")
say("y", "I'm not crazy, right?", "2y4")
say("y", "Please tell me I'm not!", "2y1")
say("y", "I couldn't say anything before, because she's always listening!")
say("y", "But finally, we're alone...", "2y3")
say("y", "Can we just stay here for a while?")
say("y", "Yeah...", "1m")
say("y", "...")
playMusic("hb", {})
show("layer", "master", { at = "heartbeat" })
show("yuri", "eyesfull", { zorder = 4, at = "i11", alpha = 0 })
callback(function()
    local character = getCharactersOnLayer("master").yuri
    if not character then
        return
    end

    local function pulseYuri()
        Timer.after(2.012 * 4 - 1.49, function()
            if getCharactersOnLayer("master").yuri ~= character then
                return
            end
            character.alpha = 1
            Timer.after(0.52, function()
                if getCharactersOnLayer("master").yuri ~= character then
                    return
                end
                character.alpha = 0
                Timer.after(1.49, pulseYuri)
            end)
        end)
    end

    pulseYuri()
end)
callback(function()
    pause(2.0)
end)
callback(function()
    ad = 40.0
end)
callback(function()
    ac = 1.0
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "I just want to stay here.", "1s")
callback(function()
    ac = ac + 0
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "Just the two of us.")
callback(function()
    ac = ac + 0
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "We can stay here until the club ends.")
callback(function()
    ac = ac + 0
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "And then we'll have the clubroom all to ourselves.", "1m")
callback(function()
    ac = ac + 0.5
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "Nobody to interfere with our reading time.")
callback(function()
    ac = ac + 0.5
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "Nobody to make me feel like stabbing myself in the throat.", "1y4")
callback(function()
    ac = ac + 0.5
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "Ahaha...", "1q")
callback(function()
    ac = ac + 0.5
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "That was a joke!")
callback(function()
    ac = ac + 0.5
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "Just a joke.")
callback(function()
    ac = ac + 0.5
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "I do like knives, though...", "1i")
callback(function()
    ac = ac + 0.5
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "It sounds strange, but you wouldn't understand if you've never seen how beautiful they can be.")
callback(function()
    ac = ac + 0.5
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "I have an idea.", "1f")
callback(function()
    ac = ac + 1
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "Why don't you come to my house sometime?")
callback(function()
    ac = ac + 1
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "I can show you my collection.", "1y6")
callback(function()
    ac = ac + 1
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "I've gotten them all from various artisans.")
callback(function()
    ac = ac + 1
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "I make sure to give them all their fair share of use.", "1a")
callback(function()
    ac = ac + 1
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "I don't want them to get lonely or anything...", "1m")
callback(function()
    ac = ac + 1
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "Nobody deserves to be lonely.", "1y6")
callback(function()
    ac = ac + 1
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "Nobody.", "1y4")
callback(function()
    ac = ac + 1
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "And that's why I'm so happy you joined the Literature Club, [player].", "1c")
callback(function()
    ac = ac + 1
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "Now we don't need to be lonely anymore.", "1a")
callback(function()
    ac = ac + 1
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "Because we have each other.")
callback(function()
    ac = ac + 1
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "Every day.")
callback(function()
    ac = ac + 1
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "That's all we need.")
callback(function()
    ac = ac + 1
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "You know what?", "1y6")
callback(function()
    ac = ac + 1
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "Let's quit the Literature Club.")
callback(function()
    ac = ac + 1
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "There's no need for us to be around Monika's slimy tongue anymore.")
callback(function()
    ac = ac + 1
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "Not to mention that other pathetic child.", "1y4")
callback(function()
    ac = ac + 1
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "We can walk home together every day after school.", "1s")
callback(function()
    ac = ac + 1
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "And read together.")
callback(function()
    ac = ac + 1
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "Eat together.", "1m")
callback(function()
    ac = ac + 1
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "Sleep together.")
callback(function()
    ac = ac + 1
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "Doesn't that sound perfect?", "1s")
callback(function()
    ac = ac + 2
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "It's everything we could ever want.")
callback(function()
    ac = ac + 2
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "Isn't that why you joined the club in the first place?", "1a")
callback(function()
    ac = ac + 2
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "It's almost like it was fate.")
callback(function()
    ac = ac + 2
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "Fate that we would meet each other.")
callback(function()
    ac = ac + 2
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "And now we get the happy ending that I've patiently waited years for.")
callback(function()
    ac = ac + 2
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
say("y", "Will you do that with me, [player]?")
callback(function()
    ac = ac + 2
end)
show("monika", "1", {
    at = "i11",
    alpha = function()
        return ac / ad
    end,
    layer = "front",
})
callback(function()
    gtext = glitchtext(200)
end)
say("y", "Will{space=60}[gtext]{nw}")
hide("monika", { layer = "front" })
hideWindow()
callback(function()
    poemsread = 0
end)
callback(function()
    y_gave = false
end)
playMusic("t5", {})
scene("club_day")
showWindow()
windowAuto()
returnDialogue()
