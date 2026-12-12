-- NightWanderer HUB V4.0 - Safe Startup Build

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Run = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
if not player then
    repeat
        task.wait(0.1)
        player = Players.LocalPlayer
    until player
end

local pg = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 10)
if not pg then
    warn("NightWanderer V4: PlayerGui not found")
    return
end

local function SafeCloneTable(tbl)
    if type(tbl) ~= "table" then return {} end
    if table.clone then
        local ok, res = pcall(table.clone, tbl)
        if ok and type(res) == "table" then return res end
    end
    local copy = {}
    for k, v in pairs(tbl) do
        copy[k] = type(v) == "table" and SafeCloneTable(v) or v
    end
    return copy
end

local oldGui = pg:FindFirstChild("NightWandererV4")
if oldGui then oldGui:Destroy() end

local oldPreview = Workspace:FindFirstChild("NW_LocalPreview")
if oldPreview then oldPreview:Destroy() end

local C = Color3.fromRGB
local white = C(245, 245, 245)

local state = {
    Theme = "Amber",
    Language = "English",
    Scale = 0.9,
    Background = "",
    Transparency = 0.65,
    Notifications = true,
    UIKey = "RightShift",
    WalkSpeed = 27,
    JumpPower = 27,
    FlySpeed = 100,
    ["Fly Toggle"] = false,
    Noclip = false,
    FullBright = false,
    NoFog = false,
}

local configs = {}
local current = 1
local section
local render
local activeSlider
local popup
local gate
local gatePosition
local lastPlanted

local previews = Instance.new("Folder")
previews.Name = "NW_LocalPreview"
previews.Parent = Workspace

local function Get(key, default)
    if state[key] == nil then
        state[key] = default
    end
    return state[key]
end

local function Set(key, value)
    state[key] = value
    if state.AutoSave and state.SelectedConfig and configs[state.SelectedConfig] then
        configs[state.SelectedConfig] = SafeCloneTable(state)
    end
end

local themes = {
    Amber = {38, 32, 25, 255, 190, 65},
    Cars = {20, 32, 48, 70, 160, 255},
    Sakura = {55, 25, 48, 255, 145, 205},
    Flowers = {30, 55, 35, 140, 230, 120},
    Love = {60, 20, 35, 255, 85, 130},
    Forest = {22, 42, 29, 105, 190, 90},
    Winter = {22, 40, 65, 120, 205, 255},
    Space = {25, 20, 55, 170, 120, 255},
    Gamer = {35, 20, 50, 190, 80, 255},
    Fire = {55, 25, 15, 255, 110, 35},
}

local themeNames = {
    "Amber", "Cars", "Sakura", "Flowers",
    "Love", "Forest", "Winter", "Space",
    "Gamer", "Fire",
}

local languages = {
    "English", "Українська", "Русский", "Hayeren",
    "ქართული", "Polski", "Français", "Deutsch",
}

local tabs = {
    "Home", "Main", "Bring", "Teleport",
    "Local Player", "Misc", "Tree",
    "Base Builder", "Garden", "Inventory",
    "World", "Statistics", "Settings",
}

local translations = {
    tabs,
    {"Головна", "Основне", "Ресурси", "Телепорт",
    "Гравець", "Інше", "Дерева", "Будівництво",
    "Сад", "Інвентар", "Світ", "Статистика",
    "Налаштування"},

    {"Главная", "Основное", "Ресурсы", "Телепорт",
    "Игрок", "Разное", "Деревья", "Стройка",
    "Сад", "Инвентарь", "Мир", "Статистика",
    "Настройки"},

    {"Tun", "Glkhavor", "Resursner", "Teleport",
    "Khaghatsogh", "Ayl", "Tsarer", "Karuyts",
    "Aygi", "Inventar", "Ashkharh",
    "Vichakagrutyun", "Kargavorumner"},

    {"მთავარი", "ძირითადი", "რესურსები",
    "ტელეპორტი", "მოთამაშე", "სხვა", "ხეები",
    "მშენებლობა", "ბაღი", "ინვენტარი",
    "სამყარო", "სტატისტიკა", "პარამეტრები"},

    {"Dom", "Start", "Zasoby", "Teleport",
    "Gracz", "Inne", "Drzewa", "Budowa",
    "Ogród", "Ekwipunek", "Świat",
    "Statystyki", "Ustawienia"},

    {"Accueil", "Principal", "Ressources",
    "Téléportation", "Joueur", "Divers",
    "Arbres", "Construction", "Jardin",
    "Inventaire", "Monde", "Statistiques",
    "Paramètres"},

    {"Home", "Start", "Ressourcen", "Teleport",
    "Spieler", "Sonstiges", "Bäume", "Bauen",
    "Garten", "Inventar", "Welt", "Statistik",
    "Einstellungen"},
}

local function CreateObj(class, parent, props)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do
        pcall(function()
            o[k] = v
        end)
    end
    o.Parent = parent
    return o
end

local function Round(o, n)
    CreateObj("UICorner", o, {
        CornerRadius = UDim.new(0, n or 9),
    })
end

local function Accent()
    local t = themes[state.Theme] or themes.Amber
    return C(t[4], t[5], t[6])
end

local function BaseColor()
    local t = themes[state.Theme] or themes.Amber
    return C(t[1], t[2], t[3])
end

local gui = CreateObj("ScreenGui", pg, {
    Name = "NightWandererV4",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 999,
})

local win = CreateObj("Frame", gui, {
    AnchorPoint = Vector2.new(.5, .5),
    Position = UDim2.fromScale(.5, .5),
    Size = UDim2.fromScale(.86, .78),
    BackgroundColor3 = BaseColor(),
    BorderSizePixel = 0,
    Visible = true,
})
Round(win, 14)

local scale = CreateObj("UIScale", win, {
    Scale = state.Scale,
})

local outline = CreateObj("UIStroke", win, {
    Color = Accent(),
    Thickness = 1.5,
    Transparency = .25,
})

local background = CreateObj("ImageLabel", win, {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    ImageTransparency = state.Transparency,
    ScaleType = Enum.ScaleType.Crop,
})
Round(background, 14)

local decorations = CreateObj("TextLabel", win, {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "",
    TextSize = 27,
    TextWrapped = true,
    TextTransparency = .8,
    TextColor3 = Accent(),
})

