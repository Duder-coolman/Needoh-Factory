local PetInventoryModule = {}
local DS = game:GetService("DataStoreService")
local petData = DS:GetDataStore("PetData")
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local getInventoryFunc = RS:WaitForChild("GetPlayerInventory")

local MaxSlot = 100
local playerData = {}

Players.PlayerAdded:Connect(function(player)
	local UserId = tostring(player.UserId)
	local success, data = pcall(function()
		return petData:GetAsync(UserId)
	end)
	if success and data then
		print("Loaded Pet Data")
		
		if not data.MaxSlots then data.MaxSlots = MaxSlot end
		if not data.MaxEquipped then data.MaxEquipped = 2 end
		if not data.EquippedPets then data.EquippedPets = {} end
		if not data.pets then data.pets = {} end
		
		playerData[player] = data
	else
		playerData[player] ={
			pets = {},
			EquippedPets = {},
			MaxSlots = MaxSlot,
			MaxEquipped = 2
		}
	end
end)

Players.PlayerRemoving:Connect(function(player)
	local data = playerData[player]
	if data then
		local UserId = tostring(player.UserId)
		pcall(function()
			petData:SetAsync(UserId, data)
			print("SavedPetData")
		end)
		playerData[player] = nil
	end
end)

game:BindToClose(function()
	for _, player in pairs(Players:GetPlayers()) do
		local data = playerData[player]
		if not data then continue end
		local UserId = tostring(player.UserId)
		pcall(function()
			petData:SetAsync(UserId, data)
			print("Emergency Save")
		end)
	end
end)

function PetInventoryModule.AddPetToInv(player, newPetInfo)
	local data = playerData[player]
	if not data then return false, "not loaded" end
	if #data.pets >= data.MaxSlots then return false, "Inventory full" end
	local petEntry = {
		UniqueID = newPetInfo.UniqueID,
		Name = newPetInfo.Name, 
		CMultiplier = newPetInfo.CMultiplier,
		GMultiplier = newPetInfo.GMultiplier,
		Locked = newPetInfo.Locked,
		Equipped = newPetInfo.Equipped
	}
	table.insert(data.pets, petEntry)
	return true, "success"
end

function PetInventoryModule.GetInventory(player)
	local data = playerData[player]
	if not data then return {} end
	return data
end


getInventoryFunc.OnServerInvoke = function(player)
	return PetInventoryModule.GetInventory(player)
end
return PetInventoryModule