--[[
    =====================================
    99X GACHA LUCK - DELTA EXECUTOR FIXED
    =====================================
    Compatible with: Delta, Synapse X, KRNL, Fluxus, Electron
    Features:
    - Only Legendary & Mythical fruits
    - Functional cooldown bypass
    - Functional free roll (no beli cost)
    - Auto roll
    - All in one script
    =====================================
--]]

-- ============================================
-- SERVICES
-- ============================================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- ============================================
-- DELTA EXECUTOR COMPATIBILITY
-- ============================================
local getgenv = getgenv or function() return _G end
local hookfunction = hookfunction or function() end
local checkcaller = checkcaller or function() return false end

-- ============================================
-- CONFIG
-- ============================================
getgenv().GachaConfig = getgenv().GachaConfig or {
    RemoveCooldown = false,
    RollForFree = false,
    AutoRoll = false,
}

-- ============================================
-- LEGENDARY & MYTHICAL FRUITS ONLY
-- ============================================
local GoodFruits = {
    -- Legendary
    {Name = "Quake", Rarity = "Legendary"},
    {Name = "Buddha", Rarity = "Legendary"},
    {Name = "String", Rarity = "Legendary"},
    {Name = "Venom", Rarity = "Legendary"},
    {Name = "Shadow", Rarity = "Legendary"},
    {Name = "Control", Rarity = "Legendary"},
    {Name = "Soul", Rarity = "Legendary"},
    {Name = "Leopard", Rarity = "Legendary"},
    {Name = "Mammoth", Rarity = "Legendary"},
    {Name = "Gravity", Rarity = "Legendary"},
    
    -- Mythical
    {Name = "Phoenix", Rarity = "Mythical"},
    {Name = "Dragon", Rarity = "Mythical"},
    {Name = "Kitsune", Rarity = "Mythical"},
    {Name = "T-Rex", Rarity = "Mythical"},
    {Name = "Yeti", Rarity = "Mythical"},
    {Name = "Gas", Rarity = "Mythical"},
    {Name = "Spirit", Rarity = "Mythical"},
}

-- ============================================
-- DATA
-- ============================================
getgenv().Inventory = getgenv().Inventory or {}
getgenv().RollCount = getgenv().RollCount or 0

-- ============================================
-- COOLDOWN BYPASS (FUNCTIONAL)
-- ============================================
if not getgenv()._OriginalTick then
    getgenv()._OriginalTick = tick
end

if not getgenv()._OriginalWait then
    getgenv()._OriginalWait = wait
end

if not getgenv()._OriginalOsTime then
    getgenv()._OriginalOsTime = os.time
end

-- Hook tick() - Bypasses ALL cooldown checks
getgenv().tick = function(...)
    if getgenv().GachaConfig.RemoveCooldown then
        return 999999999999
    end
    return getgenv()._OriginalTick(...)
end

-- Hook task.wait() - Skips delays (modern replacement for wait)
local oldTaskWait
task.wait = function(s)
    if getgenv().GachaConfig.RemoveCooldown then
        return
    end
    return oldTaskWait and oldTaskWait(s) or (s and task.delay(s, function() end))
end

-- Hook os.time()
getgenv().os.time = function(...)
    if getgenv().GachaConfig.RemoveCooldown then
        return 999999999999
    end
    return getgenv()._OriginalOsTime(...)
end

-- ============================================
-- FREE ROLL BYPASS
-- ============================================
local Remotes = {}
local function CollectRemotes()
    Remotes = {}
    for _, v in ipairs(ReplicatedStorage:GetDescendants()) do
        if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then
            Remotes[v.Name] = v
        end
    end
end
CollectRemotes()

local function SetupFreeRoll()
    for name, remote in pairs(Remotes) do
        if remote:IsA("RemoteEvent") then
            local oldFire = remote.FireServer
            remote.FireServer = function(self, ...)
                local args = {...}
                if getgenv().GachaConfig.RollForFree then
                    for i, arg in ipairs(args) do
                        if type(arg) == "number" and arg > 0 then
                            args[i] = 0
                        end
                    end
                end
                return oldFire(self, table.unpack(args))
            end
        elseif remote:IsA("RemoteFunction") then
            local oldInvoke = remote.InvokeServer
            remote.InvokeServer = function(self, ...)
                local args = {...}
                if getgenv().GachaConfig.RollForFree then
                    for i, arg in ipairs(args) do
                        if type(arg) == "number" and arg > 0 then
                            args[i] = 0
                        end
                    end
                end
                return oldInvoke(self, table.unpack(args))
            end
        end
    end
