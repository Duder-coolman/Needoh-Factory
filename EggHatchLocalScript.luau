local RS = game:GetService("ReplicatedStorage")
local MPS = game:GetService("MarketplaceService")
local player = game.Players.LocalPlayer
local HatchAction = RS:WaitForChild("HatchFunction")
local GetInvFunc = RS:WaitForChild("GetPlayerInventory")
local PetConfigs = require(RS:WaitForChild("PetConfigs"))

local Hatching = false
local AutoHatching = false

local function OwnsTripleHatch()
	local success, owns = pcall(function()
		return MPS:UserOwnsGamePassAsync(player.UserId, 2100260087)
	end)
	return success and owns
end

local function RequestHatch(eggName, amount)
	if Hatching then return end
	Hatching = true
	print("Plyer Invokes server")

	local success, hatchedPets = pcall(function()
		return HatchAction:InvokeServer(eggName, amount)
	end)
	
	if success and hatchedPets then
		for _, pet in ipairs(hatchedPets) do
			print("Hatched Pet", pet.Name, "Cash Multiplier: ", pet.CMultiplier, "Gem Multipler: ", pet.GMultiplier)
			
		end
	end
	
	Hatching = false
end


local GuiFolder = script.Parent
for _, gui in pairs(GuiFolder:GetChildren()) do 
	if not gui:IsA("BillboardGui") then continue end
	local Buttons = gui:WaitForChild("Holder"):WaitForChild("Buttons")
	local btn1 = Buttons:WaitForChild("1"):WaitForChild("Button")
	local btn3 = Buttons:WaitForChild("3"):WaitForChild("Button")
	local AutoBuy = Buttons:WaitForChild("AutoBuy"):WaitForChild("Button")
	
	btn1.MouseButton1Click:Connect(function()
		RequestHatch(gui.Name, 1)
	end)
	btn3.MouseButton1Click:Connect(function()
		RequestHatch(gui.Name, 3)
	end)
	AutoBuy.MouseButton1Click:Connect(function()
		AutoHatching = not AutoHatching
		while AutoHatching do
			local amount = OwnsTripleHatch() and 3 or 1
			RequestHatch(gui.Name, amount)
			task.wait(1)
		end
	end)
end
local InventoryFrame = script.Parent.Parent:WaitForChild("RightSideGui"):WaitForChild("Inventory"):WaitForChild("Pets"):WaitForChild("ScrollingFrame"):WaitForChild("Background"):WaitForChild("PetSlots")
local PetCard = RS:WaitForChild("PetCard")

local function refreshInventory()
	local inv = GetInvFunc:InvokeServer()
	local pets = inv.pets
	local equipped = inv.EquippedPets
	
	for _, card in pairs(InventoryFrame:GetChildren()) do
		if card:IsA("Frame") then
			card:Destroy()
		end
	end
	
	for _, petData in ipairs(pets) do
		if petData.UniqueID then
			local newPet = PetCard:Clone()
			
			newPet.Name = petData.UniqueID
			newPet.CashMult.Text = string.format("%.1f", (petData.CMultiplier / 100)) .. " x"
			newPet.GemMult.Text = string.format("%.1f", (petData.GMultiplier / 100)) .. " x"
			if petData.Locked then
				newPet.Lock.Image = "rbxassetid://74491966230115"
			else
				newPet.Lock.Image = "rbxassetid://110876533481678"
			end
			if petData.Equipped then
				newPet.ActiveIndicator.Visible = true
			else
				newPet.ActiveIndicator.Visible = false
			end
			local petInfo = PetConfigs.GetPetInfo(petData.Name)
			local petImage = petInfo and petInfo.Image or "rbxassetid://113689420886828"
			newPet.PetImage.Image = petImage
			newPet.Parent = InventoryFrame
		end
	end
end

while true do
	refreshInventory()
	wait(3)
end