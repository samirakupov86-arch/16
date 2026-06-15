-- ULTRA HUB | ESP + HITBOX (COLOR INSTEAD OF TRANSPARENCY) | DELTA
local player = game.Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "UltraHub"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- Кнопка ESP
local btnEsp = Instance.new("TextButton")
btnEsp.Size = UDim2.new(0, 140, 0, 50)
btnEsp.Position = UDim2.new(0.05, 0, 0.85, 0)
btnEsp.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
btnEsp.BorderSizePixel = 0
btnEsp.Text = "ESP: OFF"
btnEsp.TextColor3 = Color3.new(1, 1, 1)
btnEsp.TextSize = 16
btnEsp.Font = Enum.Font.SourceSansBold
btnEsp.Parent = gui

-- Кнопка HITBOX
local btnHitbox = Instance.new("TextButton")
btnHitbox.Size = UDim2.new(0, 140, 0, 50)
btnHitbox.Position = UDim2.new(0.55, 0, 0.85, 0)
btnHitbox.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
btnHitbox.BorderSizePixel = 0
btnHitbox.Text = "HITBOX: OFF"
btnHitbox.TextColor3 = Color3.new(1, 1, 1)
btnHitbox.TextSize = 16
btnHitbox.Font = Enum.Font.SourceSansBold
btnHitbox.Parent = gui

-- ===== ЛОГИКА =====
local espOn = false
local hitboxOn = false
local espConn = nil
local hitboxLoop = nil
local espBoxes = {}
local origData = {} -- [player][part] = {Size, Color}

-- ESP
btnEsp.Activated:Connect(function()
    espOn = not espOn
    if espOn then
        btnEsp.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
        btnEsp.Text = "ESP: ON"
        if espConn then espConn:Disconnect() end
        espConn = game:GetService("RunService").RenderStepped:Connect(function()
            for _, p in pairs(game.Players:GetPlayers()) do
                if p ~= player then
                    local c = p.Character
                    if c and c.Parent then
                        local rp = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("UpperTorso")
                        if rp and not espBoxes[p] then
                            local box = Instance.new("BoxHandleAdornment")
                            box.Size = Vector3.new(3, 4.5, 2)
                            box.Color3 = Color3.fromRGB(255, 0, 0)
                            box.Transparency = 0.35
                            box.AlwaysOnTop = true
                            box.Adornee = rp
                            box.Parent = gui
                            espBoxes[p] = box
                        end
                    end
                end
            end
        end)
    else
        btnEsp.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        btnEsp.Text = "ESP: OFF"
        if espConn then espConn:Disconnect() end
        for _, box in pairs(espBoxes) do pcall(function() box:Destroy() end) end
        espBoxes = {}
    end
end)

-- HITBOX (увеличивает головы и красит в красный)
btnHitbox.Activated:Connect(function()
    hitboxOn = not hitboxOn
    if hitboxOn then
        btnHitbox.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
        btnHitbox.Text = "HITBOX: ON"
        if hitboxLoop then hitboxLoop:Disconnect() end
        hitboxLoop = game:GetService("RunService").Heartbeat:Connect(function()
            for _, p in pairs(game.Players:GetPlayers()) do
                if p ~= player then
                    local c = p.Character
                    if c and c.Parent then
                        if not origData[p] then origData[p] = {} end
                        for _, part in pairs(c:GetChildren()) do
                            if part:IsA("BasePart") and part.Name:lower():find("head") then
                                if not origData[p][part] then
                                    origData[p][part] = {
                                        Size = part.Size,
                                        Color = part.Color
                                    }
                                end
                                pcall(function()
                                    part.Size = origData[p][part].Size * Vector3.new(4, 4, 4)
                                    part.Color = Color3.fromRGB(255, 0, 0) -- красный
                                    part.Transparency = 0.4 -- попробуем, вдруг сработает
                                end)
                            end
                        end
                    end
                end
            end
        end)
    else
        btnHitbox.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        btnHitbox.Text = "HITBOX: OFF"
        if hitboxLoop then hitboxLoop:Disconnect() end
        -- восстанавливаем оригинальные размеры и цвета
        for p, parts in pairs(origData) do
            local c = p.Character
            if c and c.Parent then
                for part, data in pairs(parts) do
                    pcall(function()
                        part.Size = data.Size
                        part.Color = data.Color
                        part.Transparency = 0 -- убираем прозрачность
                    end)
                end
            end
        end
        origData = {}
    end
end)

-- Респавн
player.CharacterAdded:Connect(function()
    task.wait(0.5)
    if espOn then
        if espConn then espConn:Disconnect() end
        espConn = game:GetService("RunService").RenderStepped:Connect(function()
            for _, p in pairs(game.Players:GetPlayers()) do
                if p ~= player then
                    local c = p.Character
                    if c and c.Parent then
                        local rp = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("UpperTorso")
                        if rp and not espBoxes[p] then
                            local box = Instance.new("BoxHandleAdornment")
                            box.Size = Vector3.new(3, 4.5, 2)
                            box.Color3 = Color3.fromRGB(255, 0, 0)
                            box.Transparency = 0.35
                            box.AlwaysOnTop = true
                            box.Adornee = rp
                            box.Parent = gui
                            espBoxes[p] = box
                        end
                    end
                end
            end
        end)
    end
    if hitboxOn then
        if hitboxLoop then hitboxLoop:Disconnect() end
        origData = {}
        hitboxLoop = game:GetService("RunService").Heartbeat:Connect(function()
            for _, p in pairs(game.Players:GetPlayers()) do
                if p ~= player then
                    local c = p.Character
                    if c and c.Parent then
                        if not origData[p] then origData[p] = {} end
                        for _, part in pairs(c:GetChildren()) do
                            if part:IsA("BasePart") and part.Name:lower():find("head") then
                                if not origData[p][part] then
                                    origData[p][part] = {
                                        Size = part.Size,
                                        Color = part.Color
                                    }
                                end
                                pcall(function()
                                    part.Size = origData[p][part].Size * Vector3.new(4, 4, 4)
                                    part.Color = Color3.fromRGB(255, 0, 0)
                                    part.Transparency = 0.4
                                end)
                            end
                        end
                    end
                end
            end
        end)
    end
end)

print("ESP + COLORED HEAD HITBOX LOADED")
