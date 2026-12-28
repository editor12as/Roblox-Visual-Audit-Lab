--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Maid = require(script.Parent.Maid)

local VisualRenderer = {}
VisualRenderer.__index = VisualRenderer

function VisualRenderer.new(config)
    local self = setmetatable({}, VisualRenderer)

    self.Config = config
    self.Maid = Maid.new()
    self.Objects = {}
    self.Enabled = false

    return self
end

local function makeFrame(parent, size, position, color)
    local frame = Instance.new("Frame")

    frame.Size = size
    frame.Position = position
    frame.BackgroundColor3 = color
    frame.BorderSizePixel = 0
    frame.Parent = parent

    return frame
end

function VisualRenderer:CreateESP(player)
    if player == Players.LocalPlayer then
        return
    end

    self:RemoveESP(player)

    local character = player.Character
    if not character then
        return
    end

    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")

    if not root or not humanoid then
        return
    end

    local gui = Instance.new("BillboardGui")

    gui.Name = "AuditESP"
    gui.Adornee = root
    gui.Size = UDim2.fromOffset(100, 160)
    gui.StudsOffset = Vector3.new(0, 1, 0)
    gui.AlwaysOnTop = true
    gui.ResetOnSpawn = false
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

    local box = makeFrame(
        gui,
        UDim2.fromScale(1, 1),
        UDim2.fromScale(0, 0),
        self.Config.Color
    )

    box.BackgroundTransparency = 1
    box.Visible = self.Config.PlayerBox

    local stroke = Instance.new("UIStroke")
    stroke.Color = self.Config.Color
    stroke.Thickness = 2
    stroke.Parent = box

    local name = Instance.new("TextLabel")

    name.Size = UDim2.fromOffset(150, 25)
    name.Position = UDim2.new(0.5, -75, 0, -30)

    name.BackgroundTransparency = 1
    name.TextColor3 = self.Config.Color
    name.TextScaled = true
    name.Text = player.DisplayName
    name.Visible = self.Config.NameTags
    name.Parent = gui

    local distance = Instance.new("TextLabel")

    distance.Size = UDim2.fromOffset(150, 20)
    distance.Position = UDim2.new(0.5, -75, 1, 5)

    distance.BackgroundTransparency = 1
    distance.TextColor3 = Color3.new(1, 1, 1)
    distance.TextScaled = true
    distance.Visible = self.Config.Distance
    distance.Parent = gui

    local healthBack = makeFrame(
        gui,
        UDim2.fromOffset(6, 160),
        UDim2.fromOffset(-12, 0),
        Color3.fromRGB(65, 65, 65)
    )

    healthBack.Visible = self.Config.HealthBar

    local healthFill = makeFrame(
        healthBack,
        UDim2.fromScale(1, 1),
        UDim2.fromScale(0, 0),
        Color3.fromRGB(40, 230, 100)
    )

    healthFill.AnchorPoint = Vector2.new(0, 1)
    healthFill.Position = UDim2.fromScale(0, 1)

    local highlight = Instance.new("Highlight")

    highlight.Name = "AuditHighlight"
    highlight.Adornee = character
    highlight.FillColor = self.Config.Color
    highlight.OutlineColor = self.Config.Color
    highlight.FillTransparency = self.Config.Transparency
    highlight.OutlineTransparency = 0

    highlight.DepthMode = Enum.HighlightDepthMode.Occluded
    highlight.Enabled = self.Config.Highlight or self.Config.Chams
    highlight.Parent = character

    self.Objects[player] = {
        GUI = gui,
        Highlight = highlight,
        Distance = distance,
        Health = healthFill,
        Humanoid = humanoid,
        Root = root,
    }
end

function VisualRenderer:RemoveESP(player)
    local object = self.Objects[player]

    if not object then
        return
    end

    if object.GUI then
        object.GUI:Destroy()
    end

    if object.Highlight then
        object.Highlight:Destroy()
    end

    self.Objects[player] = nil
end

function VisualRenderer:Update()
    local camera = Workspace.CurrentCamera
    if not camera then
        return
    end

    for player, object in pairs(self.Objects) do
        local root = object.Root
        local humanoid = object.Humanoid

        if not root.Parent or not humanoid.Parent then
            self:RemoveESP(player)
            continue
        end

        local distance = (
            camera.CFrame.Position - root.Position
        ).Magnitude

        object.GUI.Enabled = distance <= self.Config.MaxDistance

        object.Distance.Text = string.format(
            "%.0f studs",
            distance
        )

        local healthPercent = math.clamp(
            humanoid.Health / math.max(humanoid.MaxHealth, 1),
            0,
            1
        )

        object.Health.Size = UDim2.fromScale(
            1,
            healthPercent
        )
    end
end

function VisualRenderer:Start()
    if self.Enabled then
        return
    end

    self.Enabled = true

    for _, player in ipairs(Players:GetPlayers()) do
        self:CreateESP(player)
    end

    self.Maid:Give(
        Players.PlayerAdded:Connect(function(player)
            self.Maid:Give(
                player.CharacterAdded:Connect(function()
                    task.wait(0.5)

                    if self.Enabled then
                        self:CreateESP(player)
                    end
                end)
            )
        end)
    )

    for _, player in ipairs(Players:GetPlayers()) do
        self.Maid:Give(
            player.CharacterAdded:Connect(function()
                task.wait(0.5)

                if self.Enabled then
                    self:CreateESP(player)
                end
            end)
        )
    end

    self.Maid:Give(
        Players.PlayerRemoving:Connect(function(player)
            self:RemoveESP(player)
        end)
    )

    local elapsed = 0

    self.Maid:Give(
        RunService.Heartbeat:Connect(function(dt)
            elapsed += dt

            if elapsed < self.Config.UpdateInterval then
                return
            end

            elapsed = 0
            self:Update()
        end)
    )
end

function VisualRenderer:Stop()
    self.Enabled = false
    self.Maid:Clean()

    local players = {}

    for player in pairs(self.Objects) do
        table.insert(players, player)
    end

    for _, player in ipairs(players) do
        self:RemoveESP(player)
    end
end

return VisualRenderer
