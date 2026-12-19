--!nocheck

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Repo: string = "5rmsn4tt2c-ux/Carfty"
local Branch: string = "claude/great-sagan-hi21bv" -- change to "main" once you merge
local Directory: string = "carfty"

local Licence = ... or {}
Licence.Premium = Licence.Premium

local cloneref:(<T>(T) -> T) | (<a>(a) -> a) = cloneref or function(Reference: any) return Reference end
local isfile: (string) -> boolean = isfile or function(File: string): boolean
    local Success: boolean, Result = pcall(function()
        return readfile(File)
    end)

    return Success and Result ~= nil
end

local HttpService: HttpService = cloneref(game:GetService("HttpService"))

-- only these parts of the repo are installed on the executor
local Installed: {string} = {"^init%.lua$", "^main%.lua$", "^games/", "^dropdown/", "^ui/"}
-- user settings, never overwritten once they exist locally
local Preserved: {string} = {"^dropdown/"}

local function Matches(Path: string, Patterns: {string}): boolean
    for _, Pattern: string in Patterns do
        if Path:find(Pattern) then
            return true
        end
    end

    return false
end

local function RawUrl(Path: string): string
    return `https://raw.githubusercontent.com/{Repo}/{Branch}/{Path}`
end

local function EnsureFolder(Path: string)
    local Current: string = ""
    for Part: string in Path:gmatch("[^/]+") do
        Current = Current == "" and Part or `{Current}/{Part}`
        if not isfolder(Current) then
            makefolder(Current)
        end
    end
end

for _, Folder: string in {Directory, `{Directory}/games`, `{Directory}/dropdown`, `{Directory}/ui`, `{Directory}/ui/assets`, `{Directory}/ui/assets/dropdown`, `{Directory}/assets`} do
    EnsureFolder(Folder)
end

type TreeEntry = {path: string, type: string, sha: string, size: number?}
type Tree = {sha: string, tree: {TreeEntry}}

local function GetTree(): Tree?
    local Success: boolean, Result: string = pcall(function()
        return game:HttpGet(`https://api.github.com/repos/{Repo}/git/trees/{Branch}?recursive=1`)
    end)
    if not Success then
        return nil
    end

    local Decoded: boolean, JSON: Tree = pcall(HttpService.JSONDecode, HttpService, Result)
    if Decoded and type(JSON) == "table" and type(JSON.tree) == "table" and JSON.sha then
        return JSON
    end

    return nil
end

local function Update(): boolean
    local Tree: Tree? = GetTree()
    if not Tree then
        return false
    end

    local Known: {[string]: string} = {}
    if isfile(`{Directory}/files.json`) then
        local Decoded: boolean, JSON = pcall(HttpService.JSONDecode, HttpService, readfile(`{Directory}/files.json`))
        if Decoded and type(JSON) == "table" then
            Known = JSON
        end
    end

    local Queue: {TreeEntry} = {}
    for _, Entry: TreeEntry in Tree.tree do
        if Entry.type ~= "blob" or not Matches(Entry.path, Installed) then
            continue
        end
        if Matches(Entry.path, Preserved) and isfile(`{Directory}/{Entry.path}`) then
            continue
        end
        if Known[Entry.path] == Entry.sha and isfile(`{Directory}/{Entry.path}`) then
            continue
        end

        table.insert(Queue, Entry)
    end

    if #Queue > 0 then
        print(`[carfty] downloading {#Queue} file(s)`)
    end

    local Failed: number = 0
    local Active: number = 0
    local Index: number = 0
    local Workers: number = 6

    local function Worker()
        while true do
            Index += 1
            local Entry: TreeEntry? = Queue[Index]
            if not Entry then
                break
            end

            local Success: boolean, Content: string = pcall(function()
                return game:HttpGet(RawUrl(Entry.path), true)
            end)
            -- a cut-off download must never be kept, it would be marked as installed and the script would not start
            local Whole: boolean = Success and type(Content) == "string" and Content ~= "" and (Entry.size == nil or #Content + 16 >= Entry.size)
            if Whole then
                local Parent: string? = Entry.path:match("^(.+)/[^/]+$")
                if Parent then
                    EnsureFolder(`{Directory}/{Parent}`)
                end
                writefile(`{Directory}/{Entry.path}`, Content)
                Known[Entry.path] = Entry.sha
            else
                Failed += 1
                warn(`[carfty] could not download {Entry.path}`)
            end
        end

        Active -= 1
    end

    for _ = 1, math.min(Workers, #Queue) do
        Active += 1
        task.spawn(Worker)
    end
    while Active > 0 do
        task.wait()
    end

    writefile(`{Directory}/files.json`, HttpService:JSONEncode(Known))
    if Failed > 0 then
        warn(`[carfty] {Failed} file(s) failed to download, will retry next launch`)
        return false
    end

    writefile(`{Directory}/commit.txt`, Tree.sha)
    return true
end

if not shared.VapeDeveloper then
    local Fresh: boolean = not isfile(`{Directory}/commit.txt`) or not isfile(`{Directory}/main.lua`) or not isfile(`{Directory}/games/bedwars.luau`)
    local Success: boolean = Update()
    if not Success and Fresh then
        error("[carfty] failed to download the script, check your connection and try again")
    elseif not Success then
        warn("[carfty] could not check for updates, using the installed version")
    end
end

return loadstring(readfile(`{Directory}/main.lua`), "main")(Licence)
