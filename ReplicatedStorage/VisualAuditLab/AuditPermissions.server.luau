--!strict

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local folder = ReplicatedStorage:WaitForChild(
    "VisualAuditLab"
)

local permission = Instance.new("RemoteFunction")
permission.Name = "CheckPermission"
permission.Parent = folder

local ALLOWED_USERS = {
    -- [123456789] = true,
}

local function isAuthorized(player)
    if RunService:IsStudio() then
        return true
    end

    return ALLOWED_USERS[player.UserId] == true
end

permission.OnServerInvoke = function(player)
    return isAuthorized(player)
end
