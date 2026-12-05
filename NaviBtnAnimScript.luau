local bigframe = script.Parent
local TS = game:GetService("TweenService")
for _, frame in pairs(bigframe:GetChildren()) do
	if not frame:IsA("Frame") then continue end
	local hoverSize = UDim2.new(0.04,0,0.02,0)
	local frameSize = frame.Size
	button = frame:WaitForChild("Button")
	button.MouseEnter:Connect(function()
		local tween = TS:Create(frame, TweenInfo.new(0.15), {Size =  frameSize +hoverSize})
		tween:Play()
	end)
	button.MouseLeave:Connect(function()
		local tween = TS:Create(frame, TweenInfo.new(0.15), {Size = frameSize})
		tween:Play()
	end)
	button.MouseButton1Down:Connect(function()
		local tween = TS:Create(frame, TweenInfo.new(0.15), {Size = frameSize - hoverSize})
		tween:Play()
	end)
	button.MouseButton1Up:Connect(function()
		local tween = TS:Create(frame, TweenInfo.new(0.15), {Size = hoverSize})
	end)
end
