-- NightWanderer HUB V4.1 - Safe Startup Build

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Run = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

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
    Theme = "Gengar",
    Language = "English",
    Scale = 0.9,
    Background = "",
    Transparency = 0.65,
    Notifications = true,
    UIKey = "RightShift",
    WalkSpeed = 16,
    JumpPower = 50,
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

local CONFIG_FILE = "NightWandererV4_configs.json"
local canFS = typeof(writefile) == "function"
    and typeof(readfile) == "function"
    and typeof(isfile) == "function"

local function SaveConfigs()
    if not canFS then return end
    pcall(function()
        writefile(CONFIG_FILE, HttpService:JSONEncode({
            configs = configs,
            autoload = (state.AutoLoad and state.SelectedConfig) or nil,
        }))
    end)
end

local function LoadConfigs()
    if not canFS then return end
    pcall(function()
        if not isfile(CONFIG_FILE) then return end
        local data = HttpService:JSONDecode(readfile(CONFIG_FILE))
        if type(data) ~= "table" then return end
        for name, cfg in pairs(data.configs or {}) do
            if type(cfg) == "table" then configs[name] = cfg end
        end
        local auto = data.autoload
        if auto and configs[auto] then
            for k, v in pairs(configs[auto]) do state[k] = v end
            state["Fly Toggle"] = false
        end
    end)
end

LoadConfigs()

local themes = {
    Gengar = {30, 16, 48, 172, 98, 255, 255, 64, 100},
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
    "Gengar", "Amber", "Cars", "Sakura", "Flowers",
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
    local c = o:FindFirstChildOfClass("UICorner")
    if c then
        c.CornerRadius = UDim.new(0, n or 9)
        return
    end
    CreateObj("UICorner", o, {
        CornerRadius = UDim.new(0, n or 9),
    })
end

local function Accent()
    local t = themes[state.Theme] or themes.Amber
    return C(t[4], t[5], t[6])
end

local function Accent2()
    local t = themes[state.Theme] or themes.Amber
    if t[7] then return C(t[7], t[8], t[9]) end
    return Accent():Lerp(white, .4)
end

local function BaseColor()
    local t = themes[state.Theme] or themes.Amber
    return C(t[1], t[2], t[3])
end

local function WinColor()
    return BaseColor():Lerp(C(0, 0, 0), .38)
end

local function Tween(o, t, props)
    pcall(function()
        TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
    end)
end

local function GengarFace(parent)
    local z = (parent.ZIndex or 1) + 1
    local function eye(x, rot)
        local e = CreateObj("Frame", parent, {
            AnchorPoint = Vector2.new(.5, .5),
            Position = UDim2.fromScale(x, .4),
            Size = UDim2.fromScale(.24, .13),
            BackgroundColor3 = C(255, 60, 95),
            BorderSizePixel = 0,
            Rotation = rot,
            ZIndex = z,
        })
        Round(e, 4)
        return e
    end
    local e1, e2 = eye(.3, 22), eye(.7, -22)
    local mouth = CreateObj("Frame", parent, {
        AnchorPoint = Vector2.new(.5, .5),
        Position = UDim2.fromScale(.5, .69),
        Size = UDim2.fromScale(.62, .16),
        BackgroundColor3 = C(250, 250, 250),
        BorderSizePixel = 0,
        ZIndex = z,
    })
    Round(mouth, 8)
    return e1, e2, mouth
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
    BackgroundColor3 = WinColor(),
    BorderSizePixel = 0,
    Visible = true,
})
Round(win, 14)

local sizeLimit = CreateObj("UISizeConstraint", win, {
    MaxSize = Vector2.new(820, 520),
    MinSize = Vector2.new(300, 220),
})

local winGradient = CreateObj("UIGradient", win, {
    Rotation = 135,
    Color = ColorSequence.new(C(255, 255, 255), Accent():Lerp(white, .55)),
})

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
        AutoButtonColor = false,
        ZIndex = 4,
    })
    Round(b, 8)

    local st = CreateObj("UIStroke", b, {
        Color = Accent(),
        Thickness = 1.2,
        Transparency = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
    b.MouseEnter:Connect(function() Tween(st, .12, {Transparency = .3}) end)
    b.MouseLeave:Connect(function() Tween(st, .12, {Transparency = 1}) end)
    return b
end

local logo = CreateObj("Frame", win, {
    Position = UDim2.fromOffset(12, 6),
    Size = UDim2.fromOffset(32, 32),
    BackgroundColor3 = Accent(),
    BorderSizePixel = 0,
    ZIndex = 4,
})
Round(logo, 10)
CreateObj("UIGradient", logo, {
    Rotation = 45,
    Color = ColorSequence.new(C(255, 255, 255), C(165, 165, 165)),
})
GengarFace(logo)

local header = Text(win, 'NightWanderer <font size="12" color="rgb(150,150,165)">HUB  •  V4.1</font>', 18)
header.RichText = true
header.Font = Enum.Font.GothamBold
header.Size = UDim2.new(1, -190, 0, 44)
header.Position = UDim2.fromOffset(54, 0)
header.Active = true

local accentBar = CreateObj("Frame", win, {
    Position = UDim2.fromOffset(14, 45),
    Size = UDim2.new(1, -28, 0, 2),
    BackgroundColor3 = Accent(),
    BorderSizePixel = 0,
    ZIndex = 3,
})
accentBar.BackgroundColor3 = C(255, 255, 255)
local accentGrad = CreateObj("UIGradient", accentBar, {
    Color = ColorSequence.new(Accent(), Accent2()),
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(1, .55),
    }),
})

local function Dot(txt, x, color)
    local b = Button(win, txt)
    b.Size = UDim2.fromOffset(26, 26)
    b.Position = UDim2.new(1, x, 0, 9)
    b.BackgroundColor3 = color
    b.TextColor3 = C(25, 25, 30)
    b.TextSize = 15
    b.Font = Enum.Font.GothamBold
    Round(b, 13)
    return b
end

local close = Dot("×", -38, C(255, 95, 87))
local full = Dot("+", -70, C(40, 200, 64))
local mini = Dot("–", -102, C(255, 189, 46))

