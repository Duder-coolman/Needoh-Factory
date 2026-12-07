local RS = game:GetService("ReplicatedStorage")
local httpS = game:GetService("HttpService")
local HatchAction = RS:WaitForChild("HatchFunction")
local PetConfigs = require(RS:WaitForChild("PetConfigs"))
local PetInventoryModule = require(script.Parent:WaitForChild("PetInventoryModule"))
local getInventoryFunc = RS:WaitForChild("GetPlayerInventory")
HatchAction.OnServerInvoke = function(player, EggName, Amount)
	print(player, "requesting", Amount, "pets From", EggName)
	local hatchedPets = {}
	local egg = PetConfigs[EggName]
	if not egg then return nil end
	local cost = egg.Cost * Amount
	local gems = player:WaitForChild("leaderstats"):WaitForChild("Gems").Value
	
	if gems < cost then return nil end
	player.leaderstats.Gems.Value -= cost
	
	for i = 1, Amount do
		local num = math.random(1,100)
		local ChoosenPet = nil
		local CMult = nil
		
		for i = 1, egg.Pets do
			local pet = egg[i]
			if num <= pet.Chance then
				ChoosenPet = pet
				CMult = math.random(pet.MultMin, pet.MultMax)
				break
			end
		end
		
		if ChoosenPet then
			local petData = {
				UniqueID = httpS:GenerateGUID(false),
				Name = ChoosenPet.PetName, 
				CMultiplier = CMult, 
				GMultiplier = ChoosenPet.GemMult,
				Locked = false,
				Equipped = false,
				Image = ChoosenPet.Image
			}
			local success, message = pcall(function()
				PetInventoryModule.AddPetToInv(player, petData)
				print('AddedToInventoy')
			end)
			if not success then print(message) return nil end
			
			
			table.insert(hatchedPets, petData)
		end
	end
	return hatchedPets
end

getInventoryFunc.OnServerInvoke = function(player)
	local PetInventory = PetInventoryModule.GetInventory(player)
	return PetInventory
end