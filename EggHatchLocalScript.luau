local RS = game:GetService("ReplicatedStorage")
local MPS = game:GetService("MarketplaceService")
local player = game.Players.LocalPlayer
local HatchAction = RS:WaitForChild("HatchFunction")
local GetInvFunc = RS:WaitForChild("GetPlayerInventory")
local PetAction = RS:WaitForChild("PetActions")
local update = RS:WaitForChild("UpdateInventory")
local PetConfigs = require(RS:WaitForChild("PetConfigs"))

local WarningGui = script.Parent.Parent:WaitForChild("WarningGui")
local ConfirmationGui = WarningGui:WaitForChild("ConfirmationPopup")
local ConfirmNo = ConfirmationGui:WaitForChild("No")
local ConfirmYes = ConfirmationGui:WaitForChild("Yes")
local ConfirmMainText = ConfirmationGui:WaitForChild("MainText")
local ConfirmSubText = ConfirmationGui:WaitForChild("SubText")

local Hatching = false
local AutoHatching = false

local Inv = script.Parent.Parent:WaitForChild("RightSideGui"):WaitForChild("Inventory")
local InventoryFrame = Inv:WaitForChild("Pets"):WaitForChild("ScrollingFrame"):WaitForChild("PetSlots")
local PetCard = RS:WaitForChild("PetCard")
local InvPadding = RS:WaitForChild("Padding")
local refreshing  = false

-- Pet actions
local deletepetid = nil

ConfirmNo.MouseButton1Click:Connect(function()
	if deletepetid then 
		deletepetid = nil
	end
	ConfirmationGui.Visible = false
end)
ConfirmYes.MouseButton1Click:Connect(function()
	if deletepetid then
		print("Confirmed deletion request for pet:", deletepetid)
		PetAction:FireServer("Delete", deletepetid)
		deletepetid = nil
	end
	ConfirmationGui.Visible = false
end)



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
			newPet.Parent = InventoryFrame
			
			
			local delete = newPet:FindFirstChild("Delete")
			local equip = newPet:FindFirstChild("PetImage")
			local lock = newPet:FindFirstChild("Lock")
			local UUID = newPet.Name
			local lockedvalue = newPet:FindFirstChild("Locked")

			-- Deal with delete
			delete.MouseButton1Click:Connect(function()
				deletepetid = petData.UniqueID
				ConfirmMainText.Text = "Are you sure you want to delete " ..  petData.Name .. "? "
				ConfirmSubText.Text = "This is not reversable!"
				ConfirmationGui.Visible = true
			end)

			--Deal with equip
			equip.MouseButton1Click:Connect(function()
				
			end)
			
			-- Deal with lock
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
	wait(0.3)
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
	print("Player Invokes server")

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

--update from the server
update.OnClientEvent:Connect(function()
	refreshInventory()
	print("successfully refreshed after action")
end)


refreshInventory()