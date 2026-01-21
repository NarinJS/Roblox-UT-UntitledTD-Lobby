-- Module to centralize all data
local module = {}

-- We define the type that will hold all the data
type data = {
	counter: number,
}

-- We define the table that will hold all players Data with the type data in every [number] inside it
local playerData: {[number]: data} = {}


-- **DATASTORE**
--

-- We get the Players data from the cloud
local DataStore = game:GetService("DataStoreService")
local PlayerDataStore = DataStore:GetDataStore("PlayerData")

-- Func to execute :getAsync centralized, it returns a type "data" (the table that each player will have)
-- This just either returns a completed table or returns a new one (check returnplayerdata func)
function module.getAsync(playerID: number): data
	local data: data = PlayerDataStore:GetAsync(playerID)
	return data or module.returnPlayerData(playerID)
end

-- Func to execute :setAsync centralized, it sets to the cloud to player ID and the actual data we have stored
-- It returns the most recent cache + it updates it to the cloud
function module.setAsync(playerID: number): data
	PlayerDataStore:setAsync(playerID, module.returnPlayerData(playerID))
	
	return module.returnPlayerData(playerID)
end

-- **ALL DATA IN CACHE STORED IN SERVER WHILE USER IS INGAME**
--

-- This adds a new player to the table with default values, only will execute the first time someone ever joins probably
function module.addPlayer(playerID: number): ()
	if not playerData[playerID] then
		playerData[playerID] = {
			-- The -1 indicates danger, it should be handled in somewhere else that this becomes 0
			counter = -1
		}
	end
end

-- This returns the player data of whoever is asking it, this is cache level, not cloud
function module.returnPlayerData(playerID: number): data
	-- If no player it creates it
	if not playerData[playerID] then
		module.addPlayer(playerID)
	end
	
	-- returns the data
	return playerData[playerID]
end

-- This sets the player data of whoever is asking it, this is cache level, not cloud
function module.setPlayerData(playerID: number, playertable: data): ()
	-- If no player it creates it
	if not playerData[playerID] then
		module.addPlayer(playerID)
	end
	
	-- returns the data
	playerData[playerID] = playertable
end

-- This deletes the player data of whoever is leaving, this is cache level, not cloud
function module.deletePlayerData(playerID: number): ()
	-- If no player then nothing to delete
	if playerData[playerID] then
		playerData[playerID] = nil
	end
end

-- **TOWERS**
--
-- This is for the future


-- **UI COUNTER**
--
-- Func for updating counter cache
function module.updateCounterCache(playerID: number, num: number): ()
	-- If no player data in cache then add it
	if not playerData[playerID] then
		module.addPlayer(playerID)
	end
	
	-- It should exist after the last comprovation so no if here
	-- It just adds the num gotten as a parameter as .counter
	playerData[playerID].counter = num
end

-- Func for returning counter cache
function module.returnCounterCache(playerID: number): number
	
	-- If no player data in cache then add it
	if not playerData[playerID] then
		module.addPlayer(playerID)
	end
	
	-- Return the counter or -1 if something weird happens
	return playerData[playerID].counter or -1
end

return module