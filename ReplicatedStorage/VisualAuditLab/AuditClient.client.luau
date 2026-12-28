--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

local folder = ReplicatedStorage:WaitForChild("VisualAuditLab")

local Config = require(folder.Config)
local VisualRenderer = require(folder.VisualRenderer)
local AimAnalyzer = require(folder.AimAnalyzer)

local permission = folder:WaitForChild("CheckPermission")

local success, allowed = pcall(function()
    return permission:InvokeServer()
end)

if not success or allowed ~= true then
    warn("Visual Audit Lab: acesso não autorizado.")
    return
end

local visual = VisualRenderer.new(Config.Visual)
local aim = AimAnalyzer.new(Config.Aim)

local gui = Instance.new("ScreenGui")
gui.Name = "VisualAuditLab"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame")

main.Size = UDim2.fromOffset(
    Config.UI.Width,
    Config.UI.Height
)

main.Position = UDim2.fromScale(0.5, 0.5)
main.AnchorPoint = Vector2.new(0.5, 0.5)

main.BackgroundColor3 = Config.UI.Background
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = main

local scale = Instance.new("UIScale")
scale.Parent = main

local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local viewport = camera.ViewportSize

    scale.Scale = math.clamp(
        math.min(
            viewport.X / 650,
            viewport.Y / 480
        ),
        0.55,
        1
    )
end

updateScale()

local cameraConnection

local function bindCamera()
    if cameraConnection then
        cameraConnection:Disconnect()
    end

    local camera = workspace.CurrentCamera
    if camera then
        cameraConnection = camera:GetPropertyChangedSignal(
            "ViewportSize"
        ):Connect(updateScale)
    end

    updateScale()
end

bindCamera()

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(
    bindCamera
)

local title = Instance.new("TextLabel")

title.Size = UDim2.new(1, 0, 0, 45)
title.BackgroundTransparency = 1
title.Text = Config.UI.Title
title.TextColor3 = Config.UI.Text
title.TextSize = 20
title.Font = Enum.Font.GothamBold
title.Parent = main

local dragging = false
local dragStart
local startPosition

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not dragging then return end

    if input.UserInputType ~= Enum.UserInputType.MouseMovement
        and input.UserInputType ~= Enum.UserInputType.Touch then
        return
    end

    local delta = input.Position - dragStart

    main.Position = UDim2.new(
        startPosition.X.Scale,
        startPosition.X.Offset + delta.X,
        startPosition.Y.Scale,
        startPosition.Y.Offset + delta.Y
    )
end)

local tabs = {}

local function createTab(name, index)
    local button = Instance.new("TextButton")

    button.Size = UDim2.fromOffset(160, 35)
    button.Position = UDim2.fromOffset(
        20 + (index - 1) * 175,
        55
    )

    button.Text = name
    button.TextColor3 = Color3.new(1, 1, 1)
    button.BackgroundColor3 = Config.UI.Panel
    button.Parent = main

    local page = Instance.new("Frame")

    page.Size = UDim2.new(1, -40, 1, -115)
    page.Position = UDim2.fromOffset(20, 100)

    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = main

    tabs[name] = page

    button.MouseButton1Click:Connect(function()
        for _, tab in pairs(tabs) do
            tab.Visible = false
        end

        page.Visible = true
    end)

    return page
end

local visualPage = createTab("Visual", 1)
local aimPage = createTab("Mira", 2)
local settingsPage = createTab("Config", 3)

visualPage.Visible = true

local function createToggle(parent, label, position, callback)
    local button = Instance.new("TextButton")

    button.Size = UDim2.fromOffset(220, 42)
    button.Position = UDim2.fromOffset(10, position)

    button.BackgroundColor3 = Config.UI.Panel
    button.TextColor3 = Config.UI.Text
    button.Font = Enum.Font.GothamMedium
    button.TextSize = 14

    button.Parent = parent

    local enabled = false

    local function refresh()
        button.Text = label .. (enabled and "  ON" or "  OFF")
        button.BackgroundColor3 = enabled
            and Config.UI.Accent
            or Config.UI.Panel
    end

    refresh()

    button.MouseButton1Click:Connect(function()
        enabled = not enabled
        refresh()
        callback(enabled)
    end)
end

createToggle(visualPage, "ESP", 10, function(enabled)
    if enabled then
        visual:Start()
    else
        visual:Stop()
    end
end)

createToggle(aimPage, "Análise de mira", 10, function(enabled)
    if enabled then
        aim:Start()
    else
        aim:Stop()
    end
end)

local info = Instance.new("TextLabel")

info.Size = UDim2.new(1, -20, 0, 80)
info.Position = UDim2.fromOffset(10, 10)

info.BackgroundTransparency = 1
info.TextColor3 = Config.UI.Text
info.TextWrapped = true
info.TextSize = 14

info.Text = "Ambiente autorizado\nVisual Audit Lab"
info.Parent = settingsPage
local RunService = game:GetService("RunService")

local overlay = Instance.new("Frame")
overlay.Name = "AimOverlay"
overlay.Size = UDim2.fromScale(1, 1)
overlay.BackgroundTransparency = 1
overlay.Parent = gui

local fov = Instance.new("Frame")
fov.Name = "FOV"
fov.AnchorPoint = Vector2.new(0.5, 0.5)
fov.BackgroundTransparency = 1
fov.Parent = overlay

local fovCorner = Instance.new("UICorner")
fovCorner.CornerRadius = UDim.new(1, 0)
fovCorner.Parent = fov

local fovStroke = Instance.new("UIStroke")
fovStroke.Color = Config.UI.Accent
fovStroke.Thickness = 2
fovStroke.Parent = fov

local centerDot = Instance.new("Frame")
centerDot.Name = "Center"

centerDot.Size = UDim2.fromOffset(6, 6)
centerDot.AnchorPoint = Vector2.new(0.5, 0.5)
centerDot.BackgroundColor3 = Config.UI.Accent
centerDot.BorderSizePixel = 0
centerDot.Parent = overlay

local dotCorner = Instance.new("UICorner")
dotCorner.CornerRadius = UDim.new(1, 0)
dotCorner.Parent = centerDot

RunService.RenderStepped:Connect(function()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local viewport = camera.ViewportSize
    local center = viewport / 2

    local radius = Config.Aim.FOVRadius

    fov.Size = UDim2.fromOffset(
        radius * 2,
        radius * 2
    )

    fov.Position = UDim2.fromOffset(
        center.X,
        center.Y
    )

    centerDot.Position = UDim2.fromOffset(
        center.X,
        center.Y
    )

    fov.Visible = aim.Enabled and Config.Aim.ShowFOV
    centerDot.Visible = aim.Enabled and Config.Aim.ShowCenter
end)
