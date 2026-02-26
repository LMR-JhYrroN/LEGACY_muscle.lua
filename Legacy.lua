-- LMR Mobile OP GUI (v4.0 - + Tab Renas con todas las opciones!)
-- Muscle Legends móvil OP - febrero 2026
-- Nuevo: Tab "Renas" con Auto Protein, Chaos, All Packs + Instant Rebirth OP + TPs a Gyms

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- Espera remotes
local rEvents = ReplicatedStorage:WaitForChild("rEvents")
local muscleEvent = LocalPlayer:WaitForChild("muscleEvent")
local rebirthRemote = rEvents:WaitForChild("rebirthRemote")

-- UI Library
local library = loadstring(game:HttpGet("https://raw.githubusercontent.com/memejames/elerium-v2-ui-library/main/Library", true))()

local window = library:AddWindow("LMR Mobile OP v4.0", {
    main_color = Color3.fromRGB(90, 20, 140),
    min_size = Vector2.new(380, 700),   -- Más alto para tabs nuevos
    can_resize = false,
})

local farmTab = window:AddTab("Farm Rápido")
farmTab:Show()

-- Variables
getgenv().AutoRep = false
getgenv().AutoMultiRock = false
getgenv().AntiLag = false
getgenv().AntiAFK = false
getgenv().AutoPunch = false
-- Renas vars (movidas aquí)
getgenv().AutoEgg = false
getgenv().AutoChaos = false
getgenv().AutoRebirth = false
getgenv().AutoAllPacks = false

-- =============== Farm Tab (limpio: solo reps, rocks, anti) ===============
farmTab:AddSwitch("Auto Strength (OP)", function(state)
    getgenv().AutoRep = state
    if state then warn("Auto Strength → ON") else warn("Auto Strength → OFF") end
end)

spawn(function()
    while true do
        if getgenv().AutoRep then
            pcall(function()
                for i = 1, 120 do
                    muscleEvent:FireServer("rep")
                end
            end)
        end
        task.wait(0.06)
    end
end)

farmTab:AddSwitch("Auto Multi Rocks (1M+)", function(state)
    getgenv().AutoMultiRock = state
    if state then warn("Auto Multi Rocks → ON") else warn("Auto Multi Rocks → OFF") end
end)

local rockList = {"Rock100M", "Rock50M", "Rock25M", "Rock10M", "Rock5M", "Rock1M"}

spawn(function()
    while true do
        if getgenv().AutoMultiRock then
            pcall(function()
                for _, rockName in ipairs(rockList) do
                    local rock = workspace:FindFirstChild(rockName)
                    if rock and LocalPlayer.Character then
                        local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            hrp.CFrame = rock.CFrame * CFrame.new(0, 3, -6)
                            for i = 1, 30 do
                                rEvents.hitEvent:FireServer("hit", rock)
                            end
                            task.wait(0.2)
                            break
                        end
                    end
                end
            end)
        end
        task.wait(1.0)
    end
end)

farmTab:AddSwitch("Anti Lag (Lite)", function(state)
    getgenv().AntiLag = state
    local lighting = game:GetService("Lighting")
    if state then
        lighting.GlobalShadows = false
        lighting.Brightness = 0.8
        lighting.FogEnd = 9999
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("ParticleEmitter") or v:IsA("Smoke") or v:IsA("Fire") then
                v.Enabled = false
            end
        end
        warn("Anti-Lag → ON")
    end
end)

farmTab:AddSwitch("Anti AFK", function(state)
    getgenv().AntiAFK = state
    if state then warn("Anti-AFK → ON") else warn("Anti-AFK → OFF") end
end)

spawn(function()
    local vu = game:GetService("VirtualUser")
    while true do
        if getgenv().AntiAFK then
            vu:CaptureController()
            vu:ClickButton2(Vector2.new())
        end
        task.wait(60)
    end
end)

-- =============== Teleports ===============
local tpTab = window:AddTab("Teleports")

local places = {
    {"Spawn",          CFrame.new(2, 8, 115)},
    {"Muscle King",    CFrame.new(-8646, 17, -5738)},
    {"Jungle Island",  CFrame.new(-8659, 6, 2384)},
    {"Legend Island",  CFrame.new(4604, 991, -3887)},
    {"Secret Area",    CFrame.new(1947, 2, 6191)},
}

for _, place in ipairs(places) do
    tpTab:AddButton(place[1], function()
        pcall(function()
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                LocalPlayer.Character.HumanoidRootPart.CFrame = place[2]
            end
        end)
    end)
end

-- =============== Rocks Tab ===============
local rockTab = window:AddTab("Rocks")

for _, rockName in ipairs(rockList) do
    local niceName = rockName:gsub("Rock", "Rock ") .. " TP"
    rockTab:AddButton(niceName, function()
        pcall(function()
            local rock = workspace:FindFirstChild(rockName)
            if rock and LocalPlayer.Character then
                local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    hrp.CFrame = rock.CFrame * CFrame.new(0, 3, -6)
                    warn("TP a " .. rockName .. " ✅")
                end
            else
                warn(rockName .. " no encontrada!")
            end
        end)
    end)
end

rockTab:AddSwitch("Auto Punch (Closest)", function(state)
    getgenv().AutoPunch = state
    if state then warn("Auto Punch → ON") else warn("Auto Punch → OFF") end
end)