local function Text(parent, txt, size)
    return CreateObj("TextLabel", parent, {
        BackgroundTransparency = 1,
        Text = txt,
        TextColor3 = white,
        Font = Enum.Font.GothamMedium,
        TextSize = size or 14,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3,
    })
end

local function Button(parent, txt)
    local b = CreateObj("TextButton", parent, {
        Text = txt,
        TextColor3 = white,
        Font = Enum.Font.GothamMedium,
        TextSize = 14,
        TextWrapped = true,
        BackgroundColor3 = C(66, 63, 60),
        BorderSizePixel = 0,
        ZIndex = 4,
    })
    Round(b, 8)
    return b
end

local header = Text(win, "NightWanderer HUB V4.0", 17)
header.Size = UDim2.new(1, -125, 0, 42)
header.Position = UDim2.fromOffset(12, 0)
header.Active = true

local mini = Button(win, "-")
mini.Size = UDim2.fromOffset(36, 30)
mini.Position = UDim2.new(1, -116, 0, 6)

local full = Button(win, "[ ]")
full.Size = UDim2.fromOffset(36, 30)
full.Position = UDim2.new(1, -76, 0, 6)

local close = Button(win, "X")
close.Size = UDim2.fromOffset(32, 30)
close.Position = UDim2.new(1, -36, 0, 6)

local nw = Button(gui, "NW")
nw.Size = UDim2.fromOffset(56, 50)
nw.Position = UDim2.fromScale(.03, .45)
nw.Visible = false
nw.ZIndex = 100

local side = CreateObj("ScrollingFrame", win, {
    Position = UDim2.fromOffset(8, 46),
    Size = UDim2.new(.27, -10, 1, -54),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(),
    ZIndex = 2,
})

local body = CreateObj("ScrollingFrame", win, {
    Position = UDim2.new(.28, 0, 0, 46),
    Size = UDim2.new(.72, -8, 1, -54),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(),
    ZIndex = 2,
})

