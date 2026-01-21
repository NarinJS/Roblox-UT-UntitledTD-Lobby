-- Declarations

-- Players service
local Players = game:GetService("Players")

-- We get the Teleport Box
local TPBox: BasePart = script.Parent

-- RStorage service
local RStorage = game:GetService("ReplicatedStorage")

-- The UIRemote is the remote that manages the selection menu appearing or dissapearing
local UIRemote = RStorage:FindFirstChild("TPBox"):FindFirstChild("TPBoxUI")

-- Server storage service
local ServerStorage = game:GetService("ServerStorage")

-- A global height to put the player inside a TP box
local teleportHeight: number = ServerStorage:FindFirstChild("UIBox"):FindFirstChild("Height").Value

-- Bool to be able to touch the box
local canTouch: boolean = true

-- Data manager module 
local DataManager = require(game:GetService("ServerScriptService"):FindFirstChild("DataManager"))

-- When the TPBox is touched
TPBox.Touched:Connect(function(hit: BasePart): () 
	
	-- We check if the parent of the hit (the player who made the colision) is a player seeing if it has a humanoid part
	local character: Model = hit.Parent
	local human = character:FindFirstChild("Humanoid")
	
	-- If its the case then we check what player did that
	if human then
		
		-- Then we check if it has a correct Humanoid Root Part (shouldn't be necessary most of the times but its a good practice)
		local hrp = character:FindFirstChild("HumanoidRootPart")
		
		-- If it exists and you can touch the box
		if hrp and canTouch then
			
			-- If everything is correct we TP the player inside the cube and we send the client the UI toggling Remote thanks to the canTouch param
			-- True = Activate UI, False = Hide UI
			local player: Player = Players:GetPlayerFromCharacter(character)
			
			-- We sum the X and Z coord of the Teleport box thats been touched to the player, and sum the height with the global height value
			-- We teleport the player to the coordinate that has been result of the line below this
			hrp.CFrame = CFrame.new(TPBox.Position + Vector3.new(0, teleportHeight, 0))
			
			-- We send to the player the necessary things so they enable the UI
			UIRemote:FireClient(player, canTouch, TPBox.Position, DataManager.returnCounterCache(player.UserId))
			
			-- We disable the canTouch bool
			canTouch = false
		end
	end
end)

-- When the server gets a remote (its always from the exit button) then we hide the UI
UIRemote.OnServerEvent:Connect(function(player: Player): ()
	
	-- We get the character
	local character: Model = player.Character
	
	-- If it exists (it always should)
	if character then
		
		-- We get its Humanoid Root Part
		local hrp = character:FindFirstChild("HumanoidRootPart")
		
		-- If it exists (it should) and you can't touch
		if hrp and not canTouch then
			
			-- You send to the client the necessary parameters to disable the UI
			UIRemote:FireClient(player, canTouch)
						
			-- We get the actual position of the box
			local boxCFrame = TPBox.CFrame
			
			-- We get where it's facing
			local forward = boxCFrame.LookVector
			
			-- We get the middle of the box (Z position / 2) and add 5 so the player doest teleport inside
			local distance = TPBox.Size.Z / 2 + 5
			
			-- Finally we sum up the coordinates, we get the actual position, and sum where its facing multiplied by how much we want the player
			-- To spawn away from the box, this way we make the player be teleported to the middle of the box, but outside it
			local targetPosition = boxCFrame.Position + forward * distance
			
			-- We just sum the global height, so it doesnt spawn on the floor
			targetPosition = targetPosition + Vector3.new(0, teleportHeight, 0) 
	
			-- We TP the player to that position
			hrp.CFrame = CFrame.new(targetPosition)
			
			-- We make the task wait to avoid entering again instantly to the box and enable the bool again later so we can go inside the box.
			task.wait(0.3)
			canTouch = true
		end

	end
end)