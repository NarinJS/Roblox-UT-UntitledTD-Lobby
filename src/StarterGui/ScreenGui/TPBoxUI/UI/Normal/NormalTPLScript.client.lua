-- We get the button that we're clicking, and the Remote that triggers the TP between places
local btn: TextButton = script.Parent
local RStorage = game:GetService("ReplicatedStorage")
local TPRemote = RStorage:FindFirstChild("TPBox"):FindFirstChild("Teleports")

-- We send the difficulty on click, this one being the name of the parent button
btn.MouseButton1Click:Connect(function(): ()
	-- We make the button not interactable
	btn.Interactable = false
	TPRemote:FireServer(btn.Name:lower())
end)
