local Licence: {[string]: any} = ... or {}
local Directory: string = shared.catdev and "catdev" or "catvape"
local Queue: ((string) -> ())? = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)

if game.GameId ~= 2619619496 then
	warn("[catvape] only BedWars is supported")
	return
end

if shared.vape then
	pcall(function()
		shared.vape:Uninject()
	end)
	shared.vape = nil
end

if Queue and not shared.CatTeleportQueued then
	shared.CatTeleportQueued = true

	local Key: string = tostring(Licence.Key or "")
	local Valid: boolean = Key ~= "" and Key ~= "KEY-HERE" and string.match(Key, "^[%w_%-]+$") ~= nil and #Key <= 128
	local Source: string = Valid and `game:HttpGet("https://api.catvape.dev/script?key={Key}", true)` or `readfile("{Directory}/init.lua")`
	local Script: string = `loadstring({Source}, "init")(\{Premium = {Licence.Premium or false}})`
	if shared.catdev then
		Script = `shared.catdev = true\n{Script}`
	end

	pcall(Queue, Script)
end

loadstring(readfile(`{Directory}/games/bedwars.luau`), "bedwars")()

if Licence.Premium then
	task.spawn(loadstring(readfile(`{Directory}/games/bedwars-premium.luau`), "premium"), {key = Licence.Key})
end