--!strict

local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local Maid = require(script.Parent.Maid)

local AimAnalyzer = {}
AimAnalyzer.__index = AimAnalyzer

function AimAnalyzer.new(config)
    local self = setmetatable({}, AimAnalyzer)

    self.Config = config
    self.Maid = Maid.new()

    self.Enabled = false
    self.CurrentTarget = nil

    self.Metrics = {
        Distance = 0,
        Angle = 0,
        ScreenError = 0,
        AcquisitionTime = 0,
    }

    return self
end

function AimAnalyzer:GetTargets()
    local folder = Workspace:FindFirstChild("AuditTargets")

    if not folder then
        return {}
    end

    return folder:GetChildren()
end

function AimAnalyzer:Analyze()
    local camera = Workspace.CurrentCamera

    if not camera then
        return
    end

    local viewport = camera.ViewportSize
    local center = viewport / 2

    local bestTarget = nil
    local bestError = math.huge

    for _, model in ipairs(self:GetTargets()) do
        if not model:IsA("Model") then
            continue
        end

        local part = model:FindFirstChild(
            self.Config.TargetPart
        )

        local humanoid = model:FindFirstChildOfClass(
            "Humanoid"
        )

        if not part or not part:IsA("BasePart") then
            continue
        end

        if humanoid and humanoid.Health <= 0 then
            continue
        end

        local worldDistance = (
            camera.CFrame.Position - part.Position
        ).Magnitude

        if worldDistance > self.Config.MaxDistance then
            continue
        end

        local screenPosition, visible =
            camera:WorldToViewportPoint(part.Position)

        if not visible then
            continue
        end

        local screenPoint = Vector2.new(
            screenPosition.X,
            screenPosition.Y
        )

        local errorDistance = (
            screenPoint - center
        ).Magnitude

        if errorDistance > self.Config.FOVRadius then
            continue
        end

        local direction = (
            part.Position - camera.CFrame.Position
        ).Unit

        local dot = math.clamp(
            camera.CFrame.LookVector:Dot(direction),
            -1,
            1
        )

        local angle = math.deg(math.acos(dot))

        if errorDistance < bestError then
            bestError = errorDistance
            bestTarget = model

            self.Metrics.Distance = worldDistance
            self.Metrics.Angle = angle
            self.Metrics.ScreenError = errorDistance
        end
    end

    self.CurrentTarget = bestTarget
end

function AimAnalyzer:Start()
    if self.Enabled then
        return
    end

    self.Enabled = true

    local elapsed = 0

    self.Maid:Give(
        RunService.Heartbeat:Connect(function(dt)
            elapsed += dt

            if elapsed < self.Config.UpdateInterval then
                return
            end

            elapsed = 0
            self:Analyze()
        end)
    )
end

function AimAnalyzer:Stop()
    self.Enabled = false
    self.CurrentTarget = nil

    self.Maid:Clean()
end

return AimAnalyzer
