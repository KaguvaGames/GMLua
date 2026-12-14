-- Callbacks demo: Lua owns the behaviour, GameMaker owns the objects.
-- GML functions registered by obj_lua_demo_callbacks:
--   gm.spawn(x, y, colour)  -> id     creates a ship
--   gm.move(id, x, y, angle)          places it
--   gm.target()             -> {x=, y=}  where the mouse is
--   gm.log(text)                      shows a line in the demo

local ships = {}
local count = 0

function init(n, width, height)
  for i = 1, n do
    local x, y = math.random(40, width - 40), math.random(120, height - 80)
    local colour = math.random(0, 0xFFFFFF)
    ships[#ships + 1] = { id = gm.spawn(x, y, colour), x = x, y = y, vx = 0, vy = 0 }
  end
  count = n
  gm.log(("Lua spawned %d ships"):format(n))
end

-- Called every step with the frame time in seconds
function update(dt)
  local t = gm.target()
  for _, s in ipairs(ships) do
    local dx, dy = t.x - s.x, t.y - s.y
    local d = math.sqrt(dx * dx + dy * dy) + 0.001
    s.vx = s.vx * 0.96 + dx / d * 400 * dt
    s.vy = s.vy * 0.96 + dy / d * 400 * dt
    s.x, s.y = s.x + s.vx * dt, s.y + s.vy * dt
    gm.move(s.id, s.x, s.y, math.deg(math.atan(-s.vy, s.vx)))
  end
  return count
end
