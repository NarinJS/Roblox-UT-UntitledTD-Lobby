-- Declarations

-- TPData is the variable for the module that manages the teleport data that will be sent before the TP.
local TPData = require(script.Parent.TPData)
local RStorage = game:GetService("ReplicatedStorage")

-- TPRemote Remote: The remote that defines when a player is getting TPed to another place
local TPRemote = RStorage:FindFirstChild("TPBox"):FindFirstChild("Teleports")

-- We define the TP Service
local TP = game:GetService("TeleportService")

-- We define the DataManager
local DataManager = require(script.Parent.Parent.DataManager)

-- When we get the signal to send a player
TPRemote.OnServerEvent:Connect(function(player: Player, level: string): ()
	
	local requiredcounter: number = 77
	
	if level == "hardcore" and DataManager.returnCounterCache(player.UserId) < requiredcounter then
		warn("A player tried to teleport to hardcore with no level, User: ", player.Name)
		player:Kick("Message error: Tried to access Hardcore without having necessary level")
	end
	
	-- If the level exists
	if TPData.getLevels()[level] then
		
		-- We add the counter to the TP data
		TPData.addPlayercounter(player.UserId)

		-- We create the TPOptions with its info inside
		local TpOptions = Instance.new("TeleportOptions")
		
		-- We make it reserve a server
		TpOptions.ShouldReserveServer = true
		
		-- We set the temp info thats going to be sent with the TP
		TpOptions:SetTeleportData(TPData.getTPData(player.UserId))
	
		-- We try to send the player
		local success, errorMessage = pcall(function(): ()
			TP:TeleportAsync(TPData.getPlaceID(level), {player}, TpOptions)
		end)
	
		if not success then
			-- If not success we log it
			warn("Error teleporting, error:", errorMessage .. ". Player Name:", player.Name)
		end		
	else
	-- Else we kick for prevention, easier to rejoin than to monitorize
	player:Kick("If you didnt do anything bad, screenshot this to the devs, Error name: Invalid TP Data")
	warn("A player has sent invalid data to teleport, Player Name: ", player.Name)
	end
end)

