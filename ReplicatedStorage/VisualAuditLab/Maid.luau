--!strict

local Maid = {}
Maid.__index = Maid

function Maid.new()
    return setmetatable({
        Tasks = {}
    }, Maid)
end

function Maid:Give(taskObject)
    table.insert(self.Tasks, taskObject)
    return taskObject
end

function Maid:Clean()
    for _, taskObject in ipairs(self.Tasks) do
        local kind = typeof(taskObject)

        if kind == "RBXScriptConnection" then
            taskObject:Disconnect()

        elseif kind == "Instance" then
            taskObject:Destroy()

        elseif type(taskObject) == "function" then
            taskObject()
        end
    end

    table.clear(self.Tasks)
end

return Maid
