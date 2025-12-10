-- 引入必要服务
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

-- 本地玩家与配置初始化
local lp = Players.LocalPlayer
local config = {
    TouchFling = false
}
local hiddenfling = false
local flingConnection = nil

-- 创建UI核心容器
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CombatUI"
ScreenGui.Parent = lp.PlayerGui
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- 主面板
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.Size = UDim2.new(0, 300, 0, 200)
MainFrame.Position = UDim2.new(0.5, -150, 0.5, -100)
MainFrame.BackgroundColor3 = Color3.fromHex("#1a1a1a")
MainFrame.BorderColor3 = Color3.fromHex("#333333")
MainFrame.BorderSizePixel = 2
MainFrame.Active = true
MainFrame.Draggable = true -- 允许拖动面板

-- 面板标题栏
local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Parent = MainFrame
TitleBar.Size = UDim2.new(1, 0, 0, 30)
TitleBar.BackgroundColor3 = Color3.fromHex("#200020")

local TitleText = Instance.new("TextLabel")
TitleText.Name = "TitleText"
TitleText.Parent = TitleBar
TitleText.Size = UDim2.new(1, 0, 1, 0)
TitleText.BackgroundTransparency = 1
TitleText.Text = "战斗功能面板"
TitleText.TextColor3 = Color3.fromHex("#e0e0e0")
TitleText.Font = Enum.Font.SourceSansBold
TitleText.TextSize = 16

-- 关闭按钮
local CloseButton = Instance.new("TextButton")
CloseButton.Name = "CloseButton"
CloseButton.Parent = TitleBar
CloseButton.Size = UDim2.new(0, 25, 0, 25)
CloseButton.Position = UDim2.new(1, -30, 0.5, -12.5)
CloseButton.BackgroundColor3 = Color3.fromHex("#ff4444")
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.new(1, 1, 1)
CloseButton.Font = Enum.Font.SourceSansBold
CloseButton.TextSize = 14
CloseButton.MouseButton1Click:Connect(function()
    ScreenGui.Enabled = false
end)

-- CombatTab容器（用于存放功能开关）
local CombatTab = Instance.new("Frame")
CombatTab.Name = "CombatTab"
CombatTab.Parent = MainFrame
CombatTab.Size = UDim2.new(1, -20, 1, -40)
CombatTab.Position = UDim2.new(0, 10, 0, 35)
CombatTab.BackgroundTransparency = 1

-- 定义Toggle按钮创建函数
function CombatTab:Toggle(props)
    -- 开关容器
    local ToggleFrame = Instance.new("Frame")
    ToggleFrame.Name = "ToggleFrame_" .. props.Title:gsub(" ", "_")
    ToggleFrame.Parent = self
    ToggleFrame.Size = UDim2.new(1, 0, 0, 40)
    ToggleFrame.BackgroundTransparency = 1

    -- 标题文本
    local ToggleTitle = Instance.new("TextLabel")
    ToggleTitle.Parent = ToggleFrame
    ToggleTitle.Size = UDim2.new(0.7, 0, 1, 0)
    ToggleTitle.BackgroundTransparency = 1
    ToggleTitle.Text = props.Title
    ToggleTitle.TextColor3 = Color3.fromHex("#e0e0e0")
    ToggleTitle.Font = Enum.Font.SourceSans
    ToggleTitle.TextSize = 14
    ToggleTitle.TextXAlignment = Enum.TextXAlignment.Left

    -- 开关按钮
    local ToggleButton = Instance.new("TextButton")
    ToggleButton.Parent = ToggleFrame
    ToggleButton.Size = UDim2.new(0, 60, 0, 25)
    ToggleButton.Position = UDim2.new(1, -70, 0.5, -12.5)
    ToggleButton.BackgroundColor3 = props.Value and Color3.fromHex("#4CAF50") or Color3.fromHex("#ff5555")
    ToggleButton.Text = props.Value and "开启" or "关闭"
    ToggleButton.TextColor3 = Color3.new(1, 1, 1)
    ToggleButton.Font = Enum.Font.SourceSansBold
    ToggleButton.TextSize = 12
    ToggleButton.BorderColor3 = Color3.fromHex("#333333")
    ToggleButton.BorderSizePixel = 1

    -- 开关状态切换逻辑
    local currentState = props.Value
    ToggleButton.MouseButton1Click:Connect(function()
        currentState = not currentState
        -- 更新按钮样式
        ToggleButton.BackgroundColor3 = currentState and Color3.fromHex("#4CAF50") or Color3.fromHex("#ff5555")
        ToggleButton.Text = currentState and "开启" or "关闭"
        -- 执行回调函数
        props.Callback(currentState)
    end)

    -- 自动排版（适配多个Toggle）
    local siblings = self:GetChildren()
    local yPos = 0
    for i, child in ipairs(siblings) do
        if child:IsA("Frame") and child.Name:find("ToggleFrame_") then
            child.Position = UDim2.new(0, 0, 0, yPos)
            yPos += child.Size.Y.Offset + 10
        end
    end
    MainFrame.Size = UDim2.new(0, 300, 0, 40 + yPos + 10) -- 自适应面板高度
end

-- 添加大运(Touch Fling)开关
CombatTab:Toggle({
    Title = "大运 (Touch Fling)",
    Value = false,
    Callback = function(state)
        config.TouchFling = state
        hiddenfling = state

        if state then
            flingConnection = task.spawn(function()
                while hiddenfling do
                    RunService.Heartbeat:Wait()
                    local c = lp.Character
                    local hrp = c and c:FindFirstChild("HumanoidRootPart")

                    if hrp then
                        local vel = hrp.Velocity
                        hrp.Velocity = vel * 10000 + Vector3.new(0, 10000, 0)
                        RunService.RenderStepped:Wait()
                        hrp.Velocity = vel
                        RunService.Stepped:Wait()
                        hrp.Velocity = vel + Vector3.new(0, 0.1, 0)
                    end
                end
            end)
        else
            config.TouchFling = false
            hiddenfling = false
            if flingConnection then
                task.cancel(flingConnection)
                flingConnection = nil
            end

            pcall(function()
                local c = lp.Character
                local hrp = c and c:FindFirstChild("HumanoidRootPart")
                if hrp then
                    hrp.Velocity = Vector3.new(0, 0, 0)
                end
            end)
        end
    end
})

-- 显示/隐藏面板快捷键（F9）
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.KeyCode == Enum.KeyCode.F9 then
        ScreenGui.Enabled = not ScreenGui.Enabled
    end
end)
