--====================================
--       KEYY MOVEMENT RECORDER V1
--====================================

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local Folder = "KeyyRecords"
local File = Folder .. "/record.json"

local Recording = false
local Playing = false
local Paused = false
local Loop = false
local Data = {}
local Speed = 16

local function getCharacter()
    local char = Player.Character or Player.CharacterAdded:Wait()
    return char, char:WaitForChild("HumanoidRootPart"),
        char:WaitForChild("Humanoid")
end

local function startRecord()
    if Recording then return end
    Data = {}
    Recording = true
    local start = tick()

    task.spawn(function()
        while Recording do
            local _, root = getCharacter()
            table.insert(Data, {
                t = tick() - start,
                cf = {root.CFrame:GetComponents()}
            })
            task.wait(0.05)
        end
    end)
end

local function stopRecord()
    Recording = false
end

local function saveRecord()
    if not writefile then return end
    if not isfolder(Folder) then makefolder(Folder) end
    writefile(File, HttpService:JSONEncode(Data))
end

local function loadRecord()
    if not isfile or not isfile(File) then return end
    local ok, result = pcall(function()
        return HttpService:JSONDecode(readfile(File))
    end)
    if ok and type(result) == "table" then
        Data = result
    end
end

local function playRecord()
    if Playing or #Data == 0 then return end
    Playing = true

    task.spawn(function()
        repeat
            local start = tick()

            for _, frame in ipairs(Data) do
                if not Playing then break end

                while Paused and Playing do
                    task.wait(0.1)
                end

                local delay = frame.t - (tick() - start)
                if delay > 0 then task.wait(delay) end

                if not Playing then break end

                local _, root = getCharacter()
                if #frame.cf == 12 then
                    root.CFrame = CFrame.new(table.unpack(frame.cf))
                end
            end
        until not Loop or not Playing

        Playing = false
    end)
end

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "KeyyRecorder"
gui.ResetOnSpawn = false
gui.Parent = game:GetService("CoreGui")

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(230, 440)
main.Position = UDim2.new(0.5, -115, 0.5, -220)
main.BackgroundColor3 = Color3.fromRGB(25, 25, 38)
main.BorderSizePixel = 0
main.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 45)
title.BackgroundColor3 = Color3.fromRGB(75, 50, 130)
title.Text = "KEYY RECORDER V1"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 5)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.Parent = main

title.LayoutOrder = 0

local function addButton(name, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -12, 0, 30)
    b.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
    b.TextColor3 = Color3.new(1,1,1)
    b.Text = name
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.LayoutOrder = 1
    b.Parent = main
    b.MouseButton1Click:Connect(callback)
end

addButton("REC", startRecord)
addButton("STOP RECORD", stopRecord)
addButton("SAVE JSON", saveRecord)
addButton("LOAD JSON", loadRecord)
addButton("PLAY", playRecord)

addButton("PAUSE / RESUME", function()
    Paused = not Paused
end)

addButton("STOP PLAY", function()
    Playing = false
end)

addButton("LOOP ON / OFF", function()
    Loop = not Loop
end)

addButton("SPEED +", function()
    Speed = math.min(Speed + 5, 100)
    local _, _, hum = getCharacter()
    hum.WalkSpeed = Speed
end)

addButton("SPEED -", function()
    Speed = math.max(Speed - 5, 5)
    local _, _, hum = getCharacter()
    hum.WalkSpeed = Speed
end)

addButton("DELETE RECORD", function()
    Recording = false
    Playing = false
    Data = {}
end)

addButton("CLOSE GUI", function()
    Recording = false
    Playing = false
    gui:Destroy()
end)

-- DRAG GUI
local dragging, dragStart, startPos

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

print("KEYY RECORDER V1 LOADED")
