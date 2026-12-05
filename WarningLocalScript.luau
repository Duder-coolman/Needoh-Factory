local ConfirmationGui = script.Parent:WaitForChild("ConfirmationPopup")
local ConfirmExit = ConfirmationGui:WaitForChild("ExitButton")
ConfirmExit.MouseButton1Click:Connect(function()
	ConfirmationGui.Visible = false
end)