-- TENMASKI CHAMS ESP (АВТОМАТИЧЕСКИЙ ЦВЕТ КОМАНД)

local players = game:GetService("Players")
local localPlayer = players.LocalPlayer
local runService = game:GetService("RunService")

-- ========== НАСТРОЙКИ ==========
local settings = {
    enabled = true,
    useTeamColor = true, -- true = цвет команды
    customColor = Color3.new(1, 0, 0), -- если useTeamColor = false
    transparency = 0.5,
    outline = true,
    outlineColor = Color3.new(1, 1, 1),
}

-- ========== ХРАНИЛИЩЕ ==========
local chams = {}

-- ========== ФУНКЦИЯ ОПРЕДЕЛЕНИЯ ЦВЕТА КОМАНДЫ ==========
local function getTeamColor(player)
    -- Пропускаем себя
    if player == localPlayer then return nil end
    
    -- Если у игрока есть команда
    if player.Team then
        -- Возвращаем цвет команды
        return player.Team.TeamColor.Color
    end
    
    -- Если нет команды, определяем по нейтральному цвету
    -- Например, белый или серый
    return Color3.new(0.7, 0.7, 0.7) -- серый для нейтральных
end

-- ========== ФУНКЦИЯ ПОЛУЧЕНИЯ ЦВЕТА ДЛЯ ВРАГОВ ==========
local function getEnemyColor(player)
    if player.Team then
        -- Если есть команда - берем цвет команды
        return player.Team.TeamColor.Color
    else
        -- Если нет команды - красный (враг)
        return Color3.new(1, 0, 0)
    end
end

-- ========== ФУНКЦИЯ ПОЛУЧЕНИЯ ЦВЕТА ДЛЯ СОЮЗНИКОВ ==========
local function getAllyColor(player)
    if player.Team then
        -- Синий для союзников (или цвет их команды)
        return Color3.new(0, 0, 1)
    else
        -- Если нет команды - зеленый (нейтральный)
        return Color3.new(0, 1, 0)
    end
end

-- ========== СОЗДАНИЕ CHAMS ==========
local function createChams(player)
    if player == localPlayer then return end
    
    local function updateHighlight()
        local character = player.Character
        if not character then return end
        
        -- Удаляем старый Highlight
        if player:FindFirstChildOfClass("Highlight") then
            player:FindFirstChildOfClass("Highlight"):Destroy()
        end
        
        -- Создаем новый
        local highlight = Instance.new("Highlight")
        highlight.Parent = character
        
        -- Определяем цвет в зависимости от команды
        if localPlayer.Team and player.Team then
            -- Если есть команды у обоих
            if localPlayer.Team == player.Team then
                -- Союзник - синий
                highlight.FillColor = Color3.new(0, 0, 1)
            else
                -- Враг - красный (цвет его команды)
                highlight.FillColor = player.Team.TeamColor.Color
            end
        else
            -- Если нет команд или один без команды
            -- Считаем всех врагами (красный)
            highlight.FillColor = Color3.new(1, 0, 0)
        end
        
        highlight.FillTransparency = settings.transparency
        highlight.OutlineColor = settings.outlineColor
        highlight.OutlineTransparency = settings.outline and 0 or 1
    end
    
    -- Обновляем при появлении персонажа
    player.CharacterAdded:Connect(function()
        task.wait(0.5)
        updateHighlight()
    end)
    
    -- Обновляем при смене команды
    player:GetPropertyChangedSignal("Team"):Connect(updateHighlight)
    
    -- Если персонаж уже есть
    if player.Character then
        updateHighlight()
    end
end

-- ========== УДАЛЕНИЕ ==========
local function removeChams(player)
    if player.Character then
        local highlight = player.Character:FindFirstChildOfClass("Highlight")
        if highlight then
            highlight:Destroy()
        end
    end
end

-- Создаем для всех игроков
for _, player in ipairs(players:GetPlayers()) do
    createChams(player)
end

players.PlayerAdded:Connect(createChams)
players.PlayerRemoving:Connect(removeChams)

-- Обновляем при смене команды у локального игрока
localPlayer:GetPropertyChangedSignal("Team"):Connect(function()
    -- Пересоздаем все chams
    for _, player in ipairs(players:GetPlayers()) do
        if player ~= localPlayer then
            removeChams(player)
            createChams(player)
        end
    end
end)

-- ========== API ==========
local Chams = {}

function Chams:Toggle()
    settings.enabled = not settings.enabled
    for _, player in ipairs(players:GetPlayers()) do
        if player ~= localPlayer and player.Character then
            local highlight = player.Character:FindFirstChildOfClass("Highlight")
            if highlight then
                highlight.Enabled = settings.enabled
            end
        end
    end
    return settings.enabled
end

function Chams:SetTransparency(transparency)
    settings.transparency = transparency
    for _, player in ipairs(players:GetPlayers()) do
        if player ~= localPlayer and player.Character then
            local highlight = player.Character:FindFirstChildOfClass("Highlight")
            if highlight then
                highlight.FillTransparency = transparency
            end
        end
    end
end

function Chams:SetOutline(state)
    settings.outline = state
    for _, player in ipairs(players:GetPlayers()) do
        if player ~= localPlayer and player.Character then
            local highlight = player.Character:FindFirstChildOfClass("Highlight")
            if highlight then
                highlight.OutlineTransparency = state and 0 or 1
            end
        end
    end
end

return Chams
