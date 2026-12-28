--!strict

local Config = {}

Config.UI = {
    Title = "Visual Audit Lab",
    Width = 560,
    Height = 390,

    Background = Color3.fromRGB(18, 20, 28),
    Panel = Color3.fromRGB(28, 31, 42),
    Accent = Color3.fromRGB(75, 145, 255),
    Text = Color3.fromRGB(240, 242, 255),
}

Config.Visual = {
    Enabled = false,

    PlayerBox = true,
    BoxCorner = false,
    Skeleton = false,
    NameTags = true,
    Distance = true,
    HealthBar = true,

    Chams = false,
    Highlight = true,

    Color = Color3.fromRGB(0, 190, 255),
    Transparency = 0.35,

    MaxDistance = 500,
    UpdateInterval = 0.05,
}

Config.Aim = {
    Enabled = false,

    ShowFOV = true,
    ShowCenter = true,

    FOVRadius = 130,
    MaxDistance = 300,

    TargetPart = "Head",
    UpdateInterval = 0.05,
}

return Config
