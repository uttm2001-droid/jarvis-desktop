-- Jarvis: local model script helper for Roblox Studio.
local HttpService = game:GetService("HttpService")
local Selection = game:GetService("Selection")
local toolbar = plugin:CreateToolbar("Jarvis")
local button = toolbar:CreateButton("Jarvis", "Inspect scripts and preview local AI edits", "")
local widgetInfo = DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right, false, false, 440, 620, 340, 420)
local widget = plugin:CreateDockWidgetPluginGui("JarvisAssistant", widgetInfo)
widget.Title = "Jarvis · Local Assistant"
local endpoint = "http://127.0.0.1:8765/generate"
local model = "qwen2.5-coder:7b"
local target, originalSource, proposedSource

local root = Instance.new("Frame")
root.Size = UDim2.fromScale(1, 1); root.BackgroundColor3 = Color3.fromRGB(25, 30, 40); root.Parent = widget
local function label(text, y, height)
    local l = Instance.new("TextLabel"); l.Position = UDim2.new(0, 12, 0, y); l.Size = UDim2.new(1, -24, 0, height)
    l.BackgroundTransparency = 1; l.TextColor3 = Color3.fromRGB(232, 237, 245); l.TextXAlignment = Enum.TextXAlignment.Left; l.Text = text; l.Parent = root; return l
end
local status = label("Select one script to inspect or edit.", 8, 24)
local prompt = Instance.new("TextBox"); prompt.Position = UDim2.new(0, 12, 0, 38); prompt.Size = UDim2.new(1, -24, 0, 72); prompt.BackgroundColor3 = Color3.fromRGB(14, 18, 26); prompt.TextColor3 = Color3.new(1,1,1); prompt.TextWrapped = true; prompt.TextXAlignment = Enum.TextXAlignment.Left; prompt.TextYAlignment = Enum.TextYAlignment.Top; prompt.ClearTextOnFocus = false; prompt.PlaceholderText = "Describe the change you want"; prompt.Text = ""; prompt.Parent = root
local preview = Instance.new("TextBox"); preview.Position = UDim2.new(0, 12, 0, 150); preview.Size = UDim2.new(1, -24, 1, -206); preview.BackgroundColor3 = Color3.fromRGB(14, 18, 26); preview.TextColor3 = Color3.fromRGB(215, 225, 238); preview.TextXAlignment = Enum.TextXAlignment.Left; preview.TextYAlignment = Enum.TextYAlignment.Top; preview.TextWrapped = false; preview.TextYAlignment = Enum.TextYAlignment.Top; preview.MultiLine = true; preview.ClearTextOnFocus = false; preview.TextEditable = true; preview.Parent = root
local function makeButton(text, x, width)
    local b = Instance.new("TextButton"); b.Position = UDim2.new(0, x, 1, -44); b.Size = UDim2.new(0, width, 0, 32); b.BackgroundColor3 = Color3.fromRGB(53, 94, 224); b.TextColor3 = Color3.new(1,1,1); b.Text = text; b.Parent = root; return b
end
local inspectButton = makeButton("Inspect", 12, 92)
local generateButton = makeButton("Generate preview", 112, 145)
local applyButton = makeButton("Apply preview", 267, 120)
local function selectedScript()
    local items = Selection:Get()
    if #items ~= 1 then return nil end
    local item = items[1]
    if item:IsA("LuaSourceContainer") then return item end
    return nil
end
local function inspect()
    target = selectedScript(); proposedSource = nil
    if not target then status.Text = "Select exactly one Script, LocalScript, or ModuleScript."; return end
    originalSource = target.Source; preview.Text = originalSource; status.Text = "Inspected " .. target:GetFullName()
end
inspectButton.MouseButton1Click:Connect(inspect)
generateButton.MouseButton1Click:Connect(function()
    if not target or not target.Parent then inspect() end
    if not target then return end
    if prompt.Text == "" then status.Text = "Describe the change first."; return end
    status.Text = "Calling local model…"
    local body = HttpService:JSONEncode({model = model, prompt = "Task: " .. prompt.Text .. "\n\nTarget: " .. target:GetFullName() .. "\n\nCurrent Luau source:\n" .. originalSource})
    task.spawn(function()
        local ok, response = pcall(function() return HttpService:RequestAsync({Url = endpoint, Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = body}) end)
        if not ok or not response.Success then status.Text = "Local bridge error. Start companion/server.py and enable Studio HTTP requests."; return end
        local parsedOk, data = pcall(function() return HttpService:JSONDecode(response.Body) end)
        if not parsedOk or type(data.response) ~= "string" or data.response == "" then status.Text = "Model returned no source."; return end
        proposedSource = data.response:gsub("^```[%w_%-]*%s*", ""):gsub("%s*```$", "")
        preview.Text = proposedSource; status.Text = "Review the full replacement source, then apply if it looks right."
    end)
end)
applyButton.MouseButton1Click:Connect(function()
    if not target or not target.Parent or not proposedSource then status.Text = "Generate a preview first."; return end
    if target.Source ~= originalSource then status.Text = "Script changed since preview. Inspect again before applying."; return end
    target.Source = proposedSource; originalSource = proposedSource; proposedSource = nil
    status.Text = "Applied to " .. target:GetFullName()
end)
button.Click:Connect(function() widget.Enabled = not widget.Enabled end)
