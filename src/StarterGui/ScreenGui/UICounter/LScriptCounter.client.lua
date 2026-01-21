-- We call the replicatedStorage
local RStore = game:GetService("ReplicatedStorage")

-- We declare the remote that manages the UI counter
local Remote = RStore:FindFirstChild("UICounter"):FindFirstChild("RemoteCounter")

-- We declare the button (btn abreviation)
local btn: TextButton = script.Parent:FindFirstChild("UITESTBTN")

-- Declare the label
local text: TextLabel = script.Parent:FindFirstChild("UITESTTXT")

-- When recieving the remote
Remote.OnClientEvent:Connect(function(num: number) : ()
	
	-- Update label
	text.Text = "Click \"UI TEST\" so this number gets bigger -> " .. tostring(num)
	
	-- Reactivate button and let it take its color again
	btn.Active = true
	btn.AutoButtonColor = true
end)

-- When the mouse clicks executes the function that sends the Remote
btn.MouseButton1Click:Connect(function(): ()
	
	
	-- Also it unactivates the button (client sided antispam), and it makes the color not change, its visually good to toggle that.
	btn.Active = false
	btn.AutoButtonColor = false
	
	-- We send the remote to the server
	Remote:FireServer()
end)
