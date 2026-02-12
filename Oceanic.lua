-- Oceanic Hub: Fixed Character Loading
repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- Fix: Wait for Character and Humanoid to exist before starting
local function WaitForChar()
    local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    local hum = char:WaitForChild("Humanoid", 10)
    local hrp = char:WaitForChild("HumanoidRootPart", 10)
    return char, hum, hrp
end

local Character, Humanoid, RootPart = WaitForChar()

-- 1. STABLE BYPASS (Prevents Respawn Loop)
local mt = getrawmetatable(game)
local oldIndex = mt.__index
setreadonly(mt, false)

mt.__index = newcclosure(function(t, k)
    -- Only spoof if the character is actually alive and valid
    if not checkcaller() and t:IsA("Humanoid") and t.Parent == LocalPlayer.Character then
        if k == "WalkSpeed" then return 16 end
        if k == "JumpPower" then return 50 end
    end
    return oldIndex(t, k)
end)
setreadonly(mt, true)

-- 2. WINDUI SETUP (HUI Protected)
local WindUI = loadstring(game:HttpGet("https://tree-hub.vercel.app/api/library/windui"))()
local Window = WindUI:CreateWindow({
    Title = "Oceanic Hub | Stable",
    Icon = "rbxassetid://10723343321",
    Author = "Gemini",
    Folder = "OceanicStable"
})

-- 3. TABS (Keeping all your features)
local MainTab = Window:Tab("Main", "shield")
local TeleTab = Window:Tab("Teleport", "zap")
local MiscTab = Window:Tab("Misc", "layers")

-- [MAIN]
MainTab:Section("Security Movement")
MainTab:Slider("God Speed", 16, 500, 16, function(s) 
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = s
    end 
end)

-- FIXED INVISIBLE STEAL (Doesn't kill you)
MainTab:Toggle("Invisible Steal", false, function(state)
    local char, hum, hrp = WaitForChar()
    if state and hrp then
        _G.SavedPos = hrp.CFrame
        hrp.CFrame = _G.SavedPos * CFrame.new(0, -20, 0) -- Slightly higher to avoid void kill
        task.wait(0.2)
        hrp.Anchored = true
    elseif hrp and _G.SavedPos then
        hrp.Anchored = false
        hrp.CFrame = _G.SavedPos
    end
end)

-- [TELEPORT]
TeleTab:Section("Instant Bypass")
TeleTab:Button("Instant TP Forward", function()
    local char, hum, hrp = WaitForChar()
    if hrp then
        hrp.CFrame = hrp.CFrame * CFrame.new(0, 0, -35)
        hrp.Anchored = true
        task.wait(0.1)
        hrp.Anchored = false
    end
end)

-- [MISC]
MiscTab:Section("Utility")
MiscTab:Button("Force Delete Tsunami", function()
    for _, v in pairs(game:GetDescendants()) do
        if v.Name:find("Tsunami") then pcall(function() v:Destroy() end) end
    end
end)

MiscTab:Button("🍎 Bring All Brainrots", function()
    local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("ClickDetector") or v:IsA("ProximityPrompt") then
            pcall(function() v.Parent.CFrame = hrp.CFrame end)
        end
    end
end)

WindUI:SelectTab(MainTab)
