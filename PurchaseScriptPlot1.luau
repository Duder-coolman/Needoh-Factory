local MergeModule = require(game.ServerScriptService:WaitForChild("MergeModule"))
local StartupModule = require(game.ServerScriptService:WaitForChild("StartupModule"))
local replicatedStorage = game:GetService("ReplicatedStorage")
local Purchase1Btn = script.Parent:WaitForChild("Purchase1Btn")
local Purchase5Btn = script.Parent:WaitForChild("Purchase5Btn")
local Purchase25Btn = script.Parent:WaitForChild("Purchase25Btn")
local Purchase100Btn = script.Parent:WaitForChild("Purchase100Btn")
local Purchase0Btn = script.Parent:WaitForChild("0Btn")
local Btn1Bill = Purchase1Btn:WaitForChild("Btn1Billboard"):WaitForChild("Btn1Price")
local Btn5Bill = Purchase5Btn:WaitForChild("Btn5Billboard"):WaitForChild("Btn5Price")
local Btn25Bill = Purchase25Btn:WaitForChild("Btn25Billboard"):WaitForChild("Btn25Price")
local Btn100Bill = Purchase100Btn:WaitForChild("Btn100Billboard"):WaitForChild("Btn100Price")
local Players = game:GetService("Players")

local function SpawnTier(plotfolder)
	local plr = nil
	for _, player in ipairs(Players:GetPlayers()) do
		local plotNumValue = player:FindFirstChild("PlotNumber").Value
		if tostring(plotNumValue) == plotfolder.Name or plotNumValue == tonumber(plotfolder.Name) then
			plr = player
			break
		end
	end
	
	local Upgrades = plr:WaitForChild("Upgrades")
	local TierNum = Upgrades:WaitForChild("TierUpgrade")
	
	local rowsFolder = plotfolder:FindFirstChild("Rows")
	if not rowsFolder then return end
	
	
	
	for r = 1, 10 do 
		local row = rowsFolder:FindFirstChild(string.format("%02d", r))
		if row and row:FindFirstChild("Slots") then
			for s = 1, 10 do 
				local slot = row.Slots:FindFirstChild(string.format("%02d", s))

				if slot and #slot:GetChildren() == 0 and not slot:GetAttribute("Claimed") then
					slot:SetAttribute("Claimed", true)
					local Tier = replicatedStorage:WaitForChild("Droppers"):FindFirstChild(string.format("%02d", TierNum.Value))
					if not Tier then 
						slot:SetAttribute("Claimed", nil)
						return false
					end
					
					local newNeedoh = Tier:Clone()
					local targetCFrame = slot.CFrame * CFrame.Angles(0, math.rad(180), 0) * CFrame.new(0, 1,2)

					if newNeedoh:IsA("Model") then
						newNeedoh:PivotTo(targetCFrame)
					else
						newNeedoh.CFrame = targetCFrame
					end

					newNeedoh.Parent = slot
					slot:SetAttribute("Claimed", nil)
					return true
				end
			end
			task.wait()
		end
	end
	return false 

end


local BasePrice = 10
local PriceIncrement = 1.4



local function calculatePurchase(amountToBuy, droppersOwned)
	local totalCost = (amountToBuy * BasePrice) + PriceIncrement * (amountToBuy * droppersOwned + (amountToBuy * (amountToBuy - 1)) / 2)
	local newLastPrice = BasePrice + ((droppersOwned + amountToBuy) * PriceIncrement)

	return math.floor(totalCost), math.floor(newLastPrice)
end



local function setupButton(button, amount)
	local debounce = true
	button.Touched:Connect(function(hit)
		local player = game.Players:GetPlayerFromCharacter(hit.Parent)
		if player and debounce then
			
			local Coinstat = player.leaderstats.Coins
			local Goostat = player.leaderstats.Goo
			local PlotNum = player.PlotNumber
			local DroppersOwned = player:WaitForChild("DroppersOwned")
			local LastPrice = player:WaitForChild("DropperPrice")
			local tier = player.Upgrades.TierUpgrade.Value

			local Cost, NewLastPrice = calculatePurchase(amount, DroppersOwned.Value)


			if PlotNum.Value == tonumber(button.Parent.Parent.Name) and Coinstat.Value >= Cost then
				debounce = false

				print(player.Name, "bought", (tier * amount), "For $" .. StartupModule.formatNumber(Cost))

				Coinstat.Value -= Cost
				Goostat.Value -= 0
				DroppersOwned.Value += (amount * tier)
				local plotFolder = workspace.Map.Plots:FindFirstChild(tostring(PlotNum.Value))

			
				LastPrice.Value = NewLastPrice

				button.BrickColor = BrickColor.new("Really red")

				--updates buton display
				StartupModule.UpdatePurchaseBtnDisp(PlotNum.Value, DroppersOwned.Value)

				task.wait(0.2)
				if plotFolder then
					if amount >= 100 then
						MergeModule.RebuildPlot(plotFolder, DroppersOwned.Value)
					else
						for i = 1, amount do
							local placed = SpawnTier(plotFolder)

							if not placed then

								MergeModule.RebuildPlot(plotFolder, DroppersOwned.Value)
								break
							end
						end
					end
				end
				button.Color = Color3.fromHex("#68d94e")
				debounce = true
			end


		end
	end)
	
end

local Players = game:GetService("Players")

Players.PlayerAdded:Connect(function(player)
	wait(2)
	local plrplot = player:WaitForChild("PlotNumber")
	local plrDroppers = player:WaitForChild("DroppersOwned")
	if tostring(plrplot.Value) == script.Parent.Parent.Name or plrplot.Value == tonumber(script.Parent.Parent.Name) then
		StartupModule.UpdatePurchaseBtnDisp(plrplot.Value, plrDroppers.Value)
	end
end)


setupButton(Purchase1Btn, 1)
setupButton(Purchase5Btn, 5)
setupButton(Purchase25Btn, 25)
setupButton(Purchase100Btn, 100)
