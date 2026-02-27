-- [[ ตัวแปรและฟังก์ชันระบบหลัก ]]
local targetGui = (gethui and gethui()) or game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local SelectedPlayer = nil
local NoclipLoop = nil
local ESP_Enabled = false
local ESP_Storage = {}
local ESP_AddConnection = nil
local ESP_RemoveConnection = nil

local SpeedEnabled = false
local SpeedValue = 16
local BrightEnabled = false
local BrightValue = 2

local DefaultBrightness = Lighting.Brightness
local DefaultClockTime = Lighting.ClockTime
local DefaultGlobalShadows = Lighting.GlobalShadows

local function GetPlayerList()
    local list = {}
    for _, p in pairs(game:GetService("Players"):GetPlayers()) do
        if p ~= game:GetService("Players").LocalPlayer then
            table.insert(list, p.DisplayName .. " (@" .. p.Name .. ")")
        end
    end
    return list
end

local function CreateESP(plr)
    if ESP_Storage[plr] then return end 

    local Billboard = Instance.new("BillboardGui")
    local TextLabel = Instance.new("TextLabel")
    Billboard.Name = "BOSS69_ESP"
    Billboard.Size = UDim2.new(0, 100, 0, 30)
    Billboard.AlwaysOnTop = true
    Billboard.ExtentsOffset = Vector3.new(0, 3, 0)
    Billboard.Parent = targetGui
    
    TextLabel.Parent = Billboard
    TextLabel.BackgroundTransparency = 1
    TextLabel.Size = UDim2.new(1, 0, 1, 0)
    TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    TextLabel.TextSize = 10
    
    ESP_Storage[plr] = Billboard
    
    local Connection
    Connection = RunService.Heartbeat:Connect(function()
        if ESP_Enabled and plr.Character and plr.Character:FindFirstChild("Head") and plr.Parent then
            local head = plr.Character.Head
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            local lpChar = game.Players.LocalPlayer.Character
            local dist = 0
            if lpChar and lpChar:FindFirstChild("Head") then
                dist = math.floor((head.Position - lpChar.Head.Position).Magnitude)
            end
            
            Billboard.Adornee = head
            Billboard.Enabled = true
            TextLabel.Text = string.format("%s\nHP: %d | Dist: %d", plr.DisplayName, (hum and hum.Health or 0), dist)
        else
            Billboard.Enabled = false
            if not plr.Parent then
                if Billboard then Billboard:Destroy() end
                if Connection then Connection:Disconnect() end
                ESP_Storage[plr] = nil
            end
        end
    end)
end

