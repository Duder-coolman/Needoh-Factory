local player = game.Players.LocalPlayer
local TS = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")
local PetActions = RS:WaitForChild("PetActions")
local player = game.Players.LocalPlayer
local InventoryFrame = script.Parent
local PetFrame = InventoryFrame:WaitForChild("Pets")
local PotionFrame = InventoryFrame:WaitForChild("Potions")
local ExitBtn = InventoryFrame:WaitForChild("ExitButton")
local PetSlotsFolder = PetFrame:WaitForChild("ScrollingFrame"):WaitForChild("PetSlots")
local PCBE = RS:WaitForChild("PetControlBar")
local EB = RS:WaitForChild("EquipBest")
local GPIF = RS:WaitForChild("GetPlayerInventory")
local RFI = RS:WaitForChild("RefreshInventory")


ExitBtn.MouseButton1Click:Connect(function()
	InventoryFrame.Visible = false	
end)

player:SetAttribute("MaxSlots", 100)
player:SetAttribute("MaxEquipped", 2)

--control bar for pet inventory
local PetControlFrame = InventoryFrame:WaitForChild("Pets"):WaitForChild("ControlFrame")
local InventorySpace = PetControlFrame:WaitForChild("InventorySpaceFrame"):WaitForChild("Amount")
local PetsActive = PetControlFrame:WaitForChild("PetsActiveFrame"):WaitForChild("Amount")
local EquipBestBtn = PetControlFrame:WaitForChild("EquipBestButton")
wait(1)

PCBE.Event:Connect(function()
	print("eventFired")
	local inventorydata = GPIF:InvokeServer()
	print(inventorydata)
	local MaxInventory = inventorydata.MaxSlots
	local MaxEquipped = inventorydata.MaxEquipped

	local pets = #inventorydata.pets or 0
	local equipped = #inventorydata.EquippedPets or 0

	InventorySpace.Text = pets.."/"..MaxInventory
	PetsActive.Text = equipped.."/"..MaxEquipped
end)

local EQBdebounce = false
EquipBestBtn.MouseButton1Click:Connect(function()
	if EQBdebounce then return end
	EQBdebounce = true
	local inventorydata = GPIF:InvokeServer()
	local MaxInventory = inventorydata.MaxSlots
	local MaxEquipped = inventorydata.MaxEquipped
	
	local equippedPetsdata = EB:InvokeServer(MaxEquipped)
	print(equippedPetsdata)
	if not equippedPetsdata then return end
	
	for _, petCard in ipairs(PetSlotsFolder:GetChildren()) do
		if petCard:IsA("Frame") then
			petCard:WaitForChild("ActiveIndicator").Visible = false
		end
	end
	
	for i, pet in ipairs(equippedPetsdata) do
		local petCard = PetSlotsFolder:FindFirstChild(pet.UniqueID)
		if petCard then
			petCard:WaitForChild("ActiveIndicator").Visible = true
		end
	end
	
	RFI:Fire()
	wait(1)
	EQBdebounce = false
end)




local PetDispFrame = PetFrame:WaitForChild("ScrollingFrame")
local PetSlotsFolder = PetDispFrame:WaitForChild("PetSlots")

