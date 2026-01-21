-- We get the button of the difficulty, and the remote that we send to hide the UI
local btn: TextButton = script.Parent
local RStorage = game:GetService("ReplicatedStorage")
local UIRemote = RStorage:FindFirstChild("TPBox"):FindFirstChild("TPBoxUI")

btn.MouseButton1Click:Connect(function(): () 
	UIRemote:FireServer()
end)