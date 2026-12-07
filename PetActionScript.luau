local RS = game:GetService("ReplicatedStorage")
local PetAction = RS:WaitForChild("PetActions")
local EB = RS:WaitForChild("EquipBest")
local update = RS:WaitForChild("UpdateInventory")
local PetInventoryModule = require(script.Parent:WaitForChild("PetInventoryModule"))


PetAction.OnServerEvent:Connect(function(player, action, petID)
	print("Player requests pet action " .. action .. " on pet " .. petID)
	if typeof(action) ~= "string" or typeof(petID) ~= "string" then return end
	
	if action == "Delete" then
		local inventory = PetInventoryModule.GetInventory(player)
		if not inventory or not inventory.pets then return end
		
		local index = nil
		local targetdata = nil
		
		for i, pet in ipairs(inventory.pets) do
			if pet.UniqueID == petID then 
				index = i
				targetdata = pet
				break
			end
		end
		
		if not targetdata then warn("pet does not exist") return end
		if targetdata.Locked then warn("pet is locked") return end
		if targetdata.Equipped then warn("pet is equipped")return end
		
		table.remove(inventory.pets, index)
		update:FireClient(player)
	elseif action == "Equip" then
		print("equip action fired")
		
		
	elseif action == "Unequip" then 
		print("Unequip action fired")
		
		
	elseif action == "Lock" then 
		print("Lock action fired")
		
		
	end
end)

EB.OnServerInvoke = function(player, maxslots)
	print("EB Invoked")
	local inventory = PetInventoryModule.GetInventory(player)
	local pets = inventory.pets or {}
	if #pets == 0 then return {} end
	table.sort(pets, function(a,b)
		return a.CMultiplier > b.CMultiplier
	end)
	
	
	inventory.EquippedPets = {}
	for i, pet in ipairs(pets) do
		pet.Equipped = false
	end
	
	
	local equippedPets = {}
	local limit = maxslots or 2
	
	
	for i = 1, #pets do
		local pet = pets[i]
		if i <= maxslots then
			pet.Equipped = true
			table.insert(inventory.EquippedPets, pet.UniqueID)
			table.insert(equippedPets, pet)
		else
			break
		end
	end
	
	return equippedPets
end