-- Esperar a que el juego cargue
if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local root = character:WaitForChild("HumanoidRootPart")
local humanoid = character:WaitForChild("Humanoid")

-- ========================
-- CONFIGURACIÓN
-- ========================
local heightOffset = 10 -- altura sobre la cabeza de la abuela

-- Toggle global
if _G.GRANDMA_TRAP_TOGGLE == nil then
    _G.GRANDMA_TRAP_TOGGLE = true -- activado por defecto
else
    _G.GRANDMA_TRAP_TOGGLE = not _G.GRANDMA_TRAP_TOGGLE
end
print("Trap sobre abuela:", _G.GRANDMA_TRAP_TOGGLE and "ACTIVADO ✅" or "DESACTIVADO ❌")

-- Estado interno
local active = false -- si actualmente está flotando

-- ========================
-- FUNCIONES AUXILIARES
-- ========================

-- Buscar abuela
local function GetGrandma()
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj.Name:lower():find("grandma") then
            return obj
        end
    end
    return nil
end

-- Día o noche
local function IsDay()
    local hour = Lighting.ClockTime
    return hour >= 6 and hour < 18
end

-- Detectar si la abuela está "despierta"
local function GrandmaIsAwake(grandma)
    local humanoid = grandma:FindFirstChildOfClass("Humanoid")
    local hrp = grandma:FindFirstChild("HumanoidRootPart")
    if humanoid and hrp then
        local moving = hrp.Velocity.Magnitude > 0.1
        local tryingMove = humanoid.MoveDirection.Magnitude > 0
        local animator = humanoid:FindFirstChildOfClass("Animator")
        local playingAnim = false
        if animator then
            for _, track in pairs(animator:GetPlayingAnimationTracks()) do
                playingAnim = true
                break
            end
        end
        return moving or tryingMove or playingAnim
    end
    return false
end

-- Crear BodyPosition para trap
local function SetupBodyPosition(root)
    local bp = root:FindFirstChild("TrapBP")
    if not bp then
        bp = Instance.new("BodyPosition")
        bp.Name = "TrapBP"
        bp.MaxForce = Vector3.new(1e5,1e5,1e5)
        bp.D = 30
        bp.P = 5000
        bp.Parent = root
    end
    return bp
end

-- Desactivar trap y restaurar colisiones
local function DisableTrap(root)
    local bp = root:FindFirstChild("TrapBP")
    if bp then bp:Destroy() end
    for _, part in pairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = true
        end
    end
end

-- ========================
-- NOCOLLISIÓN SEGURO
-- ========================
local noclipConn
local function EnableNoclip()
    if noclipConn then return end
    noclipConn = RunService.Stepped:Connect(function()
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end)
end

local function DisableNoclip()
    if noclipConn then
        noclipConn:Disconnect()
        noclipConn = nil
    end
    for _, part in pairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = true
        end
    end
end

-- ========================
-- RESPWAN SAFE
-- ========================
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    root = character:WaitForChild("HumanoidRootPart")
    humanoid = character:WaitForChild("Humanoid")
    if _G.GRANDMA_TRAP_TOGGLE and active then
        EnableNoclip()
    else
        DisableNoclip()
    end
end)

-- ========================
-- LOOP PRINCIPAL
-- ========================
RunService.RenderStepped:Connect(function()
    if not _G.GRANDMA_TRAP_TOGGLE then
        if active then
            active = false
            DisableTrap(root)
            DisableNoclip()
        end
        return
    end

    local grandma = GetGrandma()
    if not grandma then
        if active then
            active = false
            DisableTrap(root)
            DisableNoclip()
        end
        return
    end

    local hrpGrandma = grandma:FindFirstChild("HumanoidRootPart")
    if not hrpGrandma then
        if active then
            active = false
            DisableTrap(root)
            DisableNoclip()
        end
        return
    end

    local day = IsDay()
    local awake = GrandmaIsAwake(grandma)

    if day and awake then
        if not active then
            active = true
            EnableNoclip()
        end
        local bp = SetupBodyPosition(root)
        bp.Position = hrpGrandma.Position + Vector3.new(0,heightOffset,0)
    else
        if active then
            active = false
            DisableTrap(root)
            DisableNoclip()
        end
    end
end)
