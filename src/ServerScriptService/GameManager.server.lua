-- Import the Players, using the GetService method, that imports the game service called "Players"
local Players = game:GetService("Players")

-- Import the Data Manager and the Temporal teleport data module
local DataManager = require(script.Parent.DataManager)
local TPData = require(script.Parent.Teleports.TPData)

-- We call the replicated Storage and make the remote counter a variable
local RStorage = game:GetService("ReplicatedStorage")

-- This Remote is used to increase the counter every time its called
local RemoteCounter = RStorage:FindFirstChild("UICounter"):FindFirstChild("RemoteCounter")

--
-- When the player enters
Players.PlayerAdded:Connect(function(player: Player): ()

	-- We make the pcall with the success bool and the info returned as "result"
	local success: boolean, result = pcall(function()
		return DataManager.getAsync(player.UserId)
	end)

	-- No info? Then we kick the player so he rejoins (Integrity measures, easier to handle than other measures)
	if not success then
		warn(player.Name.. "'s data couldnt be loaded. Error:", tostring(result))
		player:Kick("Rejoin, your information was not loaded correctly. Error:", tostring(result) .. ". If this persists, talk to devs")
	end
	
	-- If everything is alr we just set the data to be the result (or an empty data table if somehow its nil and it doesnt trigger the kick)
	DataManager.setPlayerData(player.UserId, result or DataManager.returnPlayerData(player.UserId))
	
	-- Send to the client the cache, being now set.
	RemoteCounter:FireClient(player, DataManager.returnCounterCache(player.UserId))
end)

--
-- When player disconnects
game.Players.PlayerRemoving:Connect(function(player: Player): ()

	-- Variables needed to make multiple pcall if failure
	local attempts: number = 0
	local maxattempts: number = 3
	local success: boolean
	local err

	-- We try to pcall the set async up to 3 times
	while not success and attempts < maxattempts do
		success, err = pcall(function()
			DataManager.setAsync(player.UserId)
		end)

		-- Retry up to 3 times if error with error message
		if not success then
			warn("Data saving failed, attempt number", attempts .. ". Error:", tostring(err) .. ". Player:", player.Name)
			attempts += 1
			task.wait(1)
		end
	end
	
	-- If no success after 3 tries then warn
	if not success then
		warn("No data saving possible after", attempts, "attempts. Please talk to devs, Error:", tostring(err) .. ". Player:", player.Name)
	end

	-- Remove his cache
	DataManager.deletePlayerData(player.UserId) 
	TPData.deletePlayer(player.UserId)
end)


--
-- Save data when server shutdown
game:BindToClose(function(): ()
	
	-- For every player in the server
	for _, player: Player in ipairs(game.Players:GetPlayers()) do

		-- We pcall the setting async
		local success: boolean, err = pcall(function()
			DataManager.setAsync(player.UserId)
		end)

		-- If it doesnt work we just register the error
		if not success then
			warn("Data saving Failed. Error:", tostring(err) .. ". Player:", player.Name)
		end
	end
end)

--
-- Creates a couroutine with task.spawn (separate task that doesnt block the game's thread)
task.spawn(function(): ()
	-- Start an inf loop
	-- Wait 60 sec so the thing is only done once in 60 sec	

	local secondscooldown: number = 60
	
	while task.wait(secondscooldown) do

		-- For each player (_ is the numerical value of the player, we dont care bout it, "player" is the player itself).
		for _, player: Player in ipairs(game.Players:GetPlayers()) do

			-- We protect the thing with a pcall so game doesnt boom if it fails and we save the thing in cloud
			local success: boolean, err = pcall(function()
				-- We set async the data
				DataManager.setAsync(player.UserId)
			end)
			
			-- If autosave fails we print it alongside the error
			if not success then
				print("Error autosaving data:", tostring(err))
			end
		end
	end
end)


