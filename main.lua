local Licence: {[string]: any} = ... or {}
local Directory: string = "carfty"
local Queue: ((string) -> ())? = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)

if game.GameId ~= 2619619496 then
	warn("[carfty] only BedWars is supported")
	return
end

if shared.vape then
	pcall(function()
		shared.vape:Uninject()
	end)
	shared.vape = nil
end

if Queue and not shared.CarftyTeleportQueued then
	shared.CarftyTeleportQueued = true

	pcall(Queue, `loadstring(readfile("{Directory}/init.lua"), "init")(\{Premium = {Licence.Premium or false}})`)
end

loadstring(readfile(`{Directory}/games/bedwars.luau`), "bedwars")()

if Licence.Premium then
	task.spawn(loadstring(readfile(`{Directory}/games/bedwars-premium.luau`), "premium"), {key = Licence.Key})
end