local nw = Button(gui, "NW")
nw.Size = UDim2.fromOffset(54, 54)
nw.Position = UDim2.fromScale(.03, .45)
nw.BackgroundColor3 = Accent()
nw.Text = ""
Round(nw, 27)
nw.Visible = false
nw.ZIndex = 100
GengarFace(nw)

local side = CreateObj("ScrollingFrame", win, {
    Position = UDim2.fromOffset(8, 54),
    Size = UDim2.new(.27, -10, 1, -62),
    BackgroundColor3 = C(0, 0, 0),
    BackgroundTransparency = .6,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Accent(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(),
    ZIndex = 2,
})
Round(side, 14)
CreateObj("UIPadding", side, {
    PaddingTop = UDim.new(0, 6),
    PaddingBottom = UDim.new(0, 6),
    PaddingLeft = UDim.new(0, 6),
    PaddingRight = UDim.new(0, 6),
})

local body = CreateObj("ScrollingFrame", win, {
    Position = UDim2.new(.28, 0, 0, 54),
    Size = UDim2.new(.72, -8, 1, -62),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = Accent(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(),
    ZIndex = 2,
})
CreateObj("UIPadding", body, {
    PaddingTop = UDim.new(0, 2),
    PaddingBottom = UDim.new(0, 6),
    PaddingLeft = UDim.new(0, 2),
    PaddingRight = UDim.new(0, 4),
})

local ghosts = {}
for i = 1, 8 do
    local lab = CreateObj("TextLabel", win, {
        Size = UDim2.fromOffset(28, 28),
        BackgroundTransparency = 1,
        Text = (i % 2 == 0) and "👻" or "✦",
        TextSize = 18 + (i * 5) % 12,
        TextTransparency = .78,
        TextColor3 = Accent(),
        ZIndex = 1,
    })
    ghosts[i] = {label = lab, x = (i * .137) % 1, speed = .02 + ((i * 7) % 5) * .008, off = i * .17}
end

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
local toastStroke = CreateObj("UIStroke", toast, {
    Color = Accent(),
    Thickness = 1.5,
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
})

local toastID = 0

local function Notify(txt)
    if not state.Notifications then return end
    toastID += 1
    local id = toastID
    toast.Text = tostring(txt)
    toast.Position = UDim2.fromScale(.15, -.06)
    toast.Visible = true
    Tween(toast, .25, {Position = UDim2.fromScale(.15, .03)})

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
    scale.Scale = (tonumber(state.Scale) or .9) * .92
    Tween(scale, .2, {Scale = tonumber(state.Scale) or .9})
end

mini.Activated:Connect(Hide)
close.Activated:Connect(Hide)
nw.Activated:Connect(ShowWindow)

local fullscreen = false

full.Activated:Connect(function()
    fullscreen = not fullscreen
    sizeLimit.MaxSize = fullscreen and Vector2.new(4096, 4096) or Vector2.new(820, 520)
    win.Size = fullscreen
        and UDim2.fromScale(.98, .94)
        or UDim2.fromScale(.86, .78)
end)

local function Clear(parent)
    for _, o in ipairs(parent:GetChildren()) do
        if not (o:IsA("UICorner") or o:IsA("UIPadding") or o:IsA("UIStroke")) then
            o:Destroy()
        end
    end
end

local function Section(name)
    section = CreateObj("Frame", body, {
        Size = UDim2.new(.98, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = BaseColor():Lerp(C(0, 0, 0), .2),
        BackgroundTransparency = .2,
        BorderSizePixel = 0,
        LayoutOrder = #body:GetChildren(),
        ZIndex = 2,
    })
    Round(section, 14)

    CreateObj("UIGradient", section, {
        Rotation = 120,
        Color = ColorSequence.new(C(255, 255, 255), Accent():Lerp(white, .62)),
    })

    CreateObj("UIStroke", section, {
        Color = Accent(),
        Transparency = .78,
        Thickness = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })

    CreateObj("UIPadding", section, {
        PaddingTop = UDim.new(0, 8),
        PaddingBottom = UDim.new(0, 9),
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
    })

    Layout(section, 6)

    local h = Button(section, name)
    h.Size = UDim2.new(1, 0, 0, 34)
    h.BackgroundTransparency = 1
    h.TextColor3 = Accent()
    h.Font = Enum.Font.GothamBold
    h.TextSize = 15
    h.TextXAlignment = Enum.TextXAlignment.Left
    CreateObj("UIPadding", h, {PaddingLeft = UDim.new(0, 14)})

    local mark = CreateObj("Frame", h, {
        Position = UDim2.new(0, -14, .5, -8),
        Size = UDim2.fromOffset(4, 16),
        BackgroundColor3 = Accent2(),
        BorderSizePixel = 0,
        ZIndex = 5,
    })
    Round(mark, 2)

    local chev = Text(h, "▾", 16)
    chev.Position = UDim2.new(1, -26, 0, 0)
    chev.Size = UDim2.new(0, 22, 1, 0)
    chev.TextXAlignment = Enum.TextXAlignment.Center
    chev.TextColor3 = Accent()
    chev.ZIndex = 5

    local collapsed = false
    local this = section

    h.Activated:Connect(function()
        collapsed = not collapsed
        chev.Text = collapsed and "▸" or "▾"

        for _, o in ipairs(this:GetChildren()) do
            if o:IsA("GuiObject") and o ~= h then
                o.Visible = not collapsed
            end
        end
    end)
end

local function Row(name, height)
    local r = CreateObj("Frame", section, {
        Size = UDim2.new(1, 0, 0, height or 44),
        BackgroundColor3 = BaseColor():Lerp(white, .1),
        BackgroundTransparency = .35,
        BorderSizePixel = 0,
        LayoutOrder = #section:GetChildren(),
        ZIndex = 3,
    })
    Round(r, 11)

    CreateObj("UIStroke", r, {
        Color = white,
        Transparency = .93,
        Thickness = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })

    local label = Text(r, name, 14)
    label.Position = UDim2.fromOffset(12, 0)
    label.Size = UDim2.new(.58, -12, 1, 0)

    return r, label
end

local function Info(name, description)
    local r, l = Row(name, 56)
    l.Size = UDim2.new(1, -24, 0, 24)
    l.Position = UDim2.fromOffset(12, 3)
    l.Font = Enum.Font.GothamBold

    local d = Text(r, description, 12)
    d.Position = UDim2.fromOffset(12, 26)
    d.Size = UDim2.new(1, -24, 0, 28)
    d.TextColor3 = C(160, 160, 172)
end

local function Action(name, fn, description)
    local r, l = Row(name, description and 58 or 44)
    l.Size = UDim2.new(1, -52, 1, 0)

    if description then
        l.Size = UDim2.new(1, -52, 0, 26)
        l.Position = UDim2.fromOffset(12, 2)
        local d = Text(r, description, 11)
        d.Position = UDim2.fromOffset(12, 27)
        d.Size = UDim2.new(1, -52, 0, 30)
        d.TextColor3 = C(160, 160, 172)
    end

    local b = Button(r, "›")
    b.Size = UDim2.fromOffset(28, 28)
    b.Position = UDim2.new(1, -38, .5, -14)
    b.TextColor3 = Accent()
    b.TextSize = 22
    b.Font = Enum.Font.GothamBold
    b.BackgroundColor3 = Accent()
    b.BackgroundTransparency = .82
    Round(b, 14)

    local hit = CreateObj("TextButton", r, {
        Size = UDim2.fromScale(1, 1),
        Text = "",
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        ZIndex = 6,
    })

    hit.MouseEnter:Connect(function()
        Tween(r, .12, {BackgroundTransparency = .12})
        Tween(b, .12, {BackgroundTransparency = .55})
    end)
    hit.MouseLeave:Connect(function()
        Tween(r, .12, {BackgroundTransparency = .35})
        Tween(b, .12, {BackgroundTransparency = .82})
    end)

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
        Tween(track, .15, {BackgroundColor3 = enabled and Accent() or C(68, 70, 80)})
        Tween(knob, .15, {Position = enabled and UDim2.fromOffset(23, 2) or UDim2.fromOffset(2, 2)})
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
    number.TextColor3 = Accent()
    number.Font = Enum.Font.GothamBold

    local track = Button(r, "")
    track.Position = UDim2.new(.67, 0, .5, -3)
    track.Size = UDim2.new(.28, 0, 0, 6)
    track.BackgroundColor3 = C(62, 64, 74)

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
    CreateObj("UIStroke", knob, {
        Color = Accent(),
        Thickness = 2,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })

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
    b.BackgroundColor3 = Accent():Lerp(C(28, 28, 34), .72)
    b.TextSize = 13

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

    b.Text = Caption() .. "  ▾"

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
            BackgroundColor3 = BaseColor():Lerp(C(0, 0, 0), .3),
            BorderSizePixel = 0,
            ScrollBarThickness = 4,
            ScrollBarImageColor3 = Accent(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(),
            ZIndex = 110,
        })

        Round(popup, 12)
        CreateObj("UIStroke", popup, {
            Color = Accent(),
            Transparency = .45,
            Thickness = 1.5,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
        Layout(popup, 3)

        for _, item in ipairs(options) do
            local opt = Button(popup, item)
            opt.Size = UDim2.new(1, -6, 0, 33)
            opt.ZIndex = 111
            opt.BackgroundColor3 = BaseColor():Lerp(white, .1)

            if multi and type(state[key]) == "table" and table.find(state[key], item) then
                opt.Text = "✓ " .. item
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
                            local txt = o.Text:gsub("^✓ ", "")
                            o.Text = table.find(list, txt) and ("✓ " .. txt) or txt
                        end
                    end
                else
                    Set(key, item)
                    ClosePopup()
                end

                b.Text = Caption() .. "  ▾"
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
        BackgroundColor3 = C(26, 26, 33),
        TextColor3 = white,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        Text = tostring(Get(key, default)),
        ClearTextOnFocus = false,
        ZIndex = 5,
    })
    Round(field, 8)
    CreateObj("UIStroke", field, {
        Color = Accent(),
        Transparency = .55,
        Thickness = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })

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

local function MoveItems(names, destCF, limit)
    local wanted = {}
    for _, n in ipairs(names) do
        wanted[string.lower(tostring(n))] = true
    end

    local moved = 0
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if wanted[string.lower(obj.Name)]
        and not IsLivingOrNPC(obj)
        and not obj:IsDescendantOf(previews) then
            local offset = Vector3.new(math.random(-2, 2), 1.5 + (moved % 4) * 0.35, math.random(-2, 2))
            if obj:IsA("BasePart") and not obj.Anchored then
                moved += 1
                pcall(function() obj.CFrame = destCF + offset end)
            elseif obj:IsA("Model") then
                local root = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
                if root and not root.Anchored then
                    moved += 1
                    pcall(function() obj:PivotTo(destCF + offset) end)
                end
            end
            if limit and moved >= limit then break end
        end
    end
    return moved
end

local function BringCategory(catName, items)
    local hrp = GetHRP()
    if not hrp then
        Notify("Character not found")
        return
    end

    local selected = state["Bring_" .. catName]
    local targetList = (type(selected) == "table" and #selected > 0) and selected or items

    local destCF = hrp.CFrame
    local dropTo = Get("Drop", "Player")
    if dropTo == "Campfire" then
        destCF = FindWorldCFrame("Campfire") or FindWorldCFrame("MainFire") or destCF
    elseif dropTo == "Scrapper" then
        destCF = FindWorldCFrame("Scrapper") or FindWorldCFrame("Grinder") or destCF
    end

    local moved = MoveItems(targetList, destCF)
    Notify(catName .. ": moved " .. moved)
end

local flyUp, flyDown = false, false
local flyPad = CreateObj("Frame", gui, {
    AnchorPoint = Vector2.new(1, .5),
    Position = UDim2.new(1, -14, .5, 0),
    Size = UDim2.fromOffset(56, 116),
    BackgroundTransparency = 1,
    Visible = false,
    ZIndex = 90,
})
local upBtn = Button(flyPad, "▲")
upBtn.Size = UDim2.fromOffset(56, 54)
upBtn.ZIndex = 91
local downBtn = Button(flyPad, "▼")
downBtn.Size = UDim2.fromOffset(56, 54)
downBtn.Position = UDim2.fromOffset(0, 62)
downBtn.ZIndex = 91
upBtn.MouseButton1Down:Connect(function() flyUp = true end)
upBtn.MouseButton1Up:Connect(function() flyUp = false end)
upBtn.MouseLeave:Connect(function() flyUp = false end)
downBtn.MouseButton1Down:Connect(function() flyDown = true end)
downBtn.MouseButton1Up:Connect(function() flyDown = false end)
downBtn.MouseLeave:Connect(function() flyDown = false end)

local flyBV, flyBG
local function StopFly()
    Set("Fly Toggle", false)
    flyPad.Visible = false
    flyUp, flyDown = false, false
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
    flyPad.Visible = true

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
    win.BackgroundColor3 = WinColor()
    outline.Color = Accent()
    accentBar.BackgroundColor3 = white
    toastStroke.Color = Accent()
    logo.BackgroundColor3 = Accent()
    nw.BackgroundColor3 = Accent()
    side.ScrollBarImageColor3 = Accent()
    body.ScrollBarImageColor3 = Accent()
    winGradient.Color = ColorSequence.new(C(255, 255, 255), Accent():Lerp(white, .55))
    accentGrad.Color = ColorSequence.new(Accent(), Accent2())
    for i, g in ipairs(ghosts) do
        g.label.TextColor3 = Accent()
        g.label.Text = (state.Theme == "Gengar" and i % 2 == 0) and "👻" or "✦"
    end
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
        Space = "★", Gamer = "◆", Fire = "🔥", Gengar = "👻",
    }
    local symbol = decor[state.Theme] or ""
    decorations.Text = string.rep(symbol .. "     ", 24)
    decorations.TextColor3 = Accent()
end

----------------------------------------------------------------------
-- ВІДМАЛЬОВКА ВКЛАДОК
----------------------------------------------------------------------
----------------------------------------------------------------------
-- ФУНКЦІЇ (АУРИ, АВТО, ESP, ПОДІЇ)
----------------------------------------------------------------------
local connections = {}
local function Track(c)
    table.insert(connections, c)
    return c
end

local originalAmbient = Lighting.Ambient
local originalOutdoor = Lighting.OutdoorAmbient
local originalShadows = Lighting.GlobalShadows

local function SetFullBright(on)
    Lighting.Brightness = on and 3 or originalBrightness
    Lighting.Ambient = on and C(200, 200, 200) or originalAmbient
    Lighting.OutdoorAmbient = on and C(200, 200, 200) or originalOutdoor
end

local warnedPrompt = false
local function Fire(prompt)
    if typeof(fireproximityprompt) == "function" then
        local ok = pcall(fireproximityprompt, prompt)
        return ok
    end
    if not warnedPrompt then
        warnedPrompt = true
        Notify("Your executor has no fireproximityprompt")
    end
    return false
end

local function FirePrompts(model)
    local n = 0
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("ProximityPrompt") and Fire(d) then n += 1 end
    end
    return n
end

-- Proximity prompts cache
local promptCache = {}

local function SweepPrompts()
    for _, o in ipairs(Workspace:GetDescendants()) do
        if o:IsA("ProximityPrompt") then
            promptCache[o] = true
            if Get("Instant Proximity Prompt", false) then
                pcall(function() o.HoldDuration = 0 end)
            end
        end
    end
end

Track(Workspace.DescendantAdded:Connect(function(o)
    if o:IsA("ProximityPrompt") then
        promptCache[o] = true
        if Get("Instant Proximity Prompt", false) then
            pcall(function() o.HoldDuration = 0 end)
        end
    end
end))

local function PromptPos(pr)
    local par = pr.Parent
    if par and par:IsA("BasePart") then return par.Position end
    if par and par:IsA("Attachment") then return par.WorldPosition end
    local m = pr:FindFirstAncestorOfClass("Model")
    if m then return m:GetPivot().Position end
    return nil
end

local function PromptMatches(pr, keys)
    local par = pr.Parent
    local text = string.lower(
        pr.Name .. " " .. pr.ObjectText .. " " .. pr.ActionText .. " "
        .. (par and par.Name or "") .. " "
        .. (par and par.Parent and par.Parent.Name or "")
    )
    for _, k in ipairs(keys) do
        if string.find(text, k, 1, true) then return true end
    end
    return false
end

local autoKeywords = {
    ["Collect Coins"] = {"coin"},
    ["Collect Flowers"] = {"flower", "rose", "tulip", "sunflower", "daisy"},
    ["Plants Seed Box"] = {"seed"},
    ["Collect Ammo"] = {"ammo"},
    ["Collect Diamond"] = {"diamond"},
    ["Plants Tree"] = {"sapling", "acorn", "plant"},
}

local function IsSelected(key, name)
    local v = state[key]
    return type(v) == "table" and table.find(v, name) ~= nil
end

-- NPC / tree / chest caches
local npcCache, treeCache = {}, {}

local function RefreshNPCs()
    local list = {}
    for _, o in ipairs(Workspace:GetDescendants()) do
        if o:IsA("Humanoid") and o.Health > 0 then
            local m = o.Parent
            if m and m:IsA("Model") and not Players:GetPlayerFromCharacter(m) then
                local root = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
                if root then
                    table.insert(list, {model = m, root = root, hum = o})
                end
            end
        end
    end
    npcCache = list
    return list
end

local function RefreshTrees()
    local names = {}
    local all = {"Small Tree", "Snowy Small Tree", "TreeBig1", "TreeBig2", "TreeBig3"}
    local sel = state.TreeType
    for _, n in ipairs((type(sel) == "table" and #sel > 0) and sel or all) do
        names[n] = true
    end
    local list = {}
    for _, o in ipairs(Workspace:GetDescendants()) do
        if o:IsA("Model") and names[o.Name] then
            local part = o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart", true)
            if part then table.insert(list, {model = o, part = part}) end
        end
    end
    treeCache = list
end

local chestList, chestMap, chestScanned = {"None"}, {}, false
local function RefreshChests()
    chestList, chestMap = {"None"}, {}
    local n = 0
    for _, o in ipairs(Workspace:GetDescendants()) do
        if o:IsA("Model") and string.find(string.lower(o.Name), "chest", 1, true) and not IsLivingOrNPC(o) then
            n += 1
            local label = o.Name .. " (" .. n .. ")"
            chestMap[label] = o
            table.insert(chestList, label)
            if n >= 40 then break end
        end
    end
end

-- Swing the held tool at a position
local function Swing(pos)
    local hrp, h = GetHRP(), GetHum()
    if not hrp or not h then return end

    local char = player.Character
    local tool = char and char:FindFirstChildOfClass("Tool")
    if not tool then
        local bp = player:FindFirstChild("Backpack")
        tool = bp and bp:FindFirstChildOfClass("Tool")
        if tool then h:EquipTool(tool) end
    end
    if not tool then return end

    local flat = Vector3.new(pos.X, hrp.Position.Y, pos.Z)
    if (flat - hrp.Position).Magnitude > 0.5 then
        hrp.CFrame = CFrame.lookAt(hrp.Position, flat)
    end
    pcall(function() tool:Activate() end)
end

local function EatFood()
    local h = GetHum()
    if not h then return end
    local food = Get("HungerFood", "Carrot")
    local tool = (player.Character and player.Character:FindFirstChild(food))
        or (player:FindFirstChild("Backpack") and player.Backpack:FindFirstChild(food))
    if tool and tool:IsA("Tool") then
        h:EquipTool(tool)
        pcall(function() tool:Activate() end)
    end
end

-- ESP
local espFolder = CreateObj("Folder", previews, {Name = "NW_ESP"})
local function RefreshESP()
    espFolder:ClearAllChildren()
    if not Get("ESP Players", false) then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player and plr.Character then
            CreateObj("Highlight", espFolder, {
                Adornee = plr.Character,
                FillColor = Accent(),
                OutlineColor = white,
                FillTransparency = .6,
                DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
            })
        end
    end
end

-- Hide big trees / clean mode
local hiddenTrees = {}
local function SetBigTrees(hide)
    if hide then
        for _, o in ipairs(Workspace:GetDescendants()) do
            if o:IsA("Model") and string.sub(o.Name, 1, 7) == "TreeBig" then
                for _, d in ipairs(o:GetDescendants()) do
                    if d:IsA("BasePart") and hiddenTrees[d] == nil then
                        hiddenTrees[d] = d.LocalTransparencyModifier
                        d.LocalTransparencyModifier = 1
                    end
                end
            end
        end
    else
        for d, v in pairs(hiddenTrees) do
            if d.Parent then d.LocalTransparencyModifier = v end
        end
        hiddenTrees = {}
    end
end

local cleaned = {}
local function SetClean(on)
    if on then
        Lighting.GlobalShadows = false
        for _, o in ipairs(Workspace:GetDescendants()) do
            if o:IsA("ParticleEmitter") and o.Enabled then
                o.Enabled = false
                cleaned[o] = true
            end
        end
        for _, o in ipairs(Lighting:GetChildren()) do
            if o:IsA("PostEffect") and o.Enabled then
                o.Enabled = false
                cleaned[o] = true
            end
        end
    else
        Lighting.GlobalShadows = originalShadows
        for o in pairs(cleaned) do
            if o.Parent then o.Enabled = true end
        end
        cleaned = {}
    end
end

-- Infinite jump / anti AFK
Track(UIS.JumpRequest:Connect(function()
    if Get("Infinite Jump", false) then
        local h = GetHum()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

Track(player.Idled:Connect(function()
    if Get("Anti AFK", false) then
        local ok, vu = pcall(function() return game:GetService("VirtualUser") end)
        if ok and vu then
            pcall(function()
                vu:CaptureController()
                vu:ClickButton2(Vector2.new())
            end)
        end
    end
end))

-- Main automation loop
local lastSafe
local hungerWarned = false

local function Step(n)
    local hrp, hum = GetHRP(), GetHum()
    if not hrp or not hum then return end

    if Get("Anti Void", false) then
        if hrp.Position.Y > -50 then
            lastSafe = hrp.CFrame
        elseif lastSafe then
            hrp.CFrame = lastSafe + Vector3.new(0, 5, 0)
            hrp.AssemblyLinearVelocity = Vector3.zero
        end
    end

    local killOn, gunOn, treeOn = Get("Kill Aura", false), Get("Gun Aura", false), Get("Tree Aura", false)
    if n % 10 == 1 and (killOn or gunOn) then RefreshNPCs() end
    if n % 15 == 1 and treeOn then RefreshTrees() end
    if n % 15 == 2 and Get("ESP Players", false) then RefreshESP() end

    local swung = false
    if killOn or gunOn then
        local range = 0
        if killOn then range = tonumber(Get("KRange", 30)) or 30 end
        if gunOn then range = math.max(range, tonumber(Get("GRange", 150)) or 150) end
        local best, bd = nil, range
        for _, e in ipairs(npcCache) do
            if e.hum.Parent and e.hum.Health > 0 and e.root.Parent then
                local d = (e.root.Position - hrp.Position).Magnitude
                if d <= bd then best, bd = e, d end
            end
        end
        if best then
            Swing(best.root.Position)
            swung = true
        end
    end

    if not swung and treeOn then
        local range = tonumber(Get("ChopRange", 30)) or 30
        local best, bd = nil, range
        for _, e in ipairs(treeCache) do
            if e.model.Parent and e.part.Parent then
                local d = (e.part.Position - hrp.Position).Magnitude
                if d <= bd then best, bd = e, d end
            end
        end
        if best then Swing(best.part.Position) end
    end

    -- Auto interact (collect / plant / children)
    local keys = {}
    if Get("Auto", false) then
        local sel = state.AutoTypes
        if type(sel) == "table" then
            for _, name in ipairs(sel) do
                for _, k in ipairs(autoKeywords[name] or {}) do table.insert(keys, k) end
            end
        end
        if IsSelected("AutoTypes", "Auto Day") then Lighting.ClockTime = 12 end
    end
    if Get("Auto Grab Children", false) then
        table.insert(keys, "child")
        table.insert(keys, "kid")
    end
    if #keys > 0 then
        local range = tonumber(Get("AutoRange", 20)) or 20
        local fired = 0
        for pr in pairs(promptCache) do
            if not pr.Parent then
                promptCache[pr] = nil
            elseif fired < 3 and pr.Enabled and PromptMatches(pr, keys) then
                local pos = PromptPos(pr)
                if pos and (pos - hrp.Position).Magnitude <= range then
                    if Fire(pr) then fired += 1 end
                end
            end
        end
    end

    -- Resource processing
    if n % 10 == 5 then
        local wantFuel, wantCook = Get("Auto Fuel", false), Get("Auto Cook", false)
        if wantFuel or wantCook then
            local fire = FindWorldCFrame("Campfire") or FindWorldCFrame("MainFire")
            if fire then
                if wantFuel then
                    local sel = state.AutoFuelTypes
                    MoveItems((type(sel) == "table" and #sel > 0) and sel or fuels, fire + Vector3.new(0, 4, 0), 6)
                end
                if wantCook then
                    MoveItems({"Morsel", "Steak"}, fire + Vector3.new(0, 4, 0), 4)
                end
            end
        end
        if Get("Auto Scrapper", false) then
            local sel = state.Scrapper
            local scr = FindWorldCFrame("Scrapper") or FindWorldCFrame("Grinder")
            if scr and type(sel) == "table" and #sel > 0 then
                MoveItems(sel, scr + Vector3.new(0, 4, 0), 6)
            end
        end
    end

    -- Auto eat
    if Get("Auto Eat", false) and n % 25 == 3 then
        local val = player:GetAttribute("Hunger") or (player.Character and player.Character:GetAttribute("Hunger"))
        if tonumber(val) then
            if tonumber(val) <= (tonumber(Get("Hunger", 100)) or 100) then EatFood() end
        elseif not hungerWarned then
            hungerWarned = true
            Notify("Auto Eat: hunger value not found in this game")
        end
    end

    -- Auto open chests nearby
    if Get("Auto Open All Chests", false) and n % 15 == 7 then
        for _, m in pairs(chestMap) do
            if m.Parent and (m:GetPivot().Position - hrp.Position).Magnitude <= 60 then
                FirePrompts(m)
            end
        end
    end

    -- Periodic config save
    if n % 25 == 0 and state.AutoSave then SaveConfigs() end
end

task.spawn(function()
    local n = 0
    task.spawn(SweepPrompts)
    while gui.Parent do
        n += 1
        local ok, err = pcall(Step, n)
        if not ok and n % 50 == 0 then warn("NightWanderer loop: " .. tostring(err)) end
        task.wait(.2)
    end
end)

local statsLabel
local startTime = os.clock()
local frames = 0
local elapsed = 0
local dragging

local tabIcons = {"🏠", "⚔", "📦", "📍", "🏃", "🧰", "🌳", "🧱", "🌸", "🎒", "🌍", "📊", "⚙"}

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
        local active = (i == current)
        local b = Button(side, tabIcons[i] .. "  " .. translations[lang][i])
        b.Size = UDim2.new(1, 0, 0, 38)
        b.LayoutOrder = i
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.Font = active and Enum.Font.GothamBold or Enum.Font.GothamMedium
        b.TextColor3 = active and Accent() or C(190, 190, 202)
        b.BackgroundColor3 = Accent()
        b.BackgroundTransparency = active and .8 or 1
        CreateObj("UIPadding", b, {PaddingLeft = UDim.new(0, 18)})
        if active then
            local bar = CreateObj("Frame", b, {
                Position = UDim2.new(0, -14, .5, -11),
                Size = UDim2.fromOffset(4, 22),
                BackgroundColor3 = Accent2(),
                BorderSizePixel = 0,
                ZIndex = 6,
            })
            Round(bar, 2)
        end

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
        Info("Version", "V4.1 | GUI + Features")

        Section("New Update")
        Info("New Features", "Auras, Auto interact, ESP, Fly pad, Config files")
        Info("Tip", "Hold a tool in your hand so the auras can swing it")

    elseif tab == "Main" then
        if not chestScanned then
            chestScanned = true
            RefreshChests()
        end

        Section("Combat Aura")
        Info("How it works", "Aims and swings the tool in your hand at the nearest target")
        Toggle("Kill Aura")
        Slider("Kill Aura Range", "KRange", 5, 150, 30)
        Toggle("Gun Aura")
        Slider("Gun Aura Range", "GRange", 10, 500, 150)

        Section("Tree Aura")
        Slider("Chop Aura Range", "ChopRange", 5, 150, 30)
        Dropdown("Tree Type", "TreeType", {"Small Tree", "Snowy Small Tree", "TreeBig1", "TreeBig2", "TreeBig3"}, nil, true, function()
            RefreshTrees()
        end)
        Toggle("Tree Aura")

        Section("Auto Interact")
        Info("Needs", "Executor with fireproximityprompt")
        Dropdown("Select Auto", "AutoTypes", {"Collect Coins", "Collect Flowers", "Plants Seed Box", "Collect Ammo", "Collect Diamond", "Plants Tree", "Auto Day"}, nil, true)
        Toggle("Auto")
        Slider("Auto Range", "AutoRange", 5, 60, 20)
        Toggle("Auto Grab Children")
        Toggle("Instant Proximity Prompt", "Instant Proximity Prompt", false, function(v)
            if v then SweepPrompts() end
        end)

        Section("Resource Processing")
        Dropdown("Choose Fuel", "AutoFuelTypes", {"Log", "Coal", "Oil Barrel", "Fuel Canister", "Biofuel"}, nil, true)
        Toggle("Auto Fuel")
        Toggle("Auto Cook")
        Dropdown("Choose Scrapper", "Scrapper", {"Log", "Chair", "Broken Fan", "Sheet Metal", "Bolt", "Metal Chair", "Broken Microwave", "Old Car Engine", "Old Radio"}, nil, true)
        Toggle("Auto Scrapper")

        Section("Hunger")
        Dropdown("Select Food to Fill Hunger", "HungerFood", {"Carrot", "Berry", "Cooked Morsel", "Cooked Steak"}, "Carrot")
        Slider("Hunger Threshold", "Hunger", 0, 200, 100)
        Toggle("Auto Eat")

        Section("Chest Tools")
        Dropdown("Choose Chest To Teleport", "Chest", chestList, "None")
        Action("Reset Chest List", function()
            RefreshChests()
            state.Chest = "None"
            render()
        end)
        Action("Teleport To Chest", function()
            local m = chestMap[Get("Chest", "None")]
            local hrp = GetHRP()
            if m and m.Parent and hrp then
                hrp.CFrame = m:GetPivot() + Vector3.new(0, 4, 0)
                Notify("Teleported to chest")
            else
                Notify("Select a chest first")
            end
        end)
        Action("Open All Chests", function()
            local n = 0
            for _, m in pairs(chestMap) do
                if m.Parent then n += FirePrompts(m) end
            end
            Notify("Interacted with " .. n .. " prompts")
        end)
        Toggle("Auto Open All Chests")

    elseif tab == "Bring" then
        Section("Bring Settings")
        Dropdown("Drop Item To", "Drop", {"Player", "Campfire", "Scrapper"}, "Player")
        Dropdown("Bring Mode", "BringMode", {"Normal", "Fast"}, "Normal")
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
        if #npcCache == 0 then RefreshNPCs() end
        local npcLabels, npcMap = {"None"}, {}
        for i, e in ipairs(npcCache) do
            if i > 60 then break end
            local label = e.model.Name .. " (" .. i .. ")"
            npcMap[label] = e
            table.insert(npcLabels, label)
        end
        Dropdown("Select NPC", "NPC", npcLabels, "None")
        Action("Tp to NPC", function()
            local e = npcMap[Get("NPC", "None")]
            local hrp = GetHRP()
            if e and e.root.Parent and hrp then
                hrp.CFrame = e.root.CFrame + Vector3.new(0, 4, 0)
                Notify("Teleported to " .. e.model.Name)
            else
                Notify("Select an NPC first")
            end
        end)
        Action("Refresh NPC List", function()
            RefreshNPCs()
            state.NPC = "None"
            render()
        end)

    elseif tab == "Local Player" then
        Section("Movement")
        Slider("Set WalkSpeed", "WalkSpeed", 16, 430, 16, 1, function(v)
            local h = GetHum()
            if h then h.WalkSpeed = v end
        end)
        Toggle("Auto WalkSpeed")
        Slider("Set JumpPower", "JumpPower", 50, 320, 50, 1, function(v)
            local h = GetHum()
            if h then h.UseJumpPower = true; h.JumpPower = v end
        end)
        Toggle("Auto JumpPower")
        Toggle("Infinite Jump")

        Section("Flight")
        Info("Controls", "WASD / joystick, Space / Ctrl or the arrow pad")
        Slider("Set Fly Speed", "FlySpeed", 30, 500, 100)
        Toggle("Fly Toggle", "Fly Toggle", false, function(v)
            if v then StartFly() else StopFly() end
        end)
        Toggle("Noclip")

        Section("Character")
        Action("Reset Character", function()
            local h = GetHum()
            if h then h.Health = 0 end
        end)

    elseif tab == "Misc" then
        Section("Visuals")
        Toggle("ESP Players", "ESP Players", false, function()
            RefreshESP()
        end)
        Toggle("Full Bright", "FullBright", false, SetFullBright)
        Toggle("No Fog", "NoFog", false, function(v)
            Lighting.FogEnd = v and 100000 or originalFog
        end)
        Toggle("Ultra Clean Mode", "Ultra Clean Mode", false, SetClean)
        Toggle("Hide Big Trees", "Hide Big Trees", false, SetBigTrees)

        Section("Utility")
        Toggle("Anti Void")
        Toggle("Anti AFK")
        Action("Bring Anvil to Workshop", function()
            local cf = FindWorldCFrame("ToolWorkshop")
            if not cf then
                Notify("ToolWorkshop not found")
                return
            end
            local n = MoveItems({"Anvil Back", "Anvil Base", "Anvil Front"}, cf + Vector3.new(0, 4, 0))
            Notify("Anvil parts moved: " .. n)
        end)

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
            SetFullBright(false)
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
            SaveConfigs()
            Notify(canFS and "Config saved to file" or "Session config created")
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
                StopFly()
                ApplyAppearance()
                render()
                Notify("Config loaded")
            end
        end)

        Action("Overwrite Config", function()
            local name = state.SelectedConfig
            if configs[name] then
                configs[name] = SafeCloneTable(state)
                SaveConfigs()
                Notify("Config updated")
            end
        end)

        Action("Delete Config", function()
            local name = state.SelectedConfig
            if name then configs[name] = nil end
            SaveConfigs()
            state.SelectedConfig = "-- no configs --"
            render()
        end)

        Action("Refresh Config List", function()
            render()
        end)

        Info("Storage", canFS and "Saved to executor workspace file" or "Session only (no file access)")

        Section("Interface")
        Dropdown("Toggle UI Key", "UIKey", {"RightShift", "LeftShift", "F4", "Insert"}, "RightShift")
        Slider("UI Scale", "Scale", .5, 1.2, .9, .05, function(v)
            scale.Scale = v
        end)
        Toggle("Notifications", "Notifications", true)
        Toggle("Startup Animation", "Startup Animation", true)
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
            state.Theme = "Gengar"
            state.Scale = .9
            state.Background = ""
            state.RGB = false
            state.Animation = false
            ApplyAppearance()
            render()
        end)

        Section("About")
        Info("NightWanderer HUB V4.1", "Created by NightWanderer")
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
        if Get("Auto WalkSpeed", false) then
            h.WalkSpeed = math.clamp(tonumber(Get("WalkSpeed", 16)) or 16, 16, 430)
        end
        if Get("Auto JumpPower", false) then
            h.UseJumpPower = true
            h.JumpPower = math.clamp(tonumber(Get("JumpPower", 50)) or 50, 50, 320)
        end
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
            if flyUp then dir += Vector3.new(0, 1, 0) end
            if flyDown then dir -= Vector3.new(0, 1, 0) end
            if h and not UIS.KeyboardEnabled then dir += h.MoveDirection end

            local spd = math.clamp(tonumber(Get("FlySpeed", 100)) or 100, 30, 500)
            flyBV.Velocity = (dir.Magnitude > 0) and (dir.Unit * spd) or Vector3.zero
            flyBG.CFrame = cam.CFrame
        end
    end

    local tnow = os.clock()
    for i, g in ipairs(ghosts) do
        local y = 1.1 - ((tnow * g.speed + g.off) % 1.2)
        g.label.Position = UDim2.new(g.x + math.sin(tnow * .8 + i) * .02, 0, y, 0)
    end

    if state.RGB then
        local rgb = Color3.fromHSV(os.clock() % 5 / 5, .9, 1)
        outline.Color = rgb
        accentGrad.Color = ColorSequence.new(rgb, Accent2())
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
    for _, c in ipairs(connections) do c:Disconnect() end
    SetFullBright(false)
    SetClean(false)
    SetBigTrees(false)
    previews:Destroy()
end)

----------------------------------------------------------------------
-- АНІМАЦІЯ ЗАПУСКУ
----------------------------------------------------------------------
local function PlayIntro()
    local accent = Accent()

    local overlay = CreateObj("Frame", gui, {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = C(10, 10, 15),
        BorderSizePixel = 0,
        ZIndex = 500,
    })

    local glow = CreateObj("Frame", overlay, {
        AnchorPoint = Vector2.new(.5, .5),
        Position = UDim2.fromScale(.5, .46),
        Size = UDim2.fromOffset(0, 0),
        BackgroundColor3 = accent,
        BackgroundTransparency = .85,
        BorderSizePixel = 0,
        ZIndex = 500,
    })
    CreateObj("UICorner", glow, {CornerRadius = UDim.new(1, 0)})

    local face = CreateObj("Frame", overlay, {
        AnchorPoint = Vector2.new(.5, .5),
        Position = UDim2.fromScale(.5, .25),
        Size = UDim2.fromOffset(84, 84),
        BackgroundColor3 = accent,
        BorderSizePixel = 0,
        ZIndex = 502,
    })
    Round(face, 42)
    local faceScale = CreateObj("UIScale", face, {Scale = .1})
    local eye1, eye2, mouth = GengarFace(face)

    local title = CreateObj("TextLabel", overlay, {
        AnchorPoint = Vector2.new(.5, .5),
        Position = UDim2.fromScale(.5, .42),
        Size = UDim2.fromOffset(460, 60),
        BackgroundTransparency = 1,
        Text = "NightWanderer HUB",
        TextColor3 = accent,
        Font = Enum.Font.GothamBold,
        TextSize = 34,
        TextTransparency = 1,
        ZIndex = 502,
    })
    local titleScale = CreateObj("UIScale", title, {Scale = .6})

    local sub = CreateObj("TextLabel", overlay, {
        AnchorPoint = Vector2.new(.5, .5),
        Position = UDim2.fromScale(.5, .49),
        Size = UDim2.fromOffset(460, 24),
        BackgroundTransparency = 1,
        Text = "V4.1  •  Gengar Edition",
        TextColor3 = white,
        Font = Enum.Font.GothamMedium,
        TextSize = 16,
        TextTransparency = 1,
        ZIndex = 502,
    })

    local barBg = CreateObj("Frame", overlay, {
        AnchorPoint = Vector2.new(.5, .5),
        Position = UDim2.fromScale(.5, .58),
        Size = UDim2.fromOffset(260, 6),
        BackgroundColor3 = C(45, 45, 55),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 502,
    })
    Round(barBg, 3)

    local barFill = CreateObj("Frame", barBg, {
        Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = accent,
        BorderSizePixel = 0,
        ZIndex = 503,
    })
    Round(barFill, 3)

    local status = CreateObj("TextLabel", overlay, {
        AnchorPoint = Vector2.new(.5, .5),
        Position = UDim2.fromScale(.5, .63),
        Size = UDim2.fromOffset(460, 20),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = C(170, 170, 180),
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextTransparency = 1,
        ZIndex = 502,
    })

    local function alive() return gui.Parent ~= nil and overlay.Parent ~= nil end

    -- поява
    Tween(faceScale, .5, {Scale = 1})
    task.delay(1, function()
        if alive() then
            Tween(eye1, .1, {Size = UDim2.fromScale(.24, .02)})
            Tween(eye2, .1, {Size = UDim2.fromScale(.24, .02)})
            task.wait(.14)
            Tween(eye1, .12, {Size = UDim2.fromScale(.24, .13)})
            Tween(eye2, .12, {Size = UDim2.fromScale(.24, .13)})
        end
    end)
    Tween(glow, .9, {Size = UDim2.fromOffset(340, 340)})
    Tween(title, .6, {TextTransparency = 0})
    Tween(titleScale, .6, {Scale = 1})
    task.wait(.35)
    if not alive() then return end
    Tween(sub, .5, {TextTransparency = 0})
    Tween(status, .5, {TextTransparency = 0})
    Tween(barBg, .4, {BackgroundTransparency = 0})

    -- завантаження
    local steps = {
        {"Loading interface...", .3},
        {"Preparing features...", .6},
        {"Applying theme...", .85},
        {"Ready", 1},
    }
    for _, st in ipairs(steps) do
        if not alive() then return end
        status.Text = st[1]
        Tween(barFill, .35, {Size = UDim2.fromScale(st[2], 1)})
        task.wait(.4)
    end

    task.wait(.15)

    -- зникнення
    Tween(overlay, .5, {BackgroundTransparency = 1})
    Tween(glow, .5, {BackgroundTransparency = 1, Size = UDim2.fromOffset(520, 520)})
    Tween(title, .5, {TextTransparency = 1})
    Tween(sub, .5, {TextTransparency = 1})
    Tween(status, .5, {TextTransparency = 1})
    Tween(barBg, .5, {BackgroundTransparency = 1})
    Tween(barFill, .5, {BackgroundTransparency = 1})
    Tween(face, .5, {BackgroundTransparency = 1})
    Tween(eye1, .5, {BackgroundTransparency = 1})
    Tween(eye2, .5, {BackgroundTransparency = 1})
    Tween(mouth, .5, {BackgroundTransparency = 1})
    task.wait(.5)
    if overlay.Parent then overlay:Destroy() end
end

local okRender, errRender = pcall(render)
if not okRender then
    warn("NightWanderer V4 render error: " .. tostring(errRender))
else
    print("NightWanderer HUB V4.1 started")
    task.spawn(function()
        if Get("Startup Animation", true) then
            win.Visible = false
            nw.Visible = false
            PlayIntro()
        end
        if gui.Parent then
            ShowWindow()
            Notify("NightWanderer HUB V4.1 started")
        end
    end)
end