local function LoadUltraFlyGUI()
    if targetGui:FindFirstChild("UltraFlyCustomDrag") then
        targetGui.UltraFlyCustomDrag.Enabled = true
        return
    end

    local lp = game.Players.LocalPlayer
    local flying = false
    local flySpeed = 50

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "UltraFlyCustomDrag"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = targetGui
    screenGui.DisplayOrder = 2147483647 

    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 80, 0, 35)
    mainFrame.Position = UDim2.new(0.5, -40, 0.2, 0)
    mainFrame.BackgroundTransparency = 1
    mainFrame.Active = true
    mainFrame.Parent = screenGui

    local function applyStyle(obj, radius, strokeColor)
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, radius)
        corner.Parent = obj
        if strokeColor then
            local stroke = Instance.new("UIStroke")
            stroke.Color = strokeColor
            stroke.Thickness = 1.5
            stroke.Transparency = 0.5
            stroke.Parent = obj
        end
    end

    local flyBtn = Instance.new("TextButton")
    flyBtn.Size = UDim2.new(1, 0, 1, 0)
    flyBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    flyBtn.BorderSizePixel = 0
    flyBtn.Text = "FLY (F)" 
    flyBtn.TextColor3 = Color3.fromRGB(255, 60, 60)
    flyBtn.Font = Enum.Font.GothamBold
    flyBtn.TextSize = 14
    flyBtn.Parent = mainFrame
    applyStyle(flyBtn, 8, Color3.fromRGB(255, 60, 60))

    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(0, 18, 0, 18)
    toggleBtn.Position = UDim2.new(1, 5, 0, 0)
    toggleBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    toggleBtn.BorderSizePixel = 0
    toggleBtn.Text = "+"
    toggleBtn.TextColor3 = Color3.new(1, 1, 1)
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.Parent = mainFrame
    applyStyle(toggleBtn, 5, Color3.fromRGB(100, 100, 100))

    local speedInput = Instance.new("TextBox")
    speedInput.Size = UDim2.new(1, 0, 0, 25)
    speedInput.Position = UDim2.new(0, 0, 1, 8)
    speedInput.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    speedInput.BorderSizePixel = 0
    speedInput.Text = "50"
    speedInput.PlaceholderText = "SPD"
    speedInput.TextColor3 = Color3.new(1, 1, 1)
    speedInput.Font = Enum.Font.GothamSemibold
    speedInput.Visible = false
    speedInput.ClearTextOnFocus = false
    speedInput.Parent = mainFrame
    applyStyle(speedInput, 6, Color3.fromRGB(80, 80, 80))

    local dragging, dragInput, dragStart, startPos
    local function update(input)
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end

    flyBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = mainFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)

    flyBtn.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then update(input) end
    end)

    local function startFly()
        local char = lp.Character or lp.CharacterAdded:Wait()
        local hrp = char:WaitForChild("HumanoidRootPart")
        local hum = char:WaitForChild("Humanoid")
        local camera = workspace.CurrentCamera
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.Velocity = Vector3.new(0,0,0)
        bv.Parent = hrp
        local bg = Instance.new("BodyGyro")
        bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
        bg.P = 15000
        bg.Parent = hrp
        hum.PlatformStand = true
        task.spawn(function()
            while flying and char.Parent and hrp.Parent do
                local md = hum.MoveDirection
                bg.CFrame = camera.CFrame
                if md.Magnitude > 0 then
                    local direction = (camera.CFrame.LookVector * (camera.CFrame:VectorToObjectSpace(md).Z * -1)) + (camera.CFrame.RightVector * camera.CFrame:VectorToObjectSpace(md).X)
                    bv.Velocity = direction.Unit * flySpeed
                else
                    bv.Velocity = Vector3.new(0, 0, 0)
                end
                RunService.RenderStepped:Wait()
            end
            if bv then bv:Destroy() end
            if bg then bg:Destroy() end
            if hum then hum.PlatformStand = false end
        end)
    end

    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.KeyCode == Enum.KeyCode.F then
            flying = not flying
            if flying then
                flyBtn.TextColor3 = Color3.fromRGB(0, 255, 150)
                startFly()
            else
                flyBtn.TextColor3 = Color3.fromRGB(255, 60, 60)
            end
        end
    end)

    flyBtn.MouseButton1Click:Connect(function()
        flying = not flying
        if flying then
            flyBtn.TextColor3 = Color3.fromRGB(0, 255, 150)
            startFly()
        else
            flyBtn.TextColor3 = Color3.fromRGB(255, 60, 60)
        end
    end)

    toggleBtn.MouseButton1Click:Connect(function()
        speedInput.Visible = not speedInput.Visible
        toggleBtn.Text = speedInput.Visible and "-" or "+"
        toggleBtn.TextColor3 = speedInput.Visible and Color3.fromRGB(255, 100, 100) or Color3.new(1,1,1)
    end)

    speedInput.FocusLost:Connect(function()
        local val = tonumber(speedInput.Text)
        if val then flySpeed = val else speedInput.Text = tostring(flySpeed) end
    end)
end

-- ==========================================
-- [[ โหลด UI Library x2zu ]]
-- ==========================================
local targetGuiChildrenBefore = {}
for _, child in pairs(targetGui:GetChildren()) do
    targetGuiChildrenBefore[child] = true
end

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/x2zu/OPEN-SOURCE-UI-ROBLOX/refs/heads/main/X2ZU%20UI%20ROBLOX%20OPEN%20SOURCE/DummyUi-leak-by-x2zu/fetching-main/Tools/Framework.luau"))()

local Window = Library:Window({
    Title = "x2zu [ Stellar ] - BOSS69",
    Desc = "เมนูเม็ดแตด โดย BOSS69",
    Icon = 105059922903197,
    Theme = "Dark",
    Config = {
        Keybind = Enum.KeyCode.LeftControl,
        Size = UDim2.new(0, 500, 0, 400) 
    },
    CloseUIButton = {
        Enabled = false, 
        Text = "x2zu"
    }
})

task.wait(0.5) 

-- ==========================================
-- [[ บังคับแผงหลักให้อยู่ชั้นบนสุด ]]
-- ==========================================
local MainUI_ScreenGui = nil
for _, child in pairs(targetGui:GetChildren()) do
    if not targetGuiChildrenBefore[child] and child:IsA("ScreenGui") and child.Name ~= "BOSS69_UltimateToggle" then
        MainUI_ScreenGui = child
        break
    end
end

if MainUI_ScreenGui then
    MainUI_ScreenGui.DisplayOrder = 2147483647 
    MainUI_ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    MainUI_ScreenGui.ResetOnSpawn = false
end