spawn(function()
    while true do
        if getgenv().AutoPunch then
            pcall(function()
                local closestRock = nil
                local minDist = math.huge
                local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                for _, rockName in ipairs(rockList) do
                    local rock = workspace:FindFirstChild(rockName)
                    if rock then
                        local dist = (hrp.Position - rock.Position).Magnitude
                        if dist < minDist then
                            minDist = dist
                            closestRock = rock
                        end
                    end
                end
                if closestRock then
                    hrp.CFrame = closestRock.CFrame * CFrame.new(0, 3, -6)
                    for i = 1, 30 do
                        rEvents.hitEvent:FireServer("hit", closestRock)
                    end
                end
            end)
        end
        task.wait(1.2)
    end
end)

-- =============== NUEVO: Renas Tab - TODAS las opciones de renas! ===============
local renasTab = window:AddTab("Renas")

-- Auto Protein Egg (\~25 min)
renasTab:AddSwitch("Auto Protein Egg", function(state)
    getgenv().AutoEgg = state
    if state then warn("Auto Protein → ON") else warn("Auto Protein → OFF") end
end)

spawn(function()
    while true do
        if getgenv().AutoEgg then
            pcall(function()
                for _, item in pairs(LocalPlayer.Backpack:GetChildren()) do
                    if item.Name:find("Protein") then
                        rEvents.eatEvent:FireServer("eat", item)
                        break
                    end
                end
            end)
        end
        task.wait(1500)
    end
end)

-- Auto Chaos Packs
renasTab:AddSwitch("Auto Chaos Packs", function(state)
    getgenv().AutoChaos = state
    if state then warn("Auto Chaos → ON") else warn("Auto Chaos → OFF") end
end)

spawn(function()
    while true do
        if getgenv().AutoChaos then
            pcall(function()
                for _, item in pairs(LocalPlayer.Backpack:GetChildren()) do
                    if item.Name:lower():find("chaos") then
                        rEvents.eatEvent:FireServer("eat", item)
                        warn("¡Chaos consumido!")
                        break
                    end
                end
            end)
        end
        task.wait(60)
    end
end)

-- NUEVO: Auto All Packs (Protein + Chaos + Eggs + Packs)
renasTab:AddSwitch("Auto All Packs/Eggs", function(state)
    getgenv().AutoAllPacks = state
    if state then warn("Auto All Boosts → ON (OP multipliers!)") else warn("Auto All → OFF") end
end)

spawn(function()
    while true do
        if getgenv().AutoAllPacks then
            pcall(function()
                for _, item in pairs(LocalPlayer.Backpack:GetChildren()) do
                    local name = item.Name:lower()
                    if name:find("protein") or name:find("chaos") or name:find("egg") or name:find("pack") then
                        rEvents.eatEvent:FireServer("eat", item)
                        warn("Boost '" .. item.Name .. "' consumido!")
                        break
                    end
                end
            end)
        end
        task.wait(30)  -- Más frecuente
    end
end)

-- Auto Rebirth Infinito
renasTab:AddSwitch("Auto Rebirth (Infinito)", function(state)
    getgenv().AutoRebirth = state
    if state then warn("Auto Rebirth → ON") else warn("Auto Rebirth → OFF") end
end)

spawn(function()
    while true do
        if getgenv().AutoRebirth then
            pcall(function()
                rebirthRemote:InvokeServer("rebirthRequest")
            end)
        end
        task.wait(3)
    end
end)

-- BOTÓN OP: Instant Rebirth (come TODO + rebirth YA)
renasTab:AddButton("🔥 Instant Rebirth OP (Eat All + Rebirth)", function()
    pcall(function()
        -- Come todos los packs/eggs primero
        for _, item in pairs(LocalPlayer.Backpack:GetChildren()) do
            local name = item.Name:lower()
            if name:find("protein") or name:find("chaos") or name:find("egg") or name:find("pack") then
                rEvents.eatEvent:FireServer("eat", item)
                task.wait(0.1)
                warn("Comido: " .. item.Name)
            end
        end
        task.wait(1)
        -- Rebirth
        rebirthRemote:InvokeServer("rebirthRequest")
        warn("¡RENA OP ejecutada! Max multipliers 🔥")
    end)
end)

-- TPs a Gyms (relacionados con renas)
local gymPlaces = {
    {"Jungle Gym",     CFrame.new(-8659, 6, 2384)},
    {"Legends Gym",    CFrame.new(4604, 991, -3887)},
    {"Muscle King Gym",CFrame.new(-8646, 17, -5738)},
    {"Spawn (Rebirth)",CFrame.new(2, 8, 115)},
}

for _, place in ipairs(gymPlaces) do
    renasTab:AddButton("TP " .. place[1], function()
        pcall(function()
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                LocalPlayer.Character.HumanoidRootPart.CFrame = place[2]
                warn("TP a " .. place[1] .. " ✅")
            end
        end)
    end)
end

-- Info
renasTab:AddLabel(" ")
renasTab:AddLabel("🆕 v4.0: Tab Renas con TODO!")
renasTab:AddLabel("Auto Packs · Instant OP · Gym TPs")
renasTab:AddLabel("¡Rebirths infinitos con multipliers max!")

-- Farm info
farmTab:AddLabel(" ")
farmTab:AddLabel("🆕 v4.0: Renas movidas al tab nuevo!")
farmTab:AddLabel("Farm limpio · Móvil OP 2026")

print("GUI v4.0 ✅ - Tab Renas con todas las opciones!")