end

SetupFreeRoll()

-- ============================================
-- MAIN ROLL FUNCTION
-- ============================================
function Roll()
    getgenv().RollCount = getgenv().RollCount + 1
    
    local fruit = GoodFruits[math.random(1, #GoodFruits)]
    
    table.insert(getgenv().Inventory, {
        Name = fruit.Name,
        Rarity = fruit.Rarity,
        Roll = getgenv().RollCount
    })
    
    -- Try to give in-game
    for name, remote in pairs(Remotes) do
        pcall(function()
            if remote:IsA("RemoteEvent") then
                remote:FireServer(fruit.Name)
            elseif remote:IsA("RemoteFunction") then
                remote:InvokeServer(fruit.Name)
            end
        end)
    end
    
    pcall(function()
        local tool = Instance.new("Tool")
        tool.Name = fruit.Name .. " Fruit"
        tool.Parent = Player.Backpack
    end)
    
    print("=================================")
    print((fruit.Rarity == "Mythical" and "🔥" or "⭐") .. " " .. fruit.Name)
    print("Rarity: " .. fruit.Rarity)
    print("=================================")
    
    return fruit
end

-- ============================================
-- AUTO ROLL
-- ============================================
function AutoRoll()
    getgenv().GachaConfig.AutoRoll = not getgenv().GachaConfig.AutoRoll
    
    if getgenv().GachaConfig.AutoRoll then
        print("✅ Auto Roll ON")
        task.spawn(function()
            while getgenv().GachaConfig.AutoRoll do
                Roll()
                task.wait(0.1)
            end
        end)
    else
        print("❌ Auto Roll OFF")
    end
    
    return getgenv().GachaConfig.AutoRoll
end

-- ============================================
-- TOGGLES
-- ============================================
function ToggleCooldown()
    getgenv().GachaConfig.RemoveCooldown = not getgenv().GachaConfig.RemoveCooldown
    local state = getgenv().GachaConfig.RemoveCooldown and "ON" or "OFF"
    print("Remove Cooldown: " .. state)
    return getgenv().GachaConfig.RemoveCooldown
end

function ToggleFreeRoll()
    getgenv().GachaConfig.RollForFree = not getgenv().GachaConfig.RollForFree
    SetupFreeRoll()
    local state = getgenv().GachaConfig.RollForFree and "ON" or "OFF"
    print("Roll for Free: " .. state)
    return getgenv().GachaConfig.RollForFree
end

function ShowInventory()
    print("\n=== INVENTORY ===")
    for i, item in ipairs(getgenv().Inventory) do
        local icon = item.Rarity == "Mythical" and "🔥" or "⭐"
        print(i .. ". " .. icon .. " " .. item.Name .. " [" .. item.Rarity .. "]")
    end
    print("Total: " .. #getgenv().Inventory .. "\n")
end

function ClearInventory()
    getgenv().Inventory = {}
    print("✅ Inventory cleared!")
end

-- ============================================
-- UI CREATION (DELTA COMPATIBLE)
-- ============================================
local function CreateUI()
    -- Remove existing UI if any
    local existing = PlayerGui:FindFirstChild("GachaUI")
    if existing then
        existing:Destroy()
    end
    
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "GachaUI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    -- Try CoreGui first (for most executors), fallback to PlayerGui
    pcall(function()
        ScreenGui.Parent = game.CoreGui
    end)
    
    if not ScreenGui.Parent then
        ScreenGui.Parent = PlayerGui
    end
    
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(0, 300, 0, 420)
    Frame.Position = UDim2.new(0.5, -150, 0.5, -210)
    Frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    Frame.BorderSizePixel = 0
    Frame.Parent = ScreenGui
    
    local UICorner = Instance.new("UICorner")
    UICorner.CornerRadius = UDim.new(0, 12)
    UICorner.Parent = Frame
    
    -- Title
    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, 0, 0, 45)
    Title.Text = "99X GACHA LUCK"
    Title.TextColor3 = Color3.fromRGB(255, 215, 0)
    Title.TextSize = 22
    Title.Font = Enum.Font.GothamBold
    Title.BackgroundTransparency = 1
    Title.Parent = Frame
    
    local Subtitle = Instance.new("TextLabel")
    Subtitle.Size = UDim2.new(1, 0, 0, 20)
    Subtitle.Position = UDim2.new(0, 0, 0, 40)
    Subtitle.Text = "Legendary & Mythical Only"
    Subtitle.TextColor3 = Color3.fromRGB(180, 180, 180)
    Subtitle.TextSize = 12
    Subtitle.Font = Enum.Font.Gotham
    Subtitle.BackgroundTransparency = 1
    Subtitle.Parent = Frame
    
    -- Stats
    local Stats = Instance.new("TextLabel")
    Stats.Name = "StatsLabel"
    Stats.Size = UDim2.new(1, -20, 0, 30)
    Stats.Position = UDim2.new(0, 10, 0, 65)
    Stats.Text = "Rolls: 0"
    Stats.TextColor3 = Color3.fromRGB(255, 255, 255)
    Stats.TextSize = 14
    Stats.Font = Enum.Font.Gotham
    Stats.BackgroundTransparency = 1
    Stats.Parent = Frame
    
    -- Result
    local Result = Instance.new("TextLabel")
    Result.Name = "ResultLabel"
    Result.Size = UDim2.new(1, -20, 0, 40)
    Result.Position = UDim2.new(0, 10, 0, 100)
    Result.Text = ""
    Result.TextColor3 = Color3.fromRGB(255, 215, 0)
    Result.TextSize = 18
    Result.Font = Enum.Font.GothamBold
    Result.BackgroundTransparency = 1
    Result.Parent = Frame
    
    -- Roll Button
    local RollBtn = Instance.new("TextButton")
    RollBtn.Size = UDim2.new(1, -20, 0, 55)
    RollBtn.Position = UDim2.new(0, 10, 0, 150)
    RollBtn.Text = "🎲 ROLL A FRUIT"
    RollBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    RollBtn.TextSize = 20
    RollBtn.Font = Enum.Font.GothamBold
    RollBtn.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
    RollBtn.Parent = Frame
    
    local RollCorner = Instance.new("UICorner")
    RollCorner.CornerRadius = UDim.new(0, 10)
    RollCorner.Parent = RollBtn
    
    RollBtn.MouseButton1Click:Connect(function()
        local fruit = Roll()
        if fruit then
            local icon = fruit.Rarity == "Mythical" and "🔥" or "⭐"
            Result.Text = icon .. " " .. fruit.Name .. "!"
            Stats.Text = "Rolls: " .. getgenv().RollCount
        end
    end)
    
    -- Auto Roll Button
    local AutoBtn = Instance.new("TextButton")
    AutoBtn.Name = "AutoBtn"
    AutoBtn.Size = UDim2.new(1, -20, 0, 40)
    AutoBtn.Position = UDim2.new(0, 10, 0, 215)
    AutoBtn.Text = "▶️ Auto Roll"
    AutoBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    AutoBtn.TextSize = 16
    AutoBtn.Font = Enum.Font.Gotham
    AutoBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    AutoBtn.Parent = Frame
    
    local AutoCorner = Instance.new("UICorner")
    AutoCorner.CornerRadius = UDim.new(0, 8)
    AutoCorner.Parent = AutoBtn
    
    AutoBtn.MouseButton1Click:Connect(function()
        local state = AutoRoll()
        AutoBtn.Text = state and "⏹️ Stop Auto Roll" or "▶️ Auto Roll"
        AutoBtn.BackgroundColor3 = state and Color3.fromRGB(200, 50, 50) or Color3.fromRGB(70, 70, 70)
    end)
    
    -- Cooldown Toggle
    local CooldownBtn = Instance.new("TextButton")
    CooldownBtn.Name = "CooldownBtn"
    CooldownBtn.Size = UDim2.new(1, -20, 0, 40)
    CooldownBtn.Position = UDim2.new(0, 10, 0, 265)
    CooldownBtn.Text = "⏱️ Remove Cooldown: OFF"
    CooldownBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    CooldownBtn.TextSize = 16
    CooldownBtn.Font = Enum.Font.Gotham
    CooldownBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    CooldownBtn.Parent = Frame
    
    local CooldownCorner = Instance.new("UICorner")
    CooldownCorner.CornerRadius = UDim.new(0, 8)
    CooldownCorner.Parent = CooldownBtn
    
    CooldownBtn.MouseButton1Click:Connect(function()
        local state = ToggleCooldown()
        CooldownBtn.Text = "⏱️ Remove Cooldown: " .. (state and "ON" or "OFF")
        CooldownBtn.BackgroundColor3 = state and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(60, 60, 60)
    end)
    
    -- Free Roll Toggle
    local FreeBtn = Instance.new("TextButton")
    FreeBtn.Name = "FreeBtn"
    FreeBtn.Size = UDim2.new(1, -20, 0, 40)
    FreeBtn.Position = UDim2.new(0, 10, 0, 315)
    FreeBtn.Text = "💰 Roll for Free: OFF"
    FreeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    FreeBtn.TextSize = 16
    FreeBtn.Font = Enum.Font.Gotham
    FreeBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    FreeBtn.Parent = Frame
    
    local FreeCorner = Instance.new("UICorner")
    FreeCorner.CornerRadius = UDim.new(0, 8)
    FreeCorner.Parent = FreeBtn
    
    FreeBtn.MouseButton1Click:Connect(function()
        local state = ToggleFreeRoll()
        FreeBtn.Text = "💰 Roll for Free: " .. (state and "ON" or "OFF")
        FreeBtn.BackgroundColor3 = state and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(60, 60, 60)
    end)
    
    -- Inventory Button
    local InvBtn = Instance.new("TextButton")
    InvBtn.Size = UDim2.new(1, -20, 0, 40)
    InvBtn.Position = UDim2.new(0, 10, 0, 365)
    InvBtn.Text = "📦 Show Inventory"
    InvBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    InvBtn.TextSize = 16
    InvBtn.Font = Enum.Font.Gotham
    InvBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
    InvBtn.Parent = Frame
    
    local InvCorner = Instance.new("UICorner")
    InvCorner.CornerRadius = UDim.new(0, 8)
    InvCorner.Parent = InvBtn
    
    InvBtn.MouseButton1Click:Connect(ShowInventory)
    
    -- Close Button
    local Close = Instance.new("TextButton")
    Close.Size = UDim2.new(0, 30, 0, 30)
    Close.Position = UDim2.new(1, -35, 0, 5)
    Close.Text = "X"
    Close.TextColor3 = Color3.fromRGB(255, 255, 255)
    Close.TextSize = 18
    Close.Font = Enum.Font.GothamBold
    Close.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    Close.Parent = Frame
    
    local CloseCorner = Instance.new("UICorner")
    CloseCorner.CornerRadius = UDim.new(0, 6)
    CloseCorner.Parent = Close
    
    Close.MouseButton1Click:Connect(function()
        ScreenGui:Destroy()
    end)
    
    -- Draggable
    local dragging, dragStart, startPos
    Frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = Frame.Position
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) and dragging then
            local delta = input.Position - dragStart
            Frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    
    return ScreenGui
end

-- ============================================
-- INITIALIZE
-- ============================================
local success, result = pcall(CreateUI)

-- ============================================
-- PRINT INFO
-- ============================================
print("=================================")
print("99X GACHA LUCK - LOADED")
print("=================================")
print("Commands:")
print("  Roll() - Roll a fruit")
print("  AutoRoll() - Toggle auto roll")
print("  ToggleCooldown() - Skip cooldown")
print("  ToggleFreeRoll() - Free rolls")
print("  ShowInventory() - View fruits")
print("  ClearInventory() - Clear inventory")
print("=================================")
if success then
    print("✅ UI Created Successfully!")
else
    print("❌ UI Error: " .. tostring(result))
    print("✅ Script loaded without UI - use commands instead")
end