-- ==========================================
-- [[ ระบบปุ่มลอยสำหรับมือถือ (Mobile Support) ]]
-- ==========================================
local ToggleGui = Instance.new("ScreenGui")
ToggleGui.Name = "BOSS69_UltimateToggle"
ToggleGui.Parent = targetGui
ToggleGui.DisplayOrder = 2147483647 
ToggleGui.ResetOnSpawn = false

local ToggleBtn = Instance.new("ImageButton")
ToggleBtn.Name = "ImageToggleBtn"
ToggleBtn.Parent = ToggleGui
ToggleBtn.Size = UDim2.new(0, 50, 0, 50) 
ToggleBtn.Position = UDim2.new(0.05, 0, 0.1, 0)
ToggleBtn.BackgroundTransparency = 1 
ToggleBtn.Image = "rbxthumb://type=Asset&id=75001213299582&w=150&h=150" 
ToggleBtn.Active = true
-- ** เอา Draggable = true ออก เพื่อแก้บัคในมือถือ **
ToggleBtn.Draggable = false 

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(1, 0) 
UICorner.Parent = ToggleBtn

-- ระบบลากและแตะที่ออกแบบมาเพื่อมือถือโดยเฉพาะ
local btn_dragging = false
local btn_dragInput, btn_dragStart, btn_startPos
local is_tap = true

ToggleBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        btn_dragging = true
        is_tap = true -- เริ่มต้นสมมติว่าเป็นการแตะ (Tap)
        btn_dragStart = input.Position
        btn_startPos = ToggleBtn.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                btn_dragging = false
                
                -- ถ้าไม่ได้ลาก (เป็นการแตะเฉยๆ) ให้เปิด/ปิด UI
                if is_tap and MainUI_ScreenGui then
                    MainUI_ScreenGui.Enabled = not MainUI_ScreenGui.Enabled
                    
                    -- เอฟเฟกต์เด้งตอนกด
                    ToggleBtn:TweenSize(UDim2.new(0, 45, 0, 45), "Out", "Quad", 0.1, true)
                    task.wait(0.1)
                    ToggleBtn:TweenSize(UDim2.new(0, 50, 0, 50), "Out", "Quad", 0.1, true)
                end
            end
        end)
    end
end)

ToggleBtn.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        btn_dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == btn_dragInput and btn_dragging then
        local delta = input.Position - btn_dragStart
        
        -- ถ้าขยับนิ้วเกิน 5 พิกเซล จะถือว่าเป็นการ "ลาก" ไม่ใช่การ "แตะ"
        if delta.Magnitude > 5 then
            is_tap = false 
        end
        
        ToggleBtn.Position = UDim2.new(
            btn_startPos.X.Scale, btn_startPos.X.Offset + delta.X,
            btn_startPos.Y.Scale, btn_startPos.Y.Offset + delta.Y
        )
    end
end)

