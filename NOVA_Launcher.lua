-- NOVA Launcher (small script - paste/execute this one)
local URL = "https://raw.githubusercontent.com/Diw-grif/Fling/refs/heads/main/Ultimate_NOVA_All_In_One.lua"
local TOKEN = "4793ff46a746078a27c0"

local env = (getgenv and getgenv()) or _G

env.NOVA_LAUNCH = {
    Token = TOKEN,
    Hub = true,     -- main NOVA hub
    Fling = false,  -- Ultimate Fling UI Redesign
    Merged = false, -- Ultimate NOVA Merged UI
}

-- ?v=time avoids a stale cached copy of the raw file
local ok, source = pcall(function()
    return game:HttpGet(URL .. "?v=" .. os.time())
end)

if not ok then
    warn("[NOVA Launcher] download failed:", source)
    return
end

local chunk, compileError = loadstring(source)

if not chunk then
    warn("[NOVA Launcher] compile error:", compileError)
    return
end

local ran, runtimeError = pcall(chunk)

if not ran then
    warn("[NOVA Launcher] runtime error:", runtimeError)
end
