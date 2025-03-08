local party = {}
party.__index = party 

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local MessageSystem = require(ReplicatedStorage.Shared.MessageSystem)
local playerDisplay = ReplicatedStorage.GUI.PlayerInParty :: TextLabel

party.MAX_PLAYERS = 2

function party.new(partyLeader : Player)
    local newParty = {}
    newParty.PartyLeader = partyLeader -- realized Players[1] will always be partyleader meaning redundancy but Im too lazy to change it
    newParty.Players = {partyLeader}
    setmetatable(newParty, party)

    local playerGui = partyLeader.PlayerGui
    local newPlayerDisplay = playerDisplay:Clone()

    playerGui.Main.Enabled = false
    playerGui.CurrentParty.Enabled = true

    newPlayerDisplay.Text = partyLeader.Name
    newPlayerDisplay.TextStrokeColor3 = Color3.fromRGB(255,255,0)
    newPlayerDisplay.TextStrokeTransparency = 0
    newPlayerDisplay.Parent = playerGui.CurrentParty.Main.Layout1
    
    return newParty
end

function party:Invite(playerInvited : string)
    if #self.Players == party.MAX_PLAYERS then
        MessageSystem.sendErrorMessage(self.PartyLeader, "Party is full. Couldn't send Invite")
        return
    end
    if Players:FindFirstChild(playerInvited) then
        local player = Players[playerInvited]
        local inviteFunction = ReplicatedStorage.Functions.SendInvite :: RemoteFunction
        local inviteStatus = inviteFunction:InvokeServer(player, self) :: boolean | string
        
        if inviteStatus == true then
            MessageSystem.sendSuccessMessage(self.PartyLeader, "Sent Invite to ".. player.Name)
        else
            MessageSystem.sendErrorMessage(self.PartyLeader, inviteStatus)
        end
    else
        MessageSystem.sendErrorMessage(self.PartyLeader, "User not found")
    end
end

function party:TeleportToGame()
    ReplicatedStorage.Events.TeleportParty:FireServer(self.Players)
end


function party:Call()
    print("PartyLeader is "..self.PartyLeader.Name)
    print(self.Players)
end

return party