local player = game.Players.LocalPlayer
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
	local success, inv = pcall(function()
		return GetInvFunc:InvokeServer()
	end)
	if not success or typeof(inv) ~= "table" or typeof(inv.pets) ~= "table" then
		warn("invalid invenroty from server")
		refreshing = false
		return
	end
	local pets = inv.pets or {}
	local equipped = inv.EquippedPets or {}
	
	table.sort(pets, function(a, b)
		if a.Equipped and not b.Equipped then return true end
		if not a.Equipped and b.Equipped then return false end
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
			local petBorder = petInfo and petInfo.Border or {0,0,0}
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
			lock.MouseButton1Click:Connect(function()
				
			end)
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
	

	local PCBE = RS:WaitForChild("PetControlBar")
	PCBE:Fire()
	
	
	
	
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


--Variables for hatching animation
local StarterGui = script.Parent.Parent
local HatchGui = StarterGui:WaitForChild("EggOpeningScreen")
local RightSide = StarterGui:WaitForChild("RightSideGui")
local LeftSide = StarterGui:WaitForChild("LeftSideGUI")
local AutoHatchFrame = HatchGui:WaitForChild("AutoHatchFrame")
local AutoHatchButton = AutoHatchFrame:WaitForChild("AutoHatchValue")
local EggFrame = HatchGui:WaitForChild("EggFrame")
local ImageHolder = HatchGui:WaitForChild("ImageHolder")

local function DisplayHatchingAnimation(eggName, HatchedPets, amount)
	for _, frame in pairs(RightSide:GetChildren()) do
		if frame:IsA("Frame") then
			frame.Visible = false
		end
	end
	for _, frame in pairs(LeftSide:GetChildren()) do
		if frame:IsA("Frame") then 
			frame.Visible = false
		end
	end
	
	local egg = PetConfigs[eggName]
	local eggImage = egg.Image
	
	HatchGui.Enabled = true

	for i = 1, amount do
		task.spawn(function()
			local frame = ImageHolder:WaitForChild(i)
			local image = frame:WaitForChild("Image")
			local name = frame:WaitForChild("Name")
			image.Image = eggImage
			frame.Parent = EggFrame
			task.wait(0.3)
			image.Rotation = -20
			task.wait(0.3) 
			image.Rotation = 20
			task.wait(0.2)
			image.Rotation = -20
			task.wait(0.2)
			image.Rotation = 20
			task.wait(0.15)
			image.Rotation = -10
			task.wait(0.15)
			image.Rotation = 0
			local OrgiSize = image.Size
			for i = 1,15 do
				image.Size = image.Size + UDim2.new(0.01,0,0.01,0)
				wait(0.01)
			end
			local pet = HatchedPets[i]
			local petImage = pet.Image
			local petName = pet.Name
			name.Text = petName
			name.Visible = true
			
			image.Image = petImage
			image.Size = OrgiSize - UDim2.new(0.1,0,0.1,0)
			
		end)
	end
	

	task.wait(3.1)
	for i = 1, amount do
		local frame = EggFrame:WaitForChild(i)
		frame.Parent = ImageHolder
		local image = frame:WaitForChild("Image")
		image.Size = UDim2.new(1,0,1,0)
		image.Rotation = 0
		local name = frame:WaitForChild("Name")
		name.Visible = false
	end
	
	--reset gui
	HatchGui.Enabled = false

	for _, frame in pairs(RightSide:GetChildren()) do
		if frame:IsA("Frame") and frame.Name == "HolderFrame" then
			frame.Visible = true
		end
	end
	for _, frame in pairs(LeftSide:GetChildren()) do
		if frame:IsA("Frame") and frame.Name == "HolderFrame" then
			frame.Visible = true
		end
	end
end

AutoHatchButton.MouseButton1Click:Connect(function()
	AutoHatching = not AutoHatching
	if AutoHatching then 
		AutoHatchButton.BackgroundColor3 = Color3.fromRGB(81, 236, 54)
		AutoHatchButton.Text = "True"
	else
		AutoHatchButton.BackgroundColor3 = Color3.fromRGB(255, 69, 72)
		AutoHatchButton.Text = "False"
	end

end)

local function DisplayAutoHatchingAnimation(eggName, HatchedPets, amount)
	for _, frame in pairs(RightSide:GetChildren()) do
		if frame:IsA("Frame") then
			frame.Visible = false
		end
	end
	for _, frame in pairs(LeftSide:GetChildren()) do
		if frame:IsA("Frame") then 
			frame.Visible = false
		end
	end

	local egg = PetConfigs[eggName]
	local eggImage = egg.Image

	HatchGui.Enabled = true
	AutoHatchFrame.Visible = true
	AutoHatchButton.Text = "True"
	AutoHatchButton.BackgroundColor3 = Color3.fromRGB(81, 236, 54)
	
	

	for i = 1, amount do
		task.spawn(function()
			local frame = ImageHolder:WaitForChild(i)
			local image = frame:WaitForChild("Image")
			local name = frame:WaitForChild("Name")
			image.Image = eggImage
			frame.Parent = EggFrame
			task.wait(0.3)
			image.Rotation = -20
			task.wait(0.3) 
			image.Rotation = 20
			task.wait(0.2)
			image.Rotation = -20
			task.wait(0.2)
			image.Rotation = 20
			task.wait(0.15)
			image.Rotation = -10
			task.wait(0.15)
			image.Rotation = 0
			local OrgiSize = image.Size
			for i = 1,15 do
				image.Size = image.Size + UDim2.new(0.01,0,0.01,0)
				wait(0.01)
			end
			local pet = HatchedPets[i]
			local petImage = pet.Image
			local petName = pet.Name
			name.Text = petName
			name.Visible = true
			image.Image = petImage
			image.Size = OrgiSize - UDim2.new(0.1,0,0.1,0)

		end)
	end


	task.wait(3.1)
	for i = 1, amount do
		local frame = EggFrame:WaitForChild(i)
		frame.Parent = ImageHolder
		local image = frame:WaitForChild("Image")
		image.Size = UDim2.new(1,0,1,0)
		image.Rotation = 0
		local name = frame:WaitForChild("Name")
		name.Visible = false
	end
	
	if not AutoHatching then
		HatchGui.Enabled = false
		AutoHatchFrame.Visible = false

		for _, frame in pairs(RightSide:GetChildren()) do
			if frame:IsA("Frame") and frame.Name == "HolderFrame" then
				frame.Visible = true
			end
		end
		for _, frame in pairs(LeftSide:GetChildren()) do
			if frame:IsA("Frame") and frame.Name == "HolderFrame" then
				frame.Visible = true
			end
		end
	end
	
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
		
		if not AutoHatching then
			DisplayHatchingAnimation(eggName, hatchedPets, amount)
			task.wait(0.1)
		else
			DisplayAutoHatchingAnimation(eggName, hatchedPets, amount)
		end
		
		
		
		refreshInventory()
		print("Refreshed after hacth")
		Hatching = false
	else
		task.wait(1)
		Hatching = false
		AutoHatching = false
		print("Hatch failed")
	end
	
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
	end)
	btn3.MouseButton1Click:Connect(function()
		RequestHatch(gui.Name, 3)
		task.wait(1)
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

--update from the server
update.OnClientEvent:Connect(function()
	refreshInventory()
	print("successfully refreshed after action")
end)
local ri = RS:WaitForChild("RefreshInventory")
ri.Event:Connect(function()
	refreshInventory()
end)
refreshInventory()