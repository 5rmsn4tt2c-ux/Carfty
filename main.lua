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

local Read: boolean, Source: string = pcall(readfile, `{Directory}/games/bedwars.luau`)
local Chunk: (() -> ())?, Problem: string? = nil, nil
if Read then
	Chunk, Problem = loadstring(Source, "bedwars")
end

if not Chunk then
	-- the installed file is missing or cut off, forget what is installed so the next run downloads everything again
	pcall(delfile, `{Directory}/files.json`)
	pcall(delfile, `{Directory}/commit.txt`)
	warn(`[carfty] games/bedwars.luau could not be loaded ({Read and Problem or Source}), run the script again to download it again`)
	return
end

print("[carfty] starting")
local Started: boolean, Result: any = xpcall(Chunk, function(Message: any): string
	return `{Message}\n{debug.traceback()}`
end)
if not Started then
	warn(`[carfty] failed to start: {Result}`)
	return
end

if Licence.Premium then
	task.spawn(loadstring(readfile(`{Directory}/games/bedwars-premium.luau`), "premium"), {key = Licence.Key})
end
