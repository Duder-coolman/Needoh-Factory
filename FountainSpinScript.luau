local RunS = game:GetService("RunService")
local Fountain = game.Workspace:WaitForChild("Map"):WaitForChild("Deco"):WaitForChild("Fountain")
local statue = Fountain:WaitForChild("Statue")
local SpinSpeed = 30
local statueY = statue:GetPivot().Position.Y
local BU = true
RunS.Heartbeat:Connect(function(dt)
	statue:PivotTo(statue:GetPivot() * CFrame.Angles(0, math.rad(SpinSpeed * dt), 0))
	local currentY = statue:GetPivot().Position.Y
	if BU then 
		statue:PivotTo(statue:GetPivot() * CFrame.new(0, 0.01,0))
		if currentY >= statueY + 1 then 
			BU = false
		end
	elseif not BU then
		statue:PivotTo(statue:GetPivot() * CFrame.new(0, -0.01, 0))
		if currentY <= statueY - 0.5 then
			BU = true
		end
	end		
end)
