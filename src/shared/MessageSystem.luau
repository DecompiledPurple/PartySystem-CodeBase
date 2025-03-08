local module = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

function module.sendErrorMessage(player: Player, message: string)
    local playerGui = player.PlayerGui
    local newMessage = ReplicatedStorage.GUI.SystemMessage:Clone() :: TextLabel

    task.delay(5, function()
        newMessage:Destroy()
    end)

    newMessage.Text = message
    newMessage.TextColor3 = Color3.fromRGB(255,0,0)
    newMessage.Parent = playerGui.Messages.MessagesLayout
     
end

function module.sendSuccessMessage(player: Player, message: string)
	local playerGui = player.PlayerGui
	local newMessage = ReplicatedStorage.GUI.SystemMessage:Clone() :: TextLabel

	task.delay(5, function()
		newMessage:Destroy()
	end)

	newMessage.Text = message
	newMessage.TextColor3 = Color3.fromRGB(0, 255, 0)
	newMessage.Parent = playerGui.Messages.MessagesLayout
end

return module