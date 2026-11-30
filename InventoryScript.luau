local TS = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")
local PetActions = RS:WaitForChild("PetActions")
local player = game.Players.LocalPlayer
local InventoryFrame = script.Parent
local PetFrame = InventoryFrame:WaitForChild("Pets")
local PotionFrame = InventoryFrame:WaitForChild("Potions")
local ExitBtn = InventoryFrame:WaitForChild("ExitButton")
ExitBtn.MouseButton1Click:Connect(function()
	InventoryFrame.Visible = false	
end)

local PetDispFrame = PetFrame:WaitForChild("ScrollingFrame")
local PetSlotsFolder = PetDispFrame:WaitForChild("PetSlots")

