local MergeModule = require(game.ServerScriptService:WaitForChild("MergeModule"))
local mergeBtn = script.Parent
plotFolder = mergeBtn.Parent


mergeBtn.Touched:Connect(function(hit)
	local player = game.Players:GetPlayerFromCharacter(hit.Parent)
	local totalDroppers = player:WaitForChild("DroppersOwned")
	local CorrectPlot = tonumber(script.Parent.Parent.Name)
	local PlayerPlot = player:WaitForChild("PlotNumber").Value
	
	if not player or PlayerPlot ~= CorrectPlot then return
	else
		MergeModule.RebuildPlot(plotFolder, totalDroppers.Value)
	end

end)
