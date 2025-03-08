local ReplicatedStorage = game:GetService("ReplicatedStorage")

local sendInvite = ReplicatedStorage.Functions.SendInvite :: RemoteFunction
local joinParty = ReplicatedStorage.Functions.JoinParty :: RemoteFunction
local syncParty = ReplicatedStorage.Events.SyncParty :: RemoteEvent
local teleportParty = ReplicatedStorage.Events.TeleportParty :: RemoteEvent

sendInvite.OnServerInvoke = function(_, playerInvited, party)
    local inviteStatus = sendInvite:InvokeClient(playerInvited, party)

    return inviteStatus
end

joinParty.OnServerInvoke = function(_, partyLeader)
    local canJoin = joinParty:InvokeClient(partyLeader)

    return canJoin
end


syncParty.OnServerEvent:Connect(function(newPlayer, playersInParty)    
    for _, player in pairs(playersInParty) do
        if player == newPlayer then 
            return
        else
            syncParty:FireClient(player, newPlayer)
        end
    end
end)

teleportParty.OnServerEvent:Connect(function(_, playersInParty)
    for _, player in pairs(playersInParty) do
        teleportParty:FireClient(player)
    end
end)