local function Layout(parent, gap)
    CreateObj("UIListLayout", parent, {
        Padding = UDim.new(0, gap or 5),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
end

local toast = Text(gui, "", 14)
toast.Size = UDim2.new(.7, 0, 0, 40)
toast.Position = UDim2.fromScale(.15, .03)
toast.TextXAlignment = Enum.TextXAlignment.Center
toast.BackgroundColor3 = C(28, 28, 28)
toast.BackgroundTransparency = .1
toast.ZIndex = 120
toast.Visible = false
Round(toast, 10)

local toastID = 0

local function Notify(txt)
    if not state.Notifications then return end
    toastID += 1
    local id = toastID
    toast.Text = tostring(txt)
    toast.Visible = true

    task.delay(3, function()
        if id == toastID and toast.Parent then
            toast.Visible = false
        end
    end)
end

local function Pending()
    Notify("Action triggered")
end

local function ClosePopup()
    if popup then
        popup:Destroy()
        popup = nil
    end
end

local function Hide()
    ClosePopup()
    win.Visible = false
    nw.Visible = true
end

local function ShowWindow()
    win.Visible = true
    nw.Visible = false
end

mini.Activated:Connect(Hide)
close.Activated:Connect(Hide)
nw.Activated:Connect(ShowWindow)

local fullscreen = false

full.Activated:Connect(function()
    fullscreen = not fullscreen
    win.Size = fullscreen
        and UDim2.fromScale(.98, .94)
        or UDim2.fromScale(.86, .78)
end)

local function Clear(parent)
    for _, o in ipairs(parent:GetChildren()) do
        o:Destroy()
    end
end

local function Section(name)
    section = CreateObj("Frame", body, {
        Size = UDim2.new(.98, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = BaseColor():Lerp(white, .12),
        BackgroundTransparency = .14,
        BorderSizePixel = 0,
        LayoutOrder = #body:GetChildren(),
        ZIndex = 2,
    })
    Round(section, 12)

    CreateObj("UIPadding", section, {
        PaddingTop = UDim.new(0, 7),
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 7),
        PaddingRight = UDim.new(0, 7),
    })

    Layout(section, 6)

    local h = Button(section, name .. "     ^")
    h.Size = UDim2.new(1, 0, 0, 36)
    h.BackgroundTransparency = 1
    h.TextColor3 = Accent()
    h.TextXAlignment = Enum.TextXAlignment.Left

    local collapsed = false
    local this = section

    h.Activated:Connect(function()
        collapsed = not collapsed
        h.Text = name .. (collapsed and "     v" or "     ^")

        for _, o in ipairs(this:GetChildren()) do
            if o:IsA("GuiObject") and o ~= h then
                o.Visible = not collapsed
            end
        end
    end)
end

local function Row(name, height)
    local r = CreateObj("Frame", section, {
        Size = UDim2.new(1, 0, 0, height or 42),
        BackgroundColor3 = BaseColor():Lerp(white, .24),
        BackgroundTransparency = .12,
        BorderSizePixel = 0,
        LayoutOrder = #section:GetChildren(),
        ZIndex = 3,
    })
    Round(r, 11)

    local label = Text(r, name, 14)
    label.Position = UDim2.fromOffset(10, 0)
    label.Size = UDim2.new(.58, -10, 1, 0)

    return r, label
end

local function Info(name, description)
    local r, l = Row(name, 56)
    l.Size = UDim2.new(1, -20, 0, 23)

    local d = Text(r, description, 12)
    d.Position = UDim2.fromOffset(10, 23)
    d.Size = UDim2.new(1, -20, 0, 31)
end

local function Action(name, fn, description)
    local r, l = Row(name, description and 57 or 42)
    l.Size = UDim2.new(1, -48, 1, 0)

    if description then
        l.Size = UDim2.new(1, -48, 0, 24)
        local d = Text(r, description, 11)
        d.Position = UDim2.fromOffset(10, 24)
        d.Size = UDim2.new(1, -48, 0, 30)
    end

    local b = Button(r, ">")
    b.Size = UDim2.fromOffset(30, 30)
    b.Position = UDim2.new(1, -38, .5, -15)
    b.TextColor3 = Accent()
    b.BackgroundTransparency = 1

    local hit = CreateObj("TextButton", r, {
        Size = UDim2.fromScale(1, 1),
        Text = "",
        BackgroundTransparency = 1,
        ZIndex = 6,
    })

    hit.Activated:Connect(fn or Pending)
end

local function Toggle(name, key, default, fn)
    local r = Row(name)
    key = key or name

    local track = Button(r, "")
    track.Size = UDim2.fromOffset(45, 24)
    track.Position = UDim2.new(1, -55, .5, -12)
    Round(track, 12)

    local knob = CreateObj("Frame", track, {
        Size = UDim2.fromOffset(20, 20),
        BackgroundColor3 = white,
        BorderSizePixel = 0,
        ZIndex = 5,
    })
    Round(knob, 10)

    local function Update()
        local enabled = Get(key, default or false)
        track.BackgroundColor3 = enabled and Accent() or C(115, 120, 120)
        knob.Position = enabled and UDim2.fromOffset(23, 2) or UDim2.fromOffset(2, 2)
    end

    Update()

    track.Activated:Connect(function()
        Set(key, not Get(key, default or false))
        Update()
        if fn then fn(state[key]) end
    end)
end

local function Slider(name, key, min, max, default, step, fn)
    local r, l = Row(name)
    l.Size = UDim2.new(.49, -10, 1, 0)
    step = step or 1

    local number = Text(r, "", 13)
    number.Position = UDim2.fromScale(.49, 0)
    number.Size = UDim2.fromScale(.16, 1)
    number.TextXAlignment = Enum.TextXAlignment.Center

    local track = Button(r, "")
    track.Position = UDim2.new(.67, 0, .5, -3)
    track.Size = UDim2.new(.28, 0, 0, 6)
    track.BackgroundColor3 = C(115, 115, 115)

    local fill = CreateObj("Frame", track, {
        BackgroundColor3 = Accent(),
        BorderSizePixel = 0,
        ZIndex = 5,
    })
    Round(fill, 3)

    local knob = CreateObj("Frame", track, {
        Size = UDim2.fromOffset(17, 17),
        AnchorPoint = Vector2.new(.5, .5),
        BackgroundColor3 = white,
        BorderSizePixel = 0,
        ZIndex = 6,
    })
    Round(knob, 9)

    local hit = CreateObj("TextButton", track, {
        Size = UDim2.new(1, 20, 0, 36),
        Position = UDim2.fromOffset(-10, -15),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 7,
    })

    local function Update(v)
        v = math.clamp(tonumber(v) or default, min, max)
        local ratio = (v - min) / math.max(1e-6, max - min)
        number.Text = tostring(math.floor(v * 100 + .5) / 100)
        fill.Size = UDim2.fromScale(ratio, 1)
        knob.Position = UDim2.fromScale(ratio, .5)
    end

    local function Move(x)
        local ratio = math.clamp(
            (x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X),
            0, 1
        )
        local v = min + ratio * (max - min)
        v = min + math.floor((v - min) / step + .5) * step
        v = math.clamp(v, min, max)

        Set(key, v)
        Update(v)
        if fn then fn(v) end
    end

    Update(Get(key, default))

    hit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            activeSlider = {
                pointer = input,
                move = Move,
            }
            body.ScrollingEnabled = false
            Move(input.Position.X)
        end
    end)
end

local function Dropdown(name, key, items, default, multi, fn)
    local r = Row(name)
    local b = Button(r, "")
    b.Size = UDim2.new(.39, 0, 0, 31)
    b.Position = UDim2.new(.59, 0, .5, -15)
    b.BackgroundColor3 = Accent():Lerp(C(70, 70, 70), .65)

    Get(key, multi and {} or default)

    local function Caption()
        local v = state[key]
        if multi then
            if type(v) ~= "table" or #v == 0 then return "--" end
            if #v == #items then return "Select All" end
            if #v == 1 then return tostring(v[1]) end
            return tostring(#v) .. " selected"
        end
        return tostring(v or "--")
    end

    b.Text = Caption() .. "  v"

    b.Activated:Connect(function()
        if popup then
            ClosePopup()
            return
        end

        local options = SafeCloneTable(items)
        if multi then table.insert(options, 1, "Select All") end

        local cam = Workspace.CurrentCamera
        local view = cam and cam.ViewportSize or Vector2.new(1280, 720)
        local w = math.min(230, view.X - 20)
        local h = math.min(#options * 36 + 10, 270, view.Y - 20)

        popup = CreateObj("ScrollingFrame", gui, {
            Position = UDim2.fromOffset(
                math.clamp(b.AbsolutePosition.X, 10, math.max(10, view.X - w - 10)),
                math.clamp(b.AbsolutePosition.Y + b.AbsoluteSize.Y, 10, math.max(10, view.Y - h - 10))
            ),
            Size = UDim2.fromOffset(w, h),
            BackgroundColor3 = BaseColor(),
            BorderSizePixel = 0,
            ScrollBarThickness = 4,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(),
            ZIndex = 110,
        })

        Round(popup, 12)
        Layout(popup, 3)

        for _, item in ipairs(options) do
            local opt = Button(popup, item)
            opt.Size = UDim2.new(1, -6, 0, 33)
            opt.ZIndex = 111

            if multi and type(state[key]) == "table" and table.find(state[key], item) then
                opt.Text = "[+] " .. item
            end

            opt.Activated:Connect(function()
                if multi then
                    local list = type(state[key]) == "table" and SafeCloneTable(state[key]) or {}
                    if item == "Select All" then
                        list = (#list == #items) and {} or SafeCloneTable(items)
                    else
                        local i = table.find(list, item)
                        if i then
                            table.remove(list, i)
                        else
                            table.insert(list, item)
                        end
                    end
                    Set(key, list)

                    for _, o in ipairs(popup:GetChildren()) do
                        if o:IsA("TextButton") then
                            local txt = o.Text:gsub("^%[%+%] ", "")
                            o.Text = table.find(list, txt) and ("[+] " .. txt) or txt
                        end
                    end
                else
                    Set(key, item)
                    ClosePopup()
                end

                b.Text = Caption() .. "  v"
                if fn then fn(state[key]) end
            end)
        end
    end)
end

local function Input(name, key, default, numeric, fn)
    local r = Row(name)

    local field = CreateObj("TextBox", r, {
        Size = UDim2.new(.39, 0, 0, 30),
        Position = UDim2.new(.59, 0, .5, -15),
        BackgroundColor3 = C(90, 85, 75),
        TextColor3 = white,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        Text = tostring(Get(key, default)),
        ClearTextOnFocus = false,
        ZIndex = 5,
    })
    Round(field, 7)

    field.FocusLost:Connect(function()
        local value = field.Text
        if numeric then
            value = tonumber(value) or default
        end
        Set(key, value)
        field.Text = tostring(value)
        if fn then fn(value) end
    end)
end

----------------------------------------------------------------------
-- ІГРОВА ЛОГІКА (РУХ, ПОЛІТ, TELEPORT, BRING БЕЗ NPC/КУЛЬТИСТІВ)
----------------------------------------------------------------------
local function GetHRP()
    local c = player.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function GetHum()
    local c = player.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function IsLivingOrNPC(obj)
    if not obj then return false end
    if obj:FindFirstChildOfClass("Humanoid") then return true end
    local m = obj:FindFirstAncestorOfClass("Model")
    if m and m:FindFirstChildOfClass("Humanoid") then return true end
    return false
end

local function FindWorldCFrame(name)
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj.Name == name and not IsLivingOrNPC(obj) then
            if obj:IsA("BasePart") then return obj.CFrame end
            if obj:IsA("Model") then
                if obj.PrimaryPart then return obj.PrimaryPart.CFrame end
                local p = obj:FindFirstChildWhichIsA("BasePart", true)
                if p then return p.CFrame end
            end
        end
    end
    return nil
end

local function BringCategory(catName, items)
    local hrp = GetHRP()
    if not hrp then
        Notify("Character not found")
        return
    end

    local selected = state["Bring_" .. catName]
    local targetList = (type(selected) == "table" and #selected > 0) and selected or items

    local wanted = {}
    for _, itemName in ipairs(targetList) do
        wanted[string.lower(tostring(itemName))] = true
    end

    local destCF = hrp.CFrame
    local dropTo = Get("Drop", "Player")
    if dropTo == "Campfire" then
        destCF = FindWorldCFrame("Campfire") or FindWorldCFrame("MainFire") or destCF
    elseif dropTo == "Scrapper" then
        destCF = FindWorldCFrame("Scrapper") or FindWorldCFrame("Grinder") or destCF
    end

    local moved = 0
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if wanted[string.lower(obj.Name)] and not IsLivingOrNPC(obj) then
            local part = obj:IsA("BasePart") and obj
                or (obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)))
            if part and not part.Anchored then
                moved += 1
                pcall(function()
                    part.CFrame = destCF + Vector3.new(math.random(-2, 2), 1.5 + (moved % 4) * 0.35, math.random(-2, 2))
                end)
            end
        end
    end

    Notify(catName .. ": moved " .. moved)
end

local flyBV, flyBG
local function StopFly()
    Set("Fly Toggle", false)
    if flyBV then flyBV:Destroy(); flyBV = nil end
    if flyBG then flyBG:Destroy(); flyBG = nil end
    local h = GetHum()
    if h then h.PlatformStand = false end
end

local function StartFly()
    local hrp, h = GetHRP(), GetHum()
    if not hrp or not h then return end
    StopFly()
    Set("Fly Toggle", true)
    h.PlatformStand = true

    flyBV = Instance.new("BodyVelocity")
    flyBV.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    flyBV.Velocity = Vector3.zero
    flyBV.Parent = hrp

    flyBG = Instance.new("BodyGyro")
    flyBG.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
    flyBG.P = 1e4
    flyBG.CFrame = hrp.CFrame
    flyBG.Parent = hrp
end

local charConnection = player.CharacterAdded:Connect(StopFly)

----------------------------------------------------------------------
-- КАТЕГОРІЇ ТА ЛОКАЛЬНЕ ПРЕВ'Ю
----------------------------------------------------------------------
local fuels = {"Biofuel", "Coal", "Fuel Canister", "Oil Barrel"}
local metals = {
    "Bolt", "Broken Fan", "Broken Microwave",
    "Cultist Gem", "Gem of the Forest Fragment",
    "Metal Chair", "Old Car Engine", "Old Radio",
    "Sheet Metal", "Tyre", "UFO Component",
    "UFO Junk", "Washing Machine",
}

local categories = {
    {"Fuel", fuels},
    {"Resources", {
        "Alien", "Chair", "Crossbow Cultist",
        "Cultist", "Diamond", "Hologram Emitter",
        "Log", "Sapling", "Acorn",
    }},
    {"Metal", metals},
    {"Food", {
        "Berry", "Cake", "Carrot", "Chilli",
        "Cooked Morsel", "Cooked Steak", "Corn",
        "Meat? Sandwich", "Morsel",
        "Pumpkin", "Steak", "Stew",
    }},
    {"Tool", {
        "Bandage", "Bear Trap Blueprint",
        "Chainsaw", "Cultist King Mace",
        "Defense Blueprint", "Giant Sack",
        "Good Axe", "Good Sack", "Infernal Sack",
        "Kunai", "Lava Mine Blueprint", "MedKit",
        "Morningstar", "Obsidiron Body",
        "Obsidiron Boots", "Obsidiron Hammer",
        "Old Flashlight", "Poison Spear", "Spear",
        "Strong Axe", "Strong Flashlight",
        "Thorn Body", "Wildfire",
    }},
    {"Gun", {
        "Alien Armour", "Crossbow",
        "Infernal Crossbow", "Iron Body",
        "Laser Canon", "Leather Body", "Raygun",
        "Revolver", "Revolver Ammo", "Rifle",
        "Rifle Ammo", "Tactical Shotgun",
    }},
    {"Other", {
        "Alpha Wolf Corpse", "Alpha Wolf Pelt",
        "Anvil Back", "Anvil Base", "Anvil Front",
        "Arctic Wolf Pelt", "Bear Corpse",
        "Bear Pelt", "Bunny Foot", "Coin Stack",
        "Cultist King Antler", "Gold Shard",
        "Halloween Candle", "Mammoth Tusk",
        "Meteor Shard", "Obsidiron Ingot",
        "Polar Bear Pelt", "Raw Obsidiron Ore",
        "Sacrifice Totem", "Scalding Obsidiron Ingot",
        "Scorpion Shell", "Wolf Corpse", "Wolf Pelt",
    }},
    {"Flowers", {"Rose", "Tulip", "Sunflower", "Daisy"}},
}

local shapes = {
    "Square", "Circle", "Spiral", "Triangle",
    "Diamond", "Heart", "Cross", "Star", "Pentagon",
}

local function Position()
    local root = GetHRP()
    return root and (root.Position + root.CFrame.LookVector * 12) or Vector3.new(0, 3, 0)
end

local function Part(name, size, cf, color, parent)
    return CreateObj("Part", parent or previews, {
        Name = name,
        Size = size,
        CFrame = cf,
        Color = color,
        Anchored = true,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        Transparency = .25,
        Material = Enum.Material.Wood,
    })
end

local function Folder(name)
    local oldFolder = previews:FindFirstChild(name)
    if oldFolder then oldFolder:Destroy() end
    return CreateObj("Folder", previews, {Name = name})
end

local function BuildBase()
    local folder = Folder("Base")
    local p = Position()
    local size = Get("BaseSize", 30)
    local h = Get("FenceHeight", 6)
    local width = math.min(6, size / 3)
    local wood = C(132, 88, 48)

    Part("Back", Vector3.new(size, h, 1), CFrame.new(p + Vector3.new(0, 0, size / 2)), wood, folder)

    for _, sign in ipairs({-1, 1}) do
        Part("Side", Vector3.new(1, h, size), CFrame.new(p + Vector3.new(sign * size / 2, 0, 0)), wood, folder)
        Part("Front", Vector3.new((size - width) / 2, h, 1), CFrame.new(p + Vector3.new(sign * (size + width) / 4, 0, -size / 2)), wood, folder)
    end

    gatePosition = CFrame.new(p + Vector3.new(0, 0, -size / 2))
    gate = Part("Gate", Vector3.new(width, h, 1), gatePosition, C(105, 65, 35), folder)

    Notify("Local base preview created")
end

local function PolygonPoint(vertices, t)
    local n = #vertices
    local f = (t % 1) * n
    local i = math.floor(f) + 1
    return vertices[i]:Lerp(vertices[i % n + 1], f % 1)
end

local function ShapePoint(shape, t)
    local a = t * math.pi * 2
    if shape == "Circle" then
        return Vector2.new(math.cos(a), math.sin(a))
    elseif shape == "Spiral" then
        return Vector2.new(math.cos(a * 3) * t, math.sin(a * 3) * t)
    elseif shape == "Heart" then
        return Vector2.new(
            16 * math.sin(a) ^ 3 / 17,
            -(13 * math.cos(a) - 5 * math.cos(2 * a) - 2 * math.cos(3 * a) - math.cos(4 * a)) / 17
        )
    elseif shape == "Cross" then
        local v = {}
        local raw = {
            {-1, -.3}, {-.3, -.3}, {-.3, -1},
            {.3, -1}, {.3, -.3}, {1, -.3},
            {1, .3}, {.3, .3}, {.3, 1},
            {-.3, 1}, {-.3, .3}, {-1, .3},
        }
        for _, q in ipairs(raw) do
            table.insert(v, Vector2.new(q[1], q[2]))
        end
        return PolygonPoint(v, t)
    end

    local n = ({Square = 4, Triangle = 3, Diamond = 4, Star = 10, Pentagon = 5})[shape] or 4
    local vertices = {}
    for i = 0, n - 1 do
        local angle = i / n * math.pi * 2 - math.pi / 2
        if shape == "Square" then angle += math.pi / 4 end
        local radius = (shape == "Star" and i % 2 == 1) and .45 or 1
        table.insert(vertices, Vector2.new(math.cos(angle) * radius, math.sin(angle) * radius))
    end
    return PolygonPoint(vertices, t)
end

local function BuildGarden(treeMode)
    local folder = Folder(treeMode and "Trees" or "Garden")
    local shape = Get(treeMode and "Shape" or "GardenShape", "Circle")
    local count = math.clamp(math.floor(Get(treeMode and "Size" or "GardenSize", 20)), 1, 80)
    local spacing = Get(treeMode and "Spacing" or "GardenSpacing", 1)
    local origin = Get("Origin", "Center")
    local p = Position()

    if treeMode and origin == "Center" then
        p = Vector3.new(0, p.Y, 0)
    elseif treeMode and origin == "Last Planted" then
        p = lastPlanted or p
    end

    local radius = math.max(3, count * spacing / 6)
    local colors = {
        Rose = C(235, 50, 70),
        Tulip = C(245, 120, 195),
        Sunflower = C(255, 205, 40),
        Daisy = C(245, 245, 245),
    }
    local flower = Get("Flower", "Rose")
    local height = math.clamp(tonumber(Get("Height", 4)) or 4, 1, 30)

    for i = 1, count do
        local v = ShapePoint(shape, (i - 1) / count)
        local pos = p + Vector3.new(v.X * radius, 0, v.Y * radius)
        lastPlanted = pos

        if treeMode then
            Part("Trunk", Vector3.new(.7, height, .7), CFrame.new(pos + Vector3.new(0, height / 2, 0)), C(125, 80, 40), folder)
            local crown = Part("Crown", Vector3.new(3, 3, 3), CFrame.new(pos + Vector3.new(0, height + 1, 0)), C(45, 150, 65), folder)
            crown.Shape = Enum.PartType.Ball
        else
            Part("Stem", Vector3.new(.15, 1, .15), CFrame.new(pos), C(40, 150, 60), folder)
            local bud = Part(flower, Vector3.new(.65, .65, .65), CFrame.new(pos + Vector3.new(0, .65, 0)), colors[flower] or colors.Rose, folder)
            bud.Shape = Enum.PartType.Ball
        end
    end

    Notify("Local preview: " .. count .. " plants")
end

local originalTime = Lighting.ClockTime
local originalFog = Lighting.FogEnd
local originalBrightness = Lighting.Brightness

local function Weather(kind)
    local folder = Folder("Weather")
    if kind == "Clear" then return end

    local p = Part("Emitter", Vector3.new(45, 1, 45), CFrame.new(Position() + Vector3.new(0, 20, 0)), white, folder)
    p.Transparency = 1

    CreateObj("ParticleEmitter", p, {
        Rate = kind == "Rain" and 120 or 45,
        Lifetime = NumberRange.new(2, 4),
        Speed = NumberRange.new(5, 12),
        EmissionDirection = Enum.NormalId.Bottom,
        Acceleration = Vector3.new(0, -8, 0),
        Size = NumberSequence.new(kind == "Rain" and .1 or .3),
        Color = ColorSequence.new(white),
    })
end

local function ApplyAppearance()
    win.BackgroundColor3 = BaseColor()
    outline.Color = Accent()
    scale.Scale = Get("Scale", .9)
    background.ImageTransparency = Get("Transparency", .65)

    local id = tostring(Get("Background", ""))
    if id:match("^%d+$") then
        id = "rbxassetid://" .. id
    end
    background.Image = id:match("^rbxassetid://%d+$") and id or ""

    local decor = {
        Cars = "🏎", Sakura = "🌸", Flowers = "🌷",
        Love = "♥", Forest = "🌲", Winter = "❄",
        Space = "★", Gamer = "◆", Fire = "🔥",
    }
    local symbol = decor[state.Theme] or ""
    decorations.Text = string.rep(symbol .. "     ", 24)
    decorations.TextColor3 = Accent()
end

----------------------------------------------------------------------
-- ВІДМАЛЬОВКА ВКЛАДОК
----------------------------------------------------------------------
local statsLabel
local startTime = os.clock()
local frames = 0
local elapsed = 0
local dragging

render = function()
    ClosePopup()
    activeSlider = nil
    body.ScrollingEnabled = true

    Clear(side)
    Clear(body)
    Layout(side, 5)
    Layout(body, 9)

    body.CanvasPosition = Vector2.new()
    statsLabel = nil

    local lang = table.find(languages, state.Language) or 1

    for i, name in ipairs(tabs) do
        local b = Button(side, translations[lang][i])
        b.Size = UDim2.new(.97, 0, 0, 36)
        b.LayoutOrder = i
        b.BackgroundColor3 = (i == current)
            and Accent():Lerp(BaseColor(), .65)
            or BaseColor():Lerp(white, .1)

        b.Activated:Connect(function()
            current = i
            render()
        end)
    end

    local tab = tabs[current]

    if tab == "Home" then
        Section("NightWanderer")
        Info("Creator", "Roblox: @grincin3")
        Info("Telegram", "99 ночей")
        Info("TikTok", "Night Wanderer")
        Info("YouTube", "Night Wanderer")
        Info("Version", "V4.0 | Safe Startup Build")

        Section("New Update")
        Info("New Features", "Base Builder, Garden, Inventory, World")
        Info("Preview Mode", "Local demonstration for your own game")

    elseif tab == "Main" then
        Section("Combat Aura")
        Toggle("Kill Aura")
        Slider("Kill Aura Range", "KRange", 0, 150, 100)
        Toggle("Gun Aura")
        Slider("Gun Aura Range", "GRange", 10, 500, 150)

        Section("Tree Aura")
        Slider("Chop Aura Range", "ChopRange", 0, 150, 100)
        Dropdown("Tree Type", "TreeType", {"Small Tree", "Snowy Small Tree", "TreeBig1", "TreeBig2", "TreeBig3"}, nil, true)
        Toggle("Tree Aura")

        Section("Creature Control")
        for _, n in ipairs({"Deer", "Owl", "Ram", "Cat"}) do
            Toggle("Auto Stun " .. n)
        end

        Section("Survival")
        Action("Godmode", function()
            local h = GetHum()
            if h then h.Health = h.MaxHealth; Notify("Health restored") end
        end)
        Toggle("Anti Hit")

        Section("General Automation")
        Dropdown("Select Auto", "AutoTypes", {"Collect Coins", "Collect Flowers", "Plants Seed Box", "Collect Ammo", "Collect Diamond", "Plants Tree", "Auto Day"}, nil, true)
        Toggle("Auto")
        Toggle("Auto Revive Team(bandage)")
        Toggle("Auto Grab Children")

        Section("Resource Processing")
        Dropdown("Choose Fuel", "AutoFuelTypes", {"Log", "Coal", "Oil Barrel", "Fuel Canister", "Biofuel"}, nil, true)
        Toggle("Auto Fuel")
        Toggle("Auto Cook")
        Dropdown("Choose Scrapper", "Scrapper", {"Log", "Chair", "Broken Fan", "Sheet Metal", "Bolt", "Metal Chair", "Broken Microwave", "Old Car Engine", "Old Radio"}, nil, true)
        Toggle("Auto Scrapper")
        Toggle("Auto Sacrifice")

        Section("Hunger")
        Dropdown("Select Food to Fill Hunger", "HungerFood", {"Carrot", "Berry", "Cooked Morsel", "Cooked Steak"}, "Carrot")
        Slider("Hunger Threshold", "Hunger", 0, 200, 100)
        Toggle("Auto Eat")

        Section("Minigames")
        Toggle("Instant Catch Fish")
        Toggle("Instant Taming Minigame")
        Action("Instant Complete 3 Minigame Maze")

        Section("Chest Tools")
        Dropdown("Choose Chest To Teleport", "Chest", {"None", "Alien Chest (1)"}, "None")
        Action("Reset Chest List")
        Action("Teleport To Chest")
        Action("Open All Chests")
        Toggle("Auto Open All Chests")

    elseif tab == "Bring" then
        Section("Bring Settings")
        Dropdown("Drop Item To", "Drop", {"Player", "Campfire", "Scrapper"}, "Player")
        Dropdown("Bring Mode", "BringMode", {"Normal", "Fast"}, "Normal")
        Toggle("Admin Only Items")
        Action("Refresh Item Database", function() Notify("Item database refreshed") end)

        for _, cat in ipairs(categories) do
            local name = cat[1]
            Section(name)
            Dropdown("Select " .. name, "Bring_" .. name, cat[2], nil, true)
            Action("Bring " .. name, function()
                BringCategory(name, cat[2])
            end, "Bring selected " .. name .. " items (no NPCs)")
        end

    elseif tab == "Teleport" then
        Section("Locations")
        for _, name in ipairs({
            "Campfire", "Fish", "Skills Building",
            "Stronghold", "ToolWorkshop",
            "Sacrifice area", "Ice Temple",
            "Snow Clothing Shop",
            "Research Facility", "Research Outpost",
        }) do
            Action("Tp to " .. name, function()
                local cf = FindWorldCFrame(name)
                local hrp = GetHRP()
                if cf and hrp then
                    hrp.CFrame = cf + Vector3.new(0, 3, 0)
                    Notify("Teleported to " .. name)
                else
                    Notify("Location not found: " .. name)
                end
            end)
        end

        Section("Player Teleport")
        local names = {"None"}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player then table.insert(names, p.Name) end
        end
        Dropdown("Select Player", "Target", names, "None")
        Action("Tp to Selected Player", function()
            local targetName = Get("Target", "None")
            local targetPlr = Players:FindFirstChild(targetName)
            local tRoot = targetPlr and targetPlr.Character and targetPlr.Character:FindFirstChild("HumanoidRootPart")
            local myRoot = GetHRP()
            if tRoot and myRoot then
                myRoot.CFrame = tRoot.CFrame + Vector3.new(0, 3, 0)
                Notify("Teleported to " .. targetName)
            else
                Notify("Player not available")
            end
        end)

        Section("NPC Teleport")
        Dropdown("Select NPC", "NPC", {"None"}, "None")
        Action("Tp to NPC")
        Action("Refresh NPC List")

    elseif tab == "Local Player" then
        Section("Movement")
        Slider("Set WalkSpeed", "WalkSpeed", 27, 430, 27, 1, function(v)
            local h = GetHum()
            if h then h.WalkSpeed = v end
        end)
        Toggle("Auto WalkSpeed")
        Slider("Set JumpPower", "JumpPower", 27, 320, 27, 1, function(v)
            local h = GetHum()
            if h then h.UseJumpPower = true; h.JumpPower = v end
        end)
        Toggle("Auto JumpPower")
        Slider("Set Fly Speed", "FlySpeed", 30, 500, 100)
        Toggle("Fly Toggle", "Fly Toggle", false, function(v)
            if v then StartFly() else StopFly() end
        end)
        Toggle("Noclip")

    elseif tab == "Misc" then
        Section("Player Trap")
        Info("How to use", "Own game test interface")
        Dropdown("Choose player", "TrapPlayer", {"None"}, "None")
        Toggle("Kill player")

        Section("Fun")
        Info("Soon", "Coming soon")

        Section("World & Performance")
        Action("Hide Big Trees")
        Action("Bring Anvil to Workshop")
        Toggle("Ultra Clean Mode")

        Toggle("Full Bright", "FullBright", false, function(v)
            Lighting.Brightness = v and 3 or originalBrightness
        end)
        Toggle("No Fog", "NoFog", false, function(v)
            Lighting.FogEnd = v and 100000 or originalFog
        end)
        Toggle("Anti Void")
        Toggle("Instant Proximity Prompt")
        Toggle("Expand Map")
        Toggle("Anti AFK")

    elseif tab == "Tree" then
        Section("Tree Visuals")
        Toggle("Tree Health Bar")

        Section("Tree Builder")
        Dropdown("Shape", "Shape", shapes, "Circle")
        Slider("Spacing", "Spacing", 1, 100, 1)
        Slider("Size", "Size", 1, 80, 20)
        Input("Height", "Height", 4, true)
        Dropdown("Speed", "TreeSpeed", {"Instant", "Fast", "Normal", "Slow"}, "Instant")
        Dropdown("Origin", "Origin", {"Center", "Player", "Last Planted"}, "Center")
        Toggle("Showcase plant")

        Action("Build Plant (Inf Tree)", function()
            BuildGarden(true)
        end, "Local shape preview - maximum 80 trees")

        Action("Clear Tree Preview", function()
            Folder("Trees")
        end)

    elseif tab == "Base Builder" then
        Section("Base Settings")
        Slider("Base Size", "BaseSize", 10, 100, 30)
        Slider("Fence Height", "FenceHeight", 2, 20, 6)

        Action("Build Base", BuildBase, "Create a local wooden fence preview")
        Action("Open Gate", function()
            if gate and gate.Parent and gatePosition then
                gate.CFrame = gatePosition + Vector3.new(0, gate.Size.Y + 1, 0)
            end
        end)
        Action("Close Gate", function()
            if gate and gate.Parent and gatePosition then
                gate.CFrame = gatePosition
            end
        end)
        Action("Remove Base", function()
            Folder("Base")
            gate = nil
        end)

    elseif tab == "Garden" then
        Section("Garden Builder")
        Dropdown("Flower Type", "Flower", {"Rose", "Tulip", "Sunflower", "Daisy"}, "Rose")
        Dropdown("Shape", "GardenShape", shapes, "Circle")
        Slider("Spacing", "GardenSpacing", 1, 20, 1)
        Slider("Amount", "GardenSize", 1, 80, 20)

        Action("Plant Flowers", function()
            BuildGarden(false)
        end)
        Action("Preview Acorn", function()
            local folder = Folder("Acorn")
            local p = Part("Acorn", Vector3.new(.7, .7, .7), CFrame.new(Position()), C(140, 85, 35), folder)
            p.Shape = Enum.PartType.Ball
        end)
        Action("Clear Garden", function()
            Folder("Garden")
            Folder("Acorn")
        end)

    elseif tab == "Inventory" then
        Section("Inventory Search")
        Input("Search", "Search", "", false)
        local query = string.lower(Get("Search", ""))

        Action("Refresh Inventory", function()
            render()
        end)

        local count = 0
        local backpack = player:FindFirstChild("Backpack")
        for _, container in ipairs({backpack or player, player.Character or player}) do
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") and string.find(string.lower(item.Name), query, 1, true) then
                    Info(item.Name, "Tool")
                    count += 1
                end
            end
        end
        Info("Items found", tostring(count))

        Section("Catalog Preview")
        for _, cat in ipairs(categories) do
            Dropdown(cat[1], "Catalog_" .. cat[1], cat[2], nil, true)
        end

    elseif tab == "World" then
        Section("Time & Weather")
        Dropdown("Time of Day", "Time", {"Morning", "Day", "Evening", "Night"}, "Day", false, function(v)
            Lighting.ClockTime = ({Morning = 7, Day = 12, Evening = 18, Night = 0})[v] or 12
        end)
        Dropdown("Weather", "Weather", {"Clear", "Rain", "Snow"}, "Clear", false, Weather)
        Slider("Brightness", "Brightness", 0, 5, 2, .1, function(v)
            Lighting.Brightness = v
        end)
        Action("Restore Lighting", function()
            Lighting.ClockTime = originalTime
            Lighting.Brightness = originalBrightness
            Lighting.FogEnd = originalFog
            Weather("Clear")
        end)

    elseif tab == "Statistics" then
        Section("Live Statistics")
        local r, l = Row("FPS | Players | Session", 64)
        l.Size = UDim2.new(1, -20, 1, 0)
        statsLabel = l

        Section("Performance")
        Info("Device", "Touch and mouse supported")
        Info("Edition", "Safe startup build")

    elseif tab == "Settings" then
        Section("Config")
        Input("Config Name", "ConfigName", "", false)

        Action("Create Config", function()
            local name = Get("ConfigName", "")
            if name == "" then return end
            state.SelectedConfig = name
            configs[name] = SafeCloneTable(state)
            Notify("Session config created")
            render()
        end)

        local names = {"-- no configs --"}
        for name in pairs(configs) do
            table.insert(names, name)
        end

        Dropdown("Select Config", "SelectedConfig", names, "-- no configs --")
        Toggle("Auto Load Config", "AutoLoad")
        Toggle("Auto Save Config", "AutoSave")

        Action("Load Config", function()
            local cfg = configs[state.SelectedConfig]
            if cfg then
                state = SafeCloneTable(cfg)
                ApplyAppearance()
                render()
                Notify("Config loaded")
            end
        end)

        Action("Overwrite Config", function()
            local name = state.SelectedConfig
            if configs[name] then
                configs[name] = SafeCloneTable(state)
                Notify("Config updated")
            end
        end)

        Action("Delete Config", function()
            local name = state.SelectedConfig
            if name then configs[name] = nil end
            state.SelectedConfig = "-- no configs --"
            render()
        end)

        Action("Refresh Config List", function()
            render()
        end)

        Info("Storage", "Session only")

        Section("Interface")
        Dropdown("Toggle UI Key", "UIKey", {"RightShift", "LeftShift", "F4", "Insert"}, "RightShift")
        Slider("UI Scale", "Scale", .5, 1.2, .9, .05, function(v)
            scale.Scale = v
        end)
        Toggle("Notifications", "Notifications", true)
        Action("Center Window", function()
            win.Position = UDim2.fromScale(.5, .5)
        end)
        Dropdown("Language", "Language", languages, "English", false, function()
            render()
        end)

        Section("Appearance")
        Dropdown("Select Theme", "Theme", themeNames, "Amber")
        Action("Apply Theme", function()
            ApplyAppearance()
            render()
        end)
        Input("Background ID", "Background", "", false, ApplyAppearance)
        Slider("Background Transparency", "Transparency", 0, 1, .65, .05, function(v)
            background.ImageTransparency = v
        end)
        Action("Restore Default Background", function()
            state.Background = ""
            state.Transparency = .65
            ApplyAppearance()
            render()
        end)

        Section("Custom Design")
        Toggle("RGB Border", "RGB")
        Toggle("Animated Decorations", "Animation")
        Action("Reset Appearance", function()
            state.Theme = "Amber"
            state.Scale = .9
            state.Background = ""
            state.RGB = false
            state.Animation = false
            ApplyAppearance()
            render()
        end)

        Section("About")
        Info("NightWanderer HUB V4.0", "Created by NightWanderer")
        Info("Safe Startup Build", "UI, movement, preview and settings")
    end

    ApplyAppearance()
end

----------------------------------------------------------------------
-- ВВІД ТА ЦИКЛИ
----------------------------------------------------------------------
local function Pointer(input)
    return input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1
end

local function Matches(input, p)
    return input == p or (
        p.UserInputType == Enum.UserInputType.MouseButton1
        and input.UserInputType == Enum.UserInputType.MouseMovement
    )
end

header.InputBegan:Connect(function(input)
    if Pointer(input) then
        ClosePopup()
        dragging = {
            pointer = input,
            position = input.Position,
            origin = win.Position,
        }
    end
end)

local inputChanged = UIS.InputChanged:Connect(function(input)
    if activeSlider then
        if Matches(input, activeSlider.pointer) then
            activeSlider.move(input.Position.X)
        end
    elseif dragging and Matches(input, dragging.pointer) then
        local d = input.Position - dragging.position
        local o = dragging.origin
        win.Position = UDim2.new(o.X.Scale, o.X.Offset + d.X, o.Y.Scale, o.Y.Offset + d.Y)
    end
end)

local inputEnded = UIS.InputEnded:Connect(function(input)
    if activeSlider and input == activeSlider.pointer then
        activeSlider = nil
        body.ScrollingEnabled = true
    end
    if dragging and input == dragging.pointer then
        dragging = nil
    end
end)

local keyConnection = UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode.Name == Get("UIKey", "RightShift") then
        if win.Visible then
            Hide()
        else
            ShowWindow()
        end
    end
end)

local steppedConnection = Run.Stepped:Connect(function()
    local c = player.Character
    if not c then return end
    if Get("Noclip", false) then
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then
                p.CanCollide = false
            end
        end
    end
end)

local renderConnection = Run.RenderStepped:Connect(function(dt)
    frames += 1
    elapsed += dt

    local h = GetHum()
    local hrp = GetHRP()

    if h then
        h.WalkSpeed = math.clamp(tonumber(Get("WalkSpeed", 27)) or 27, 27, 430)
        h.UseJumpPower = true
        h.JumpPower = math.clamp(tonumber(Get("JumpPower", 27)) or 27, 27, 320)
    end

    if Get("Fly Toggle", false) and hrp and flyBV and flyBG then
        local cam = Workspace.CurrentCamera
        if cam then
            local dir = Vector3.zero
            if UIS:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end

            local spd = math.clamp(tonumber(Get("FlySpeed", 100)) or 100, 30, 500)
            flyBV.Velocity = (dir.Magnitude > 0) and (dir.Unit * spd) or Vector3.zero
            flyBG.CFrame = cam.CFrame
        end
    end

    if state.RGB then
        outline.Color = Color3.fromHSV(os.clock() % 5 / 5, .9, 1)
    else
        outline.Color = Accent()
    end

    if state.Animation then
        decorations.Rotation = math.sin(os.clock()) * 4
    else
        decorations.Rotation = 0
    end

    if elapsed >= 1 then
        local fps = math.floor(frames / elapsed)
        if statsLabel and statsLabel.Parent then
            statsLabel.Text = "FPS: " .. fps
                .. "   |   Players: " .. #Players:GetPlayers()
                .. "\nSession: " .. math.floor(os.clock() - startTime) .. " sec"
        end
        frames = 0
        elapsed = 0
    end
end)

gui.Destroying:Connect(function()
    StopFly()
    inputChanged:Disconnect()
    inputEnded:Disconnect()
    keyConnection:Disconnect()
    steppedConnection:Disconnect()
    renderConnection:Disconnect()
    charConnection:Disconnect()
    previews:Destroy()
end)

local okRender, errRender = pcall(render)
if not okRender then
    warn("NightWanderer V4 render error: " .. tostring(errRender))
else
    ShowWindow()
    Notify("NightWanderer HUB V4.0 started")
    print("NightWanderer HUB V4.0 started")
end