-- [[ แท็บหลัก ]]
local Tab = Window:Tab({Title = "ฟังก์ชันหลัก", Icon = "star"}) do
    
    Tab:Section({Title = "ระบบหลัก"})

    local InstantTakeConnection = nil
    Tab:Toggle({
        Title = "Instant Take (เก็บของทันที)",
        Desc = "ทำให้ ProximityPrompt ทั้งหมดไม่ต้องกดค้าง",
        Value = false,
        Callback = function(v)
            if v then
                local function modifyPrompt(obj)
                    if obj:IsA("ProximityPrompt") then obj.HoldDuration = 0 end
                end
                for _, obj in pairs(workspace:GetDescendants()) do modifyPrompt(obj) end
                InstantTakeConnection = workspace.DescendantAdded:Connect(modifyPrompt)
            else
                if InstantTakeConnection then 
                    InstantTakeConnection:Disconnect() 
                    InstantTakeConnection = nil
                end
                for _, obj in pairs(workspace:GetDescendants()) do
                    if obj:IsA("ProximityPrompt") then obj.HoldDuration = 1 end
                end
            end
        end
    })

    Tab:Toggle({
        Title = "เปิดใช้งานเมนูบิน (Fly GUI)",
        Desc = "เปิดหน้าต่างจิ๋วสำหรับควบคุมการบิน",
        Value = false,
        Callback = function(v)
            if v then LoadUltraFlyGUI() else
                if targetGui:FindFirstChild("UltraFlyCustomDrag") then
                    targetGui.UltraFlyCustomDrag.Enabled = false
                end
            end
        end
    })

    Tab:Toggle({
        Title = "เดินทะลุกำแพง (Noclip)",
        Desc = "ทำให้คุณสามารถเดินผ่านสิ่งกีดขวางได้",
        Value = false,
        Callback = function(v)
            if v then
                NoclipLoop = game:GetService("RunService").Stepped:Connect(function()
                    if game.Players.LocalPlayer.Character then
                        for _, part in pairs(game.Players.LocalPlayer.Character:GetDescendants()) do
                            if part:IsA("BasePart") then part.CanCollide = false end
                        end
                    end
                end)
            else
                if NoclipLoop then NoclipLoop:Disconnect() NoclipLoop = nil end
                if game.Players.LocalPlayer.Character then
                    for _, part in pairs(game.Players.LocalPlayer.Character:GetDescendants()) do
                        if part:IsA("BasePart") then part.CanCollide = true end
                    end
                end
            end
        end
    })

    Tab:Toggle({
        Title = "มองผู้เล่น (ESP)",
        Desc = "แสดงชื่อ เลือด แบบ Real-time",
        Value = false,
        Callback = function(v)
            ESP_Enabled = v
            if v then
                for _, plr in pairs(game.Players:GetPlayers()) do
                    if plr ~= game.Players.LocalPlayer then CreateESP(plr) end
                end
                ESP_AddConnection = game.Players.PlayerAdded:Connect(function(plr)
                    if ESP_Enabled then
                        plr.CharacterAdded:Wait()
                        task.wait(1) 
                        CreateESP(plr)
                    end
                end)
                ESP_RemoveConnection = game.Players.PlayerRemoving:Connect(function(plr)
                    if ESP_Storage[plr] then
                        ESP_Storage[plr]:Destroy()
                        ESP_Storage[plr] = nil
                    end
                end)
            else
                for _, bbg in pairs(ESP_Storage) do bbg:Destroy() end
                ESP_Storage = {}
                if ESP_AddConnection then ESP_AddConnection:Disconnect() ESP_AddConnection = nil end
                if ESP_RemoveConnection then ESP_RemoveConnection:Disconnect() ESP_RemoveConnection = nil end
            end
        end
    })

    Tab:Section({Title = "ความเร็วและการมองเห็น"})

    Tab:Toggle({
        Title = "เปิดใช้งาน วิ่งไว",
        Desc = "เปิดเพื่อให้ค่าสปีดทำงาน",
        Value = false,
        Callback = function(v)
            SpeedEnabled = v
            if not v and game.Players.LocalPlayer.Character then
                game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = 16
            end
        end
    })

    Tab:Slider({
        Title = "แถบปรับความเร็ว (16 - 500)",
        Min = 16, Max = 500, Rounding = 0, Value = 16,
        Callback = function(v) SpeedValue = v end
    })

    Tab:Textbox({
        Title = "พิมพ์ตัวเลขความเร็ว (ไม่จำกัด)",
        Desc = "ใส่ตัวเลขได้ตามใจชอบ...",
        Placeholder = "ใส่เลข...",
        Value = "16",
        ClearTextOnFocus = false,
        Callback = function(v)
            local num = tonumber(v)
            if num then SpeedValue = num end
        end
    })

    Tab:Toggle({
        Title = "เปิดใช้งาน แมพสว่าง (FullBright)",
        Desc = "ทำให้แมพสว่างและไม่มีเงา",
        Value = false,
        Callback = function(v)
            BrightEnabled = v
            if not v then
                Lighting.Brightness = DefaultBrightness
                Lighting.ClockTime = DefaultClockTime
                Lighting.GlobalShadows = DefaultGlobalShadows
            else
                Lighting.GlobalShadows = false
            end
        end
    })

    Tab:Slider({
        Title = "แถบปรับความสว่าง (0 - 50)",
        Min = 0, Max = 50, Rounding = 0, Value = 2,
        Callback = function(v) BrightValue = v end
    })

    Tab:Textbox({
        Title = "พิมพ์ตัวเลขความสว่าง (ไม่จำกัด)",
        Desc = "ใส่ตัวเลขได้ตามใจชอบ...",
        Placeholder = "ใส่เลข...",
        Value = "2",
        ClearTextOnFocus = false,
        Callback = function(v)
            local num = tonumber(v)
            if num then BrightValue = num end
        end
    })

    Tab:Section({Title = "ระบบวาร์ป (Teleport)"})

    local PlayerDrop = Tab:Dropdown({
        Title = "เลือกผู้เล่นที่ต้องการวาร์ปไปหา",
        List = GetPlayerList(),
        Value = "",
        Callback = function(choice)
            if not choice then return end
            for _, p in pairs(game:GetService("Players"):GetPlayers()) do
                if choice:find("@" .. p.Name) then SelectedPlayer = p break end
            end
        end
    })

    local function UpdatePlayerDropdown(searchQuery)
        local allPlayers = GetPlayerList()
        local newList = {}
        
        if not searchQuery or searchQuery == "" then
            newList = allPlayers
        else
            searchQuery = searchQuery:lower()
            for _, pName in pairs(allPlayers) do
                if pName:lower():find(searchQuery) then table.insert(newList, pName) end
            end
        end

        if PlayerDrop.Refresh then
            PlayerDrop:Refresh(newList)
        elseif PlayerDrop.SetValues then
            PlayerDrop:SetValues(newList)
        elseif PlayerDrop.SetOptions then
            PlayerDrop:SetOptions(newList)
        end
    end

    Tab:Textbox({
        Title = "🔍 ค้นหาชื่อผู้เล่น",
        Desc = "พิมพ์ชื่อ Display หรือ @Name...",
        Placeholder = "พิมพ์ชื่อตรงนี้...",
        Value = "",
        ClearTextOnFocus = false,
        Callback = function(v)
            UpdatePlayerDropdown(v)
        end
    end)

    game.Players.PlayerAdded:Connect(function()
        task.wait(1) 
        UpdatePlayerDropdown()
    end)

    game.Players.PlayerRemoving:Connect(function()
        UpdatePlayerDropdown()
    end)

    local TPLoop
    Tab:Toggle({
        Title = "วาร์ปติดตัวผู้เล่น (TP Loop)",
        Desc = "วาร์ปไปติดหลังผู้เล่นที่เลือกตลอดเวลา",
        Value = false,
        Callback = function(v)
            if v then
                TPLoop = RunService.Heartbeat:Connect(function()
                    if SelectedPlayer and SelectedPlayer.Character and SelectedPlayer.Character:FindFirstChild("HumanoidRootPart") then
                        game.Players.LocalPlayer.Character:SetPrimaryPartCFrame(SelectedPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3))
                    end
                end)
            else
                if TPLoop then TPLoop:Disconnect() TPLoop = nil end
            end
        end
    })

    Tab:Section({Title = "สคริปต์ภายนอก"})

    Tab:Button({
        Title = "รันสคริปต์บิน (Nameless Admin)",
        Desc = "เปิดใช้งาน Nameless Admin",
        Callback = function() loadstring(game:HttpGet("https://rawscripts.net/raw/Universal-Script-nameless-admin-15646"))() end
    })

    Tab:Button({
        Title = "ปลดล็อกมุมกล้อง",
        Desc = "ซูมออกได้ไม่จำกัดและปลดล็อกระยะกล้อง",
        Callback = function()
            local lp = game.Players.LocalPlayer
            lp.CameraMaxZoomDistance = 100000
            lp.CameraMinZoomDistance = 0.5
            lp.CameraMode = Enum.CameraMode.Classic
            workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
        end
    })

    Tab:Button({
        Title = "โหลดสคริปต์เสริม 1",
        Desc = "รันสคริปต์เสริม Yyyyyyyyyyyyyy.lua",
        Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/oopplprt041-crypto/Sjejjwueuruurrururururruru/refs/heads/main/Yyyyyyyyyyyyyy.lua"))() end
    })

    Tab:Button({
        Title = "โหลดสคริปต์เสริม 2",
        Desc = "รันสคริปต์เสริม Djddifimssm.lua",
        Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/oopplprt041-crypto/Sisdudududdu/refs/heads/main/Djddifimssm.lua"))() end
    })

    Tab:Button({
        Title = "โหลดตัวจัดการวาร์ป (GUI)",
        Desc = "เปิดใช้งานระบบจัดการวาร์ป",
        Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/oopplprt041-crypto/Sususuddu/refs/heads/main/Sjsjdjdj.lua"))() end
    })

    Tab:Button({
        Title = "โหลดสคริปต์ภายนอก (Rdfffffr)",
        Desc = "โหลดสคริปต์เพิ่มเติมจากลิงก์ที่ระบุ",
        Callback = function() 
            loadstring(game:HttpGet("https://raw.githubusercontent.com/oopplprt041-crypto/Sddddf/refs/heads/main/Rdfffffr.lua"))() 
        end
    })

end

RunService.Heartbeat:Connect(function()
    if SpeedEnabled and game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
        game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = SpeedValue
    end
    if BrightEnabled then 
        Lighting.Brightness = BrightValue 
        Lighting.ClockTime = 14 
    end
end)

Window:Notify({
    Title = "BOSS69 x x2zu",
    Desc = "อัพเดทระบบสำหรับมือถือแล้ว! แตะ=เปิด/ปิด ถู=ลาก ลุยโลด!",
    Time = 4
})
