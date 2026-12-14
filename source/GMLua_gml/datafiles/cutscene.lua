-- Coroutines demo: a cutscene written as straight-line code. Each say() pauses the coroutine until the player
-- clicks (GameMaker resumes it); walk() moves an actor through a GML callback.

local function say(who, text)
  coroutine.yield({ who = who, text = text })
end

function cutscene(player)
  say("Guard", "Halt! Who goes there?")
  gm.walk("hero", 520)
  say(player, "Just a traveller with a Lua script.")
  local answer = coroutine.yield({ who = "Guard", text = "A script? Pick a door: left or right.", choice = { "left", "right" } })
  if answer == "left" then
    gm.walk("guard", 260)
    say("Guard", "The left door it is. Mind the dragon.")
  else
    gm.walk("guard", 900)
    say("Guard", "The right door! Nobody ever picks that one.")
  end
  say(player, "Thanks!")
  return "the end"
end
