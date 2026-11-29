local TS = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")
local PetActions = RS:WaitForChild("PetActions")
local player = game.Players.LocalPlayer
local InventoryFrame = script.Parent
local PetFrame = InventoryFrame:WaitForChild("Pets")
local PotionFrame = InventoryFrame:WaitForChild("Potions")
local ExitBtn = InventoryFrame:WaitForChild("ExitButton")
ExitBtn.MouseButton1Click:Connect(function()
	InventoryFrame.Visible = false	
end)

local PetDispFrame = PetFrame:WaitForChild("ScrollingFrame"):WaitForChild("Background")
local PetSlotsFolder = PetDispFrame:WaitForChild("PetSlots")

for _, slot in pairs(PetSlotsFolder:GetChildren()) do
	if slot:IsA("Frame") then
		for _, btn in pairs(slot:GetChildren()) do
			if btn:IsA("ImageButton") then
				
				--Handels the animations for the buttons inside the pet cards
				local btnSize = btn.Size
				local hoverSize = btnSize + UDim2.new(0.05,0,0.05,0)
				btn.MouseButton1Down:Connect(function()
					local tween = TS:Create(btn, TweenInfo.new(0.1), {Size = btnSize - UDim2.new(0.025,0,0.025,0)}) tween:Play()
				end)
				btn.MouseButton1Up:Connect(function()
					local tween = TS:Create(btn, TweenInfo.new(0.1), {Size = hoverSize}) tween:Play()
				end)
				btn.MouseEnter:Connect(function()
					local tween = TS:Create(btn, TweenInfo.new(0.1), {Size = hoverSize}) tween:Play()
				end)
				btn.MouseLeave:Connect(function()
					local tween = TS:Create(btn, TweenInfo.new(0.1), {Size = btnSize}) tween:Play()
				end)
				
				
				btn.MouseButton1Click:Connect(function()
					local action = btn.Name
					local petId = slot.Name
					PetActions:FireServer(action, petId)
				end)
			end
		end 
	end
end

