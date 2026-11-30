local RS = game:GetService("ReplicatedStorage")
local MPS = game:GetService("MarketplaceService")
local player = game.Players.LocalPlayer
local HatchAction = RS:WaitForChild("HatchFunction")
local GetInvFunc = RS:WaitForChild("GetPlayerInventory")
local PetConfigs = require(RS:WaitForChild("PetConfigs"))

local Hatching = false
local AutoHatching = false

local Inv = script.Parent.Parent:WaitForChild("RightSideGui"):WaitForChild("Inventory")
local InventoryFrame = Inv:WaitForChild("Pets"):WaitForChild("ScrollingFrame"):WaitForChild("PetSlots")
local PetCard = RS:WaitForChild("PetCard")
local InvPadding = RS:WaitForChild("Padding")
local refreshing  = false
local function refreshInventory()
	if refreshing then return end
	refreshing = true
	local inv = GetInvFunc:InvokeServer()
	local pets = inv.pets
	local equipped = inv.EquippedPets

	table.sort(pets, function(a, b)
		return a.CMultiplier > b.CMultiplier
	end)

	local existing = {}
	for _, card in pairs(InventoryFrame:GetChildren()) do
		if card:IsA("Frame") then
			card:Destroy()
		end
	end

	for _, petData in ipairs(pets) do
		if petData.UniqueID then
			local newPet = PetCard:Clone()
			newPet.Parent = InventoryFrame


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
			local petBorder = petInfo and petInfo.Border or "0,0,0"
			newPet.Border.Color = Color3.fromRGB(petBorder[1], petBorder[2], petBorder[3])
		end
	end
	for _, pads in pairs(InventoryFrame:GetChildren()) do
		if pads:IsA("TextLabel") then
			pads:Destroy()
		end
	end
	for i = 1, 5 do

		local invpad = InvPadding:Clone()
		invpad.Parent = InventoryFrame
	end
	print("refreshed inv")
	wait(5)
	refreshing = false
end

Inv.Parent:WaitForChild("HolderFrame"):WaitForChild("Inventory").MouseButton1Click:Connect(function()
	refreshInventory()
end)
Inv:WaitForChild("Holder"):WaitForChild("PetsButton").MouseButton1Click:Connect(function()
	refreshInventory()
end)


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
	wait(3)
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
		task.wait(1)
		refreshInventory()
	end)
	btn3.MouseButton1Click:Connect(function()
		RequestHatch(gui.Name, 3)
		task.wait(1)
		refreshInventory()
	end)
	AutoBuy.MouseButton1Click:Connect(function()
		AutoHatching = not AutoHatching
		while AutoHatching do
			local amount = OwnsTripleHatch() and 3 or 1
			RequestHatch(gui.Name, amount)
			task.wait(1)
			refreshInventory()
			task.wait(2.5)
		end
	end)
end


refreshInventory()