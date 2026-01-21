-- Import the Players, using the GetService method, that imports the game service called "Players"
local Players = game:GetService("Players")

-- Import the Data Manager module
local DataManager = require(script.Parent.Parent.DataManager)

-- We call the replicated Storage and make the remote counter a variable
local RStorage = game:GetService("ReplicatedStorage")

-- This Remote is used to increase the counter every time its called
local RemoteCounter = RStorage:FindFirstChild("UICounter"):FindFirstChild("RemoteCounter")

-- We create the lastCallTable type
type lastCallTable = {
	[number]: number
}

-- We create the lastCall table
local lastCall: lastCallTable = {}

-- From the import "Players", when PlayerAdded (someone joins the game) happens, make a :Connect to the attached function
-- :Connect makes that something happens after an event (in this case joining the game) is called, without :Connect this wouldn't work
-- Using player as a parameter, roblox does the variable automatically when you connect to "playeradded", so you just name it player and ez.
RemoteCounter.OnServerEvent:Connect(function(player: Player): ()
	local now: number = os.clock()
	local cooldown: number = 0.1
	
	-- Serversided antispam
	if lastCall[player.UserId] and now - lastCall[player.UserId] < cooldown then
		return
	end
	
	-- We define the last call of each player being now if the previous conditions are false
	lastCall[player.UserId] = now
	
	-- We tell the LabelText to be updated, also we give him the player, necessary so it knows the client
	DataManager.updateCounterCache(player.UserId, DataManager.returnCounterCache(player.UserId) + 1) 
	RemoteCounter:FireClient(player, DataManager.returnCounterCache(player.UserId))
end)

-- When the player leaves we clear his last call
Players.PlayerRemoving:Connect(function(player: Player): ()
	lastCall[player.UserId] = nil
end)

