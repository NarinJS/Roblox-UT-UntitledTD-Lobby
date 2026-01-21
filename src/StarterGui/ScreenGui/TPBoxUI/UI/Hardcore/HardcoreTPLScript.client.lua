-- We get the parent button
local btn: TextButton = script.Parent

-- We get the Replicated storage and it's remotes
local RStorage = game:GetService("ReplicatedStorage")

-- TPRemote is the remote that manages the teleporting to levels
local TPRemote = RStorage:FindFirstChild("TPBox"):FindFirstChild("Teleports")

-- UIRemote is the remote that manages enabling/disabling the "Blocked" UI to access hardcore level.
local UIRemote = RStorage:FindFirstChild("TPBox"):FindFirstChild("TPBoxUI")

-- We get the Blocking text and the background to toggle the image to blocked/unlocked
local bloqtext: ImageLabel = btn:FindFirstChild("Bloq")
local background: ImageLabel = btn:FindFirstChild("Background")

-- **NOTE: HARDCORE IS BLOCKED BY DEFAULT, ITS UNLOCKED EVERY TIME YOU ENTER A NEW SERVER**

--Func to Block/Unblock hardcore
UIRemote.OnClientEvent:Connect(function(_, __, counter: number): ()
	local requiredcounter: number = 77 -- Number that you need to have at least in the UI counter to unlock
	
	-- If the button isnt interactable (so this doesnt trigger more than once) and you have a higher/equal counter than needed, unlock.
	-- The typeof comparation is needed so the compiler shuts up.
	if typeof(counter) == "number" and not btn.Interactable and counter >= requiredcounter then
		unlock()
	end
end)

-- Func to unlock
function unlock(): ()

	-- We make the button interactable
	btn.Interactable = true
	
	-- If the blocking text exists (just in case, shouldnt trigger false)
	if bloqtext then
		-- We make it invisible
		bloqtext.Visible = false
	end
	
	-- If the background exists (just in case, shouldnt trigger false)
	if background then
		-- We toggle the image to the unlocked one.
		background.Image = "rbxassetid://72489966709271"
	end	
end

-- We send the difficulty on click, this one being the name of the parent button
btn.MouseButton1Click:Connect(function(): ()
	-- We make the button not interactable
	btn.Interactable = false
	TPRemote:FireServer(btn.Name:lower())
end)

