local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local PartyModule = require(ReplicatedStorage.Shared.PartyModule)
local MessageSystem = require(ReplicatedStorage.Shared.MessageSystem)

local player = Players.LocalPlayer

local playerGui = player.PlayerGui
local mainGui = playerGui:WaitForChild("Main")
local playerDisplay = ReplicatedStorage.GUI.PlayerInParty :: TextLabel
local makePartyButton = mainGui.Main.MakeParty :: GuiButton
local sendInviteButton = playerGui.CurrentParty.Invite.InvitePlayer :: GuiButton
local acceptButton = mainGui.Invites.Accept :: GuiButton
local declineButton = mainGui.Invites.Decline :: GuiButton
local startGameButton = playerGui.CurrentParty.Invite.StartGame :: GuiButton

local currentInvite
local currentParty 

local function createParty()
    mainGui.Enabled = false 
    currentParty = PartyModule.new(player)
end

local function invitePlayer()
    local invitedPlayer = playerGui.CurrentParty.Invite.TextBox.Text
    currentParty:Invite(invitedPlayer)
end

local function recieveInvite(party)
    if currentInvite then
        return "Player has already recieved an invite."
    elseif currentParty then
        return "Player has already joined a party."
    else
        local newInvite = ReplicatedStorage.GUI.PartyJoin:Clone() :: TextLabel
        newInvite.Text = party.PartyLeader.Name.."'s Party"
        newInvite.Parent = mainGui.Invites.Layout1

        currentInvite = party 

        return true -- player has been invited
    end
end

local function recieveJoinRequest()
    if #currentParty.Players < PartyModule.MAX_PLAYERS then
        return true
    else
        return "The party is full"
    end
end

function joinParty()
	ReplicatedStorage.Events.SyncParty:FireServer(currentParty.Players)
    
    table.insert(currentParty.Players, player)

	for i, player in pairs(currentParty.Players) do
		local newPlayerDisplay = playerDisplay:Clone()
		newPlayerDisplay.Text = player.Name
		newPlayerDisplay.Parent = playerGui.CurrentParty.Main.Layout1
        if i == 1 then
            newPlayerDisplay.TextStrokeColor3 = Color3.fromRGB(255,255,0)
            newPlayerDisplay.TextStrokeTransparency = 0
        end
	end

	playerGui.Main.Enabled = false
	playerGui.CurrentParty.Enabled = true
    playerGui.CurrentParty.Invite.Visible = false -- stops the player from inviting entirely, as they are not party leader
end

local function declineInvite()
    if not currentInvite then
        return
    end
    mainGui.Invites.Layout1.PartyJoin:Destroy()
    currentInvite = nil
end

local function acceptInvite()
    if not currentInvite then
        return
    end

	local canJoin = ReplicatedStorage.Functions.JoinParty:InvokeServer(currentInvite.PartyLeader) :: boolean | string
    if canJoin == true then
        currentParty = currentInvite
        currentInvite = nil
        joinParty()
    else
        declineInvite()
        MessageSystem.sendErrorMessage(player, canJoin)
    end
end

local function syncParty(newPlayer)
    local newPlayerDisplay = playerDisplay:Clone()
     newPlayerDisplay.Text = newPlayer.Name
     newPlayerDisplay.Parent = playerGui.CurrentParty.Main.Layout1

    table.insert(currentParty.Players, newPlayer)
end

local function teleportParty()
    TeleportService:Teleport(6980310076, player)
end

local function startGame()
    currentParty:TeleportToGame()
end

makePartyButton.MouseButton1Click:Connect(createParty)
sendInviteButton.MouseButton1Click:Connect(invitePlayer)
declineButton.MouseButton1Click:Connect(declineInvite)
acceptButton.MouseButton1Click:Connect(acceptInvite)
startGameButton.MouseButton1Click:Connect(startGame)
ReplicatedStorage.Events.SyncParty.OnClientEvent:Connect(syncParty)
ReplicatedStorage.Events.TeleportParty.OnClientEvent:Connect(teleportParty)

local sendInvite = ReplicatedStorage.Functions.SendInvite :: RemoteFunction
local joinPartyRequest = ReplicatedStorage.Functions.JoinParty :: RemoteFunction
sendInvite.OnClientInvoke = recieveInvite
joinPartyRequest.OnClientInvoke = recieveJoinRequest