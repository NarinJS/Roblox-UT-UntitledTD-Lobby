-- This is the module that will manage temp teleporting data and other TP things
local module = {}

-- This is the module that manages the Data
local DataManager = require(script.Parent.Parent.DataManager)

-- Type for levels
type LevelType = {
	placeID: number,
	name: string
}

-- An array with all the levels, each [string] element has its level type
local levels: {[string]: LevelType} = {
	normal = {
		-- Each level has its ID and name
		placeID = 134895590187963,
		name = "normal"
	},
	hard = {
		placeID = 125528674491167,
		name = "hard"
	},
	hardcore = {
		placeID = 77233823831606,
		name = "hardcore"
	}
}

-- We create the type TeleportData, that will act as a placeholder with every type of data we send on the TP
-- Basically this is to mantain integrity
type TeleportData = {
	counter: number
}

-- The array that holds teleport data for each player before being sent
-- Each player will hold its own array inside defined by its user ID 
local TPdata: {[number]: TeleportData} = {}

-- Func to add a player to the TPData array
function module.addPlayer(playerID: number): ()
	-- If the TPData array of the user who's asking for this exists, it returns it
	-- if not it creates an empty one with the user's ID
	TPdata[playerID] = TPdata[playerID] or {
		
		-- We initialitize default values if table doesnt exist (this should never be sent to the levels)
		counter = -1
	}
end

-- Func to add a player UI counter to the TPData array
function module.addPlayercounter(playerID: number): ()
	
	-- If the player's own array doesnt exist, we make a new one with the function that already exists here. 
	if not TPdata[playerID] then
		module.addPlayer(playerID)
	end
	
	-- We check out for an element called .counter in the user Id table, if it exists (it should cuz of default)
	-- We put the counter value, if for some reason it doesnt we just put the -1 there (-1 should never happen)
	TPdata[playerID].counter = DataManager.returnCounterCache(playerID) or -1
end

-- Delete player from array of local TP Data cache
function module.deletePlayer(playerID: number): ()
	TPdata[playerID] = nil
end

-- Get their TP Data from array
function module.getTPData(playerID: number): TeleportData
	return TPdata[playerID]
end

-- Return all the levels
function module.getLevels(): {[string]: LevelType}
	return levels
end

-- Return the place ID of the level (more secure if we do it from here)
function module.getPlaceID(place: string): number
	return levels[place].placeID or 9475569940
end

return module
