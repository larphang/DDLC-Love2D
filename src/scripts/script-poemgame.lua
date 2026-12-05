label("poem", { "transition" }, { transition = true })
callback(function()
    startPoemGame(transition)
end)

label("poem (False)")
callback(function()
    startPoemGame(false)
end)
