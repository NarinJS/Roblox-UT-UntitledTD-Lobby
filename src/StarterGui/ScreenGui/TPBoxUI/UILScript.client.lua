-- Replicated storage service
local RStorage = game:GetService("ReplicatedStorage")

-- We declare the remote that manages the enabling/disabling the selection menu
local UIRemote = RStorage:FindFirstChild("TPBox"):FindFirstChild("TPBoxUI")

-- We get the UI
local UI: Frame = script.Parent:FindFirstChild("UI")

-- We get the camera
local camera: Camera = workspace.CurrentCamera

-- When we get the signal of clicking exit
UIRemote.OnClientEvent:Connect(function(canTouch: boolean, boxPosition: Vector3, _): ()
	
	-- We toggle the UI and camera depending on cantouch
		UI.Visible = canTouch
		
		-- If were enabling the UI
		if canTouch then
			-- We make the camera to obey the script and not the player
			camera.CameraType = Enum.CameraType.Scriptable
			
			-- We set an offset
			local offset = Vector3.new(0, 5, 25) 
			
			-- We make the camera be in the box position + the offset, and we make it look at the box position. This way we get a nice POV
			camera.CFrame = CFrame.new(boxPosition + offset, boxPosition) 
		else
			-- If were disabling the UI we make the camera obey the character's position again
			camera.CameraType = Enum.CameraType.Custom
		end
end)