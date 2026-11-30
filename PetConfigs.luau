local PetConfigs = {
	["BasicEgg"] = {
		["Cost"] = 100,
		["Pets"] = 4,
		[1] = {
			["PetName"] = "Cat",
			["Chance"] = 50,
			["MultMax"] = 115,
			["MultMin"] = 110,
			["GemMult"] = 100,
			["Image"] = "rbxassetid://102778395237151",
			["Border"] = {45, 182, 21}
		},
		[2] = {
			["PetName"] = "Dog",
			["Chance"] = 80,
			["MultMax"] = 125,
			["MultMin"] = 115, 
			["GemMult"] = 100,
			["Image"] = "rbxassetid://130573390576764",
			["Border"] = {79, 147, 241}

		},
		[3] = {
			["PetName"] = "Bunny",
			["Chance"] = 95,
			["MultMax"] = 140,
			["MultMin"] = 125,	
			["GemMult"] = 110,
			["Image"] = "rbxassetid://109400398280208",
			["Border"] = {132, 15, 182}
		},
		[4] = {
			["PetName"] = "Fox",
			["Chance"] = 100,
			["MultMax"] = 155,
			["MultMin"] = 140,	
			["GemMult"] = 120,
			["Image"] = "rbxassetid://89823660460996",
			["Border"] = {241, 149, 36}
		},
		
	},
	["FarmEgg"] = {
		["Cost"] = 250,
		["Pets"] = 4,
		[1] = {
			["PetName"] = "Chicken",
			["Chance"] = 60,
			["MultMax"] = 130,
			["MultMin"] = 120,	
			["GemMult"] = 100,
			["Image"] = "rbxassetid://102778395237151", -- change to actual Image
			["Border"] = {45, 182, 21}
		},
		[2] = {
			["PetName"] = "Pig",
			["Chance"] = 81,
			["MultMax"] = 140,
			["MultMin"] = 130,
			["GemMult"] = 100,
			["Image"] = "rbxassetid://102778395237151", -- change to actual Image
			["Border"] = {79, 147, 241}
		},
		[3] = {
			["PetName"] = "Cow",
			["Chance"] = 96,
			["MultMax"] = 160,
			["MultMin"] = 150,	
			["GemMult"] = 130,
			["Image"] = "rbxassetid://102778395237151", -- change to actual Image
			["Border"] = {132, 15, 182}
		},
		[4] = {
			["PetName"] = "Sheep",
			["Chance"] = 100,
			["MultMax"] = 170,
			["MultMin"] = 160,	
			["GemMult"] = 140,
			["Image"] = "rbxassetid://102778395237151", -- change to actual Image
			["Border"] = {241, 149, 36}
		},
	},
	["ForestEgg"] = {
		["Cost"] = 500,	
		["Pets"] = 4,
		[1] = {
			["PetName"] = "Bear",
			["Chance"] = 57,
			["MultMax"] = 165,
			["MultMin"] = 155,	
			["GemMult"] = 100,
			["Image"] = "rbxassetid://102778395237151", -- change to actual Image
			["Border"] = {45, 182, 21}
		},
		[2] = {
			["PetName"] = "Frog",
			["Chance"] = 85,
			["MultMax"] = 175,
			["MultMin"] = 165,	
			["GemMult"] = 100,
			["Image"] = "rbxassetid://102778395237151", -- change to actual Image
			["Border"] = {79, 147, 241}
		},
		[3] = {
			["PetName"] = "Bat",
			["Chance"] = 97,
			["MultMax"] = 185,
			["MultMin"] = 175,	
			["GemMult"] = 150,
			["Image"] = "rbxassetid://102778395237151", -- change to actual Image
			["Border"] = {132, 15, 182}
		},
		[4] = {
			["PetName"] = "Mushy",
			["Chance"] = 100,
			["MultMax"] = 200,
			["MultMin"] = 185,	
			["GemMult"] = 170,
			["Image"] = "rbxassetid://102778395237151", -- change to actual Image
			["Border"] = {241, 149, 36}
		},
	},
	["SnowEgg"] = {
		["Cost"] = 1000,
		["Pets"] = 4,
		[1] = {
			["PetName"] = "Polar Bear",
			["Chance"] = 55,
			["MultMax"] = 180,
			["MultMin"] = 175,
			["GemMult"] = 100,
			["Image"] = "rbxassetid://102778395237151", -- change to actual Image
			["Border"] = {45, 182, 21}
		},
		[2] = {
			["PetName"] = "Snow Fox",
			["Chance"] = 80,
			["MultMax"] = 190,
			["MultMin"] = 180,	
			["GemMult"] = 100,
			["Image"] = "rbxassetid://102778395237151", -- change to actual Image
			["Border"] = {79, 147, 241}
		},
		[3] = {
			["PetName"] = "Penguin",
			["Chance"] = 98,
			["MultMax"] = 200,
			["MultMin"] = 190,
			["GemMult"] = 180,
			["Image"] = "rbxassetid://102778395237151", -- change to actual Image
			["Border"] = {132, 15, 182}
		},
		[4] = {
			["PetName"] = "Walrus",
			["Chance"] = 100,
			["MultMax"] = 250,
			["MultMin"] = 200,
			["GemMult"] = 200,
			["Image"] = "rbxassetid://102778395237151", -- change to actual Image
			["Border"] = {241, 149, 36}
		},
	}
}

function PetConfigs.GetPetInfo(petName)
	for eggName, eggData in pairs(PetConfigs) do
		if type(eggData) == "table" then
			for i = 1, eggData.Pets or 0 do
				local petInfo = eggData[i]
				if petInfo and petInfo.PetName == petName then
					return petInfo
				end
			end
		end
	end
end


return PetConfigs
