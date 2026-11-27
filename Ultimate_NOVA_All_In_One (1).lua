--[[
    ULTIMATE / NOVA — ALL-IN-ONE (Luau / Roblox LocalScript)

    BLOCK A  NOVA hub, parts 1-4 merged into one working UI (launcher: Hub, default ON)
    BLOCK B  Ultimate Fling UI Redesign (launcher: Fling, default OFF)
    BLOCK C  Ultimate NOVA Merged UI prototype (launcher: Merged, default OFF)

    Each block creates its own ScreenGui, so enabling several at once
    shows several windows on top of each other.

    Hotkeys (block A): RightCtrl = show/hide window, Ctrl+P = command palette.
]]

--==============================================================
-- ACCESS GATE
-- The UI starts only when a launcher script sets getgenv().NOVA_LAUNCH
-- with the right token. Loaded on its own, this file does nothing.
--==============================================================

local LAUNCH_TOKEN = "4793ff46a746078a27c0"
local OWNER_USER_IDS = {} -- optional: your Roblox UserId(s), e.g. {123456789}

local GateEnv = (getgenv and getgenv()) or _G
local Launch = GateEnv.NOVA_LAUNCH
GateEnv.NOVA_LAUNCH = nil -- single use

local function gateAllowed()
    if type(Launch) ~= "table" or Launch.Token ~= LAUNCH_TOKEN then
        return false
    end

    if #OWNER_USER_IDS > 0 then
        local localPlayer = game:GetService("Players").LocalPlayer

        return localPlayer ~= nil
            and table.find(OWNER_USER_IDS, localPlayer.UserId) ~= nil
    end

    return true
end

if not gateAllowed() then
    warn("[NOVA] locked - start it with the launcher script")
    return
end

local LOAD_NOVA_HUB = Launch.Hub ~= false
local LOAD_FLING_REDESIGN = Launch.Fling == true
local LOAD_NOVA_MERGED = Launch.Merged == true

--==============================================================
-- BLOCK A: NOVA HUB (PARTS 1-4)
--==============================================================
if LOAD_NOVA_HUB then
--==============================================================
-- ULTIMATE / NOVA
-- PART 1 OF 4
-- CONFIG, SETTINGS, LOCALE, THEMES, STATE, UI CORE
--==============================================================

--==============================================================
-- 01. SERVICES
--==============================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

--==============================================================
-- 02. CONFIG
--==============================================================

local CONFIG = {
    Name = "ULTIMATE / NOVA",
    Version = "4.0 UI",
    DefaultTheme = "Midnight",
    DefaultTab = "Home",

    WindowSize = Vector2.new(780, 520),
    MinimumSize = Vector2.new(540, 360),

    AnimationSpeed = 0.18,
    NotificationDuration = 3,
    MaxNotifications = 5,

    Font = Enum.Font.Gotham,
    FontBold = Enum.Font.GothamBold,

    LauncherSize = 54,
    Radius = 10,

    SearchPlaceholder = "Search...",
    PalettePlaceholder = "Search commands...",

    MaxHistory = 100,
    MaxDropdownItems = 50,

    SplashDuration = 2,
    PlaygroundTarget = 20,
    PlaygroundDuration = 5,

    DefaultAccent = Color3.fromRGB(125, 92, 255),
}

--==============================================================
-- 03. SETTINGS
--==============================================================

local SETTINGS = {
    Theme = CONFIG.DefaultTheme,
    Accent = CONFIG.DefaultAccent,

    Compact = false,
    SidebarCompact = false,

    Motion = true,
    ReducedMotion = false,

    Notifications = true,
    UISounds = true,

    HighContrast = false,

    WindowTransparency = 0,
    CornerRadius = CONFIG.Radius,

    FontSize = "Normal",
    AnimationSpeed = "Normal",

    Language = "English",

    PinnedPages = {},
    Favorites = {},

    WindowVisible = true,
    LauncherVisible = true,

    ClockEnabled = true,
    FPSCounterEnabled = true,

    CurrentTab = CONFIG.DefaultTab,
}

--==============================================================
-- 04. LOCALE
--==============================================================

local LOCALE = {
    English = {
        Home = "Home",
        Demo = "Demo",
        Appearance = "Appearance",
        Settings = "Settings",
        About = "About",
        PlayerInfo = "Player Info",
        ServerInfo = "Server Info",
        Clock = "Clock",
        MusicPlayer = "Music Player",
        FPSPing = "FPS & Ping",
        History = "Notifications History",
        ExportImport = "Export / Import",
        Playground = "Playground",
        Help = "Help",

        Welcome = "Welcome to NOVA",
        Overview = "Overview",
        AppearanceDescription = "Themes and display preferences",
        SettingsDescription = "General preferences",
        Search = "Search",
        Close = "Close",
        Apply = "Apply",
        Cancel = "Cancel",
        Confirm = "Confirm",
        Reset = "Reset",
        ResetAll = "Reset All",
        RandomTheme = "Randomize Theme",
        CompactMode = "Compact Mode",
        ReducedMotion = "Reduced Motion",
        HighContrast = "High Contrast",
        UISound = "UI Sound",
        Notifications = "Notifications",
        Theme = "Theme",
        Language = "Language",
        FontSize = "Font Size",
        AnimationSpeed = "Animation Speed",
        Transparency = "Transparency",
        Radius = "Corner Radius",
        Pinned = "Pinned",
        QuickSettings = "Quick Settings",
        CommandPalette = "Command Palette",
        NoResults = "No results",
        Success = "Success",
        Warning = "Warning",
        Error = "Error",
        Information = "Information",
        DemoOnly = "Visual demonstration only",
    },

    Russian = {
        Home = "Главная",
        Demo = "Демо",
        Appearance = "Оформление",
        Settings = "Настройки",
        About = "О проекте",
        PlayerInfo = "Информация игрока",
        ServerInfo = "Информация сервера",
        Clock = "Часы",
        MusicPlayer = "Музыкальный плеер",
        FPSPing = "FPS и Ping",
        History = "История уведомлений",
        ExportImport = "Экспорт / Импорт",
        Playground = "Мини-игра",
        Help = "Помощь",

        Welcome = "Добро пожаловать в NOVA",
        Overview = "Обзор",
        AppearanceDescription = "Темы и параметры отображения",
        SettingsDescription = "Общие настройки",
        Search = "Поиск",
        Close = "Закрыть",
        Apply = "Применить",
        Cancel = "Отмена",
        Confirm = "Подтвердить",
        Reset = "Сброс",
        ResetAll = "Сбросить всё",
        RandomTheme = "Случайная тема",
        CompactMode = "Компактный режим",
        ReducedMotion = "Уменьшение анимации",
        HighContrast = "Высокая контрастность",
        UISound = "Звуки интерфейса",
        Notifications = "Уведомления",
        Theme = "Тема",
        Language = "Язык",
        FontSize = "Размер текста",
        AnimationSpeed = "Скорость анимации",
        Transparency = "Прозрачность",
        Radius = "Скругление",
        Pinned = "Закреплённое",
        QuickSettings = "Быстрые настройки",
        CommandPalette = "Командная палитра",
        NoResults = "Нет результатов",
        Success = "Успех",
        Warning = "Предупреждение",
        Error = "Ошибка",
        Information = "Информация",
        DemoOnly = "Только визуальная демонстрация",
    },
}

local function L(key)
    local language = LOCALE[SETTINGS.Language] or LOCALE.English
    return language[key] or key
end

--==============================================================
-- 05. THEME FACTORY
--==============================================================

local function createTheme(
    background,
    panel,
    panelAlt,
    surface,
    text,
    muted,
    accent,
    accentSoft,
    border,
    good,
    warn
)
    return {
        Background = background,
        Panel = panel,
        PanelAlt = panelAlt,
        Surface = surface,
        Text = text,
        Muted = muted,
        Accent = accent,
        AccentSoft = accentSoft,
        Border = border,
        Good = good,
        Warn = warn,
        Error = Color3.fromRGB(220, 80, 90),
    }
end

local THEMES = {}

--==============================================================
-- 06. THEME: MIDNIGHT
--==============================================================

THEMES.Midnight = createTheme(
    Color3.fromRGB(17, 18, 24),
    Color3.fromRGB(24, 25, 33),
    Color3.fromRGB(30, 32, 41),
    Color3.fromRGB(38, 40, 50),
    Color3.fromRGB(239, 240, 246),
    Color3.fromRGB(145, 148, 161),
    Color3.fromRGB(125, 92, 255),
    Color3.fromRGB(62, 49, 103),
    Color3.fromRGB(53, 55, 67),
    Color3.fromRGB(92, 195, 139),
    Color3.fromRGB(230, 177, 83)
)

--==============================================================
-- 07. THEME: OCEAN
--==============================================================

THEMES.Ocean = createTheme(
    Color3.fromRGB(13, 21, 28),
    Color3.fromRGB(20, 30, 39),
    Color3.fromRGB(27, 40, 51),
    Color3.fromRGB(35, 51, 65),
    Color3.fromRGB(237, 245, 249),
    Color3.fromRGB(142, 165, 179),
    Color3.fromRGB(44, 170, 214),
    Color3.fromRGB(34, 78, 98),
    Color3.fromRGB(50, 72, 88),
    Color3.fromRGB(92, 195, 139),
    Color3.fromRGB(230, 177, 83)
)

--==============================================================
-- 08. THEME: ROSE
--==============================================================

THEMES.Rose = createTheme(
    Color3.fromRGB(27, 18, 23),
    Color3.fromRGB(36, 24, 30),
    Color3.fromRGB(45, 31, 39),
    Color3.fromRGB(57, 39, 49),
    Color3.fromRGB(248, 239, 243),
    Color3.fromRGB(170, 143, 155),
    Color3.fromRGB(235, 105, 156),
    Color3.fromRGB(103, 50, 73),
    Color3.fromRGB(68, 47, 57),
    Color3.fromRGB(92, 195, 139),
    Color3.fromRGB(230, 177, 83)
)

--==============================================================
-- 09. THEME: LIGHT
--==============================================================

THEMES.Light = createTheme(
    Color3.fromRGB(232, 235, 242),
    Color3.fromRGB(246, 247, 250),
    Color3.fromRGB(225, 228, 236),
    Color3.fromRGB(215, 219, 228),
    Color3.fromRGB(33, 36, 45),
    Color3.fromRGB(103, 109, 123),
    Color3.fromRGB(106, 78, 220),
    Color3.fromRGB(194, 185, 231),
    Color3.fromRGB(199, 203, 214),
    Color3.fromRGB(55, 150, 104),
    Color3.fromRGB(190, 132, 45)
)

--==============================================================
-- 10. THEME: MINECRAFT
--==============================================================

THEMES.Minecraft = createTheme(
    Color3.fromRGB(20, 29, 19),
    Color3.fromRGB(30, 43, 26),
    Color3.fromRGB(40, 55, 33),
    Color3.fromRGB(50, 67, 43),
    Color3.fromRGB(235, 246, 220),
    Color3.fromRGB(150, 170, 135),
    Color3.fromRGB(94, 190, 65),
    Color3.fromRGB(48, 100, 40),
    Color3.fromRGB(67, 89, 52),
    Color3.fromRGB(110, 220, 90),
    Color3.fromRGB(220, 170, 70)
)

--==============================================================
-- 11. THEME: GTA VI
--==============================================================

THEMES["GTA VI"] = createTheme(
    Color3.fromRGB(29, 16, 34),
    Color3.fromRGB(43, 23, 50),
    Color3.fromRGB(55, 30, 63),
    Color3.fromRGB(68, 37, 77),
    Color3.fromRGB(255, 235, 248),
    Color3.fromRGB(186, 139, 179),
    Color3.fromRGB(255, 75, 170),
    Color3.fromRGB(110, 40, 105),
    Color3.fromRGB(80, 48, 86),
    Color3.fromRGB(95, 220, 175),
    Color3.fromRGB(255, 190, 100)
)

--==============================================================
-- 12. THEME: CYBERPUNK 2077
--==============================================================

THEMES["Cyberpunk 2077"] = createTheme(
    Color3.fromRGB(10, 10, 12),
    Color3.fromRGB(19, 19, 23),
    Color3.fromRGB(27, 27, 31),
    Color3.fromRGB(36, 36, 41),
    Color3.fromRGB(255, 238, 170),
    Color3.fromRGB(170, 165, 135),
    Color3.fromRGB(255, 220, 30),
    Color3.fromRGB(100, 88, 20),
    Color3.fromRGB(72, 72, 65),
    Color3.fromRGB(120, 255, 130),
    Color3.fromRGB(255, 110, 60)
)

--==============================================================
-- 13. THEME: REDDIT DARK
--==============================================================

THEMES["Reddit Dark"] = createTheme(
    Color3.fromRGB(22, 23, 25),
    Color3.fromRGB(31, 32, 35),
    Color3.fromRGB(39, 40, 43),
    Color3.fromRGB(49, 50, 54),
    Color3.fromRGB(235, 235, 235),
    Color3.fromRGB(160, 160, 165),
    Color3.fromRGB(255, 69, 0),
    Color3.fromRGB(100, 42, 20),
    Color3.fromRGB(65, 66, 70),
    Color3.fromRGB(100, 195, 140),
    Color3.fromRGB(230, 170, 80)
)

--==============================================================
-- 14. THEME: DISCORD
--==============================================================

THEMES.Discord = createTheme(
    Color3.fromRGB(32, 34, 37),
    Color3.fromRGB(43, 45, 49),
    Color3.fromRGB(50, 53, 59),
    Color3.fromRGB(64, 68, 75),
    Color3.fromRGB(245, 245, 250),
    Color3.fromRGB(170, 175, 185),
    Color3.fromRGB(88, 101, 242),
    Color3.fromRGB(55, 62, 135),
    Color3.fromRGB(73, 76, 82),
    Color3.fromRGB(100, 195, 140),
    Color3.fromRGB(230, 170, 80)
)

--==============================================================
-- 15. THEME: MATRIX
--==============================================================

THEMES.Matrix = createTheme(
    Color3.fromRGB(0, 0, 0),
    Color3.fromRGB(5, 10, 5),
    Color3.fromRGB(10, 20, 10),
    Color3.fromRGB(15, 30, 15),
    Color3.fromRGB(170, 255, 170),
    Color3.fromRGB(70, 140, 70),
    Color3.fromRGB(0, 255, 65),
    Color3.fromRGB(0, 100, 35),
    Color3.fromRGB(20, 65, 20),
    Color3.fromRGB(0, 255, 100),
    Color3.fromRGB(190, 255, 50)
)

--==============================================================
-- 16. THEME: BLOOD MOON
--==============================================================

THEMES["Blood Moon"] = createTheme(
    Color3.fromRGB(18, 8, 10),
    Color3.fromRGB(29, 12, 16),
    Color3.fromRGB(40, 16, 22),
    Color3.fromRGB(52, 22, 29),
    Color3.fromRGB(255, 220, 220),
    Color3.fromRGB(165, 105, 110),
    Color3.fromRGB(200, 25, 45),
    Color3.fromRGB(95, 20, 32),
    Color3.fromRGB(72, 35, 40),
    Color3.fromRGB(100, 190, 130),
    Color3.fromRGB(230, 160, 70)
)

--==============================================================
-- 17. THEME: ARCTIC
--==============================================================

THEMES.Arctic = createTheme(
    Color3.fromRGB(225, 239, 248),
    Color3.fromRGB(240, 248, 252),
    Color3.fromRGB(215, 233, 245),
    Color3.fromRGB(200, 224, 240),
    Color3.fromRGB(35, 65, 85),
    Color3.fromRGB(105, 140, 160),
    Color3.fromRGB(70, 170, 230),
    Color3.fromRGB(130, 195, 225),
    Color3.fromRGB(180, 215, 230),
    Color3.fromRGB(60, 150, 110),
    Color3.fromRGB(200, 150, 50)
)

--==============================================================
-- 18. THEME: VAPORWAVE
--==============================================================

THEMES.Vaporwave = createTheme(
    Color3.fromRGB(25, 15, 40),
    Color3.fromRGB(38, 23, 60),
    Color3.fromRGB(50, 30, 75),
    Color3.fromRGB(65, 40, 90),
    Color3.fromRGB(255, 225, 255),
    Color3.fromRGB(185, 150, 205),
    Color3.fromRGB(255, 80, 220),
    Color3.fromRGB(100, 40, 125),
    Color3.fromRGB(85, 50, 110),
    Color3.fromRGB(70, 230, 210),
    Color3.fromRGB(255, 180, 80)
)

--==============================================================
-- 19. THEME: RETRO TERMINAL
--==============================================================

THEMES["Retro Terminal"] = createTheme(
    Color3.fromRGB(5, 10, 5),
    Color3.fromRGB(10, 18, 10),
    Color3.fromRGB(15, 25, 15),
    Color3.fromRGB(20, 35, 20),
    Color3.fromRGB(170, 255, 170),
    Color3.fromRGB(90, 150, 90),
    Color3.fromRGB(80, 255, 80),
    Color3.fromRGB(30, 100, 30),
    Color3.fromRGB(35, 75, 35),
    Color3.fromRGB(100, 255, 100),
    Color3.fromRGB(230, 220, 80)
)

--==============================================================
-- 20. THEME: SUNSET
--==============================================================

THEMES.Sunset = createTheme(
    Color3.fromRGB(35, 20, 25),
    Color3.fromRGB(48, 28, 35),
    Color3.fromRGB(60, 36, 44),
    Color3.fromRGB(75, 45, 55),
    Color3.fromRGB(255, 235, 215),
    Color3.fromRGB(195, 145, 130),
    Color3.fromRGB(255, 130, 70),
    Color3.fromRGB(120, 60, 45),
    Color3.fromRGB(90, 55, 60),
    Color3.fromRGB(100, 210, 140),
    Color3.fromRGB(255, 205, 90)
)

--==============================================================
-- 21. THEME: LAVENDER
--==============================================================

THEMES.Lavender = createTheme(
    Color3.fromRGB(25, 22, 35),
    Color3.fromRGB(36, 31, 50),
    Color3.fromRGB(45, 39, 60),
    Color3.fromRGB(55, 48, 73),
    Color3.fromRGB(240, 230, 255),
    Color3.fromRGB(165, 150, 190),
    Color3.fromRGB(170, 130, 255),
    Color3.fromRGB(80, 55, 120),
    Color3.fromRGB(70, 60, 90),
    Color3.fromRGB(100, 200, 140),
    Color3.fromRGB(230, 175, 80)
)

--==============================================================
-- 22. THEME: EMERALD
--==============================================================

THEMES.Emerald = createTheme(
    Color3.fromRGB(10, 22, 18),
    Color3.fromRGB(18, 35, 28),
    Color3.fromRGB(26, 48, 38),
    Color3.fromRGB(35, 60, 48),
    Color3.fromRGB(225, 255, 240),
    Color3.fromRGB(125, 170, 145),
    Color3.fromRGB(50, 210, 130),
    Color3.fromRGB(35, 100, 70),
    Color3.fromRGB(50, 85, 65),
    Color3.fromRGB(100, 230, 150),
    Color3.fromRGB(220, 190, 80)
)

--==============================================================
-- 23. THEME: GOLD
--==============================================================

THEMES.Gold = createTheme(
    Color3.fromRGB(25, 22, 15),
    Color3.fromRGB(40, 34, 22),
    Color3.fromRGB(50, 43, 28),
    Color3.fromRGB(65, 55, 36),
    Color3.fromRGB(255, 245, 220),
    Color3.fromRGB(185, 165, 125),
    Color3.fromRGB(220, 175, 60),
    Color3.fromRGB(105, 80, 30),
    Color3.fromRGB(85, 70, 50),
    Color3.fromRGB(100, 210, 140),
    Color3.fromRGB(230, 185, 70)
)

--==============================================================
-- 24. THEME: NEON BLUE
--==============================================================

THEMES["Neon Blue"] = createTheme(
    Color3.fromRGB(10, 14, 25),
    Color3.fromRGB(18, 24, 38),
    Color3.fromRGB(26, 35, 52),
    Color3.fromRGB(35, 46, 65),
    Color3.fromRGB(225, 240, 255),
    Color3.fromRGB(130, 160, 195),
    Color3.fromRGB(40, 140, 255),
    Color3.fromRGB(35, 75, 130),
    Color3.fromRGB(50, 70, 100),
    Color3.fromRGB(100, 210, 140),
    Color3.fromRGB(230, 180, 80)
)

--==============================================================
-- 25. THEME: COFFEE
--==============================================================

THEMES.Coffee = createTheme(
    Color3.fromRGB(25, 18, 14),
    Color3.fromRGB(37, 27, 21),
    Color3.fromRGB(48, 35, 27),
    Color3.fromRGB(60, 44, 34),
    Color3.fromRGB(245, 225, 205),
    Color3.fromRGB(175, 140, 115),
    Color3.fromRGB(190, 125, 80),
    Color3.fromRGB(100, 65, 40),
    Color3.fromRGB(80, 55, 40),
    Color3.fromRGB(110, 210, 140),
    Color3.fromRGB(230, 180, 80)
)

--==============================================================
-- 26. THEME: COBALT
--==============================================================

THEMES.Cobalt = createTheme(
    Color3.fromRGB(10, 15, 28),
    Color3.fromRGB(18, 25, 42),
    Color3.fromRGB(25, 34, 55),
    Color3.fromRGB(35, 45, 70),
    Color3.fromRGB(230, 240, 255),
    Color3.fromRGB(140, 160, 195),
    Color3.fromRGB(70, 110, 255),
    Color3.fromRGB(40, 65, 130),
    Color3.fromRGB(50, 70, 105),
    Color3.fromRGB(100, 210, 140),
    Color3.fromRGB(230, 180, 80)
)

--==============================================================
-- 27. THEME: MONOCHROME
--==============================================================

THEMES.Monochrome = createTheme(
    Color3.fromRGB(12, 12, 12),
    Color3.fromRGB(22, 22, 22),
    Color3.fromRGB(32, 32, 32),
    Color3.fromRGB(42, 42, 42),
    Color3.fromRGB(240, 240, 240),
    Color3.fromRGB(145, 145, 145),
    Color3.fromRGB(210, 210, 210),
    Color3.fromRGB(80, 80, 80),
    Color3.fromRGB(65, 65, 65),
    Color3.fromRGB(160, 220, 160),
    Color3.fromRGB(220, 180, 100)
)

--==============================================================
-- 28. THEME: AMETHYST
--==============================================================

THEMES.Amethyst = createTheme(
    Color3.fromRGB(18, 10, 30),
    Color3.fromRGB(28, 18, 43),
    Color3.fromRGB(40, 25, 60),
    Color3.fromRGB(52, 33, 75),
    Color3.fromRGB(240, 225, 255),
    Color3.fromRGB(165, 135, 195),
    Color3.fromRGB(190, 100, 255),
    Color3.fromRGB(90, 40, 130),
    Color3.fromRGB(75, 50, 95),
    Color3.fromRGB(100, 210, 140),
    Color3.fromRGB(230, 180, 80)
)

--==============================================================
-- 29. THEME: TURQUOISE
--==============================================================

THEMES.Turquoise = createTheme(
    Color3.fromRGB(10, 24, 25),
    Color3.fromRGB(18, 36, 38),
    Color3.fromRGB(25, 48, 50),
    Color3.fromRGB(35, 60, 63),
    Color3.fromRGB(225, 250, 250),
    Color3.fromRGB(130, 175, 175),
    Color3.fromRGB(45, 220, 200),
    Color3.fromRGB(30, 100, 100),
    Color3.fromRGB(50, 85, 85),
    Color3.fromRGB(100, 210, 140),
    Color3.fromRGB(230, 180, 80)
)

--==============================================================
-- 30. THEME: NOVA MODE
--==============================================================

THEMES["NOVA MODE"] = createTheme(
    Color3.fromRGB(16, 12, 28),
    Color3.fromRGB(25, 18, 40),
    Color3.fromRGB(36, 26, 55),
    Color3.fromRGB(48, 35, 72),
    Color3.fromRGB(255, 245, 230),
    Color3.fromRGB(180, 155, 195),
    Color3.fromRGB(160, 90, 255),
    Color3.fromRGB(95, 50, 135),
    Color3.fromRGB(75, 55, 100),
    Color3.fromRGB(120, 230, 150),
    Color3.fromRGB(245, 200, 80)
)

--==============================================================
-- 31. STATE
--==============================================================

local State = {
    CurrentTheme = THEMES[SETTINGS.Theme],

    CurrentTab = CONFIG.DefaultTab,

    WindowVisible = true,
    LauncherVisible = true,

    SearchText = "",

    Controls = {},
    Notifications = {},
    NotificationHistory = {},

    Connections = {},
    Pages = {},
    Navigation = {},
    Widgets = {},

    Pinned = {},
    CommandList = {},

    Destroyed = false,

    FPS = 0,
    Ping = 0,

    StopwatchRunning = false,
    TimerRunning = false,

    MusicIndex = 1,
    MusicPlaying = false,

    PlaygroundRecord = 0,
    PlaygroundRunning = false,

    PaletteOpen = false,
    PaletteSelection = 1,

    CurrentLocale = SETTINGS.Language,
}

--==============================================================
-- 32. CONNECTION REGISTRY
--==============================================================

-- Accepts a connection:      addConnection(signal:Connect(fn))
-- or a signal and callback:  addConnection(signal, fn)
local function addConnection(connection, callback)
    if callback ~= nil then
        connection = connection:Connect(callback)
    end

    table.insert(State.Connections, connection)
    return connection
end

--==============================================================
-- 33. UTILITY FUNCTIONS
--==============================================================

local function create(className, properties, parent)
    local object = Instance.new(className)

    for key, value in pairs(properties or {}) do
        object[key] = value
    end

    if parent then
        object.Parent = parent
    end

    return object
end

local function round(parent, radius)
    create("UICorner", {
        CornerRadius = UDim.new(
            0,
            radius or SETTINGS.CornerRadius
        ),
    }, parent)
end

local function stroke(parent, color, thickness)
    -- stroke(obj, 1) is accepted as shorthand for a thickness
    if typeof(color) == "number" then
        thickness = color
        color = nil
    end

    create("UIStroke", {
        Color = color or State.CurrentTheme.Border,
        Thickness = thickness or 1,
    }, parent)
end

local function padding(parent, amount)
    create("UIPadding", {
        PaddingTop = UDim.new(0, amount),
        PaddingBottom = UDim.new(0, amount),
        PaddingLeft = UDim.new(0, amount),
        PaddingRight = UDim.new(0, amount),
    }, parent)
end

local function listLayout(parent, gap, direction)
    return create("UIListLayout", {
        Padding = UDim.new(0, gap or 8),
        FillDirection = direction or Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, parent)
end

local function tween(object, properties, duration)
    if SETTINGS.ReducedMotion or not SETTINGS.Motion then
        for key, value in pairs(properties) do
            object[key] = value
        end
        return nil
    end

    local speed = SETTINGS.AnimationSpeed

    if speed == "Fast" then
        duration = duration or 0.1
    elseif speed == "Slow" then
        duration = duration or 0.35
    else
        duration = duration or CONFIG.AnimationSpeed
    end

    local animation = TweenService:Create(
        object,
        TweenInfo.new(
            duration,
            Enum.EasingStyle.Quart,
            Enum.EasingDirection.Out
        ),
        properties
    )

    animation:Play()
    return animation
end

local function currentTheme()
    return State.CurrentTheme
end

local function makeLabel(
    parent,
    text,
    size,
    color,
    font
)
    local fontSize = size or 14

    if SETTINGS.FontSize == "Small" then
        fontSize = math.max(10, fontSize - 2)
    elseif SETTINGS.FontSize == "Large" then
        fontSize = fontSize + 2
    end

    return create("TextLabel", {
        BackgroundTransparency = 1,

        Text = text or "",

        TextColor3 = color or currentTheme().Text,

        TextSize = fontSize,

        Font = font or CONFIG.Font,

        TextXAlignment = Enum.TextXAlignment.Left,

        TextYAlignment = Enum.TextYAlignment.Center,

        AutomaticSize = Enum.AutomaticSize.Y,

        Size = UDim2.new(1, 0, 0, 0),

        TextWrapped = true,
    }, parent)
end

local function makeButton(parent, text, height)
    local button = create("TextButton", {
        AutoButtonColor = false,

        BackgroundColor3 = currentTheme().Surface,

        Text = text,

        TextColor3 = currentTheme().Text,

        Font = CONFIG.Font,

        TextSize = 13,

        Size = UDim2.new(1, 0, 0, height or 36),
    }, parent)

    round(button, 8)
    stroke(button)

    return button
end

local function makeCard(parent, height)
    local card = create("Frame", {
        BackgroundColor3 = currentTheme().PanelAlt,

        Size = UDim2.new(1, 0, 0, height or 80),

        AutomaticSize = Enum.AutomaticSize.Y,
    }, parent)

    round(card, SETTINGS.CornerRadius)
    stroke(card)
    padding(card, 12)

    return card
end

local function makeSection(parent, titleText, descriptionText)
    local section = create("Frame", {
        BackgroundTransparency = 1,

        Size = UDim2.new(1, 0, 0, 0),

        AutomaticSize = Enum.AutomaticSize.Y,
    }, parent)

    listLayout(section, 6)

    makeLabel(
        section,
        titleText,
        15,
        currentTheme().Text,
        CONFIG.FontBold
    )

    if descriptionText and descriptionText ~= "" then
        makeLabel(
            section,
            descriptionText,
            12,
            currentTheme().Muted
        )
    end

    return section
end

local function clearChildren(container)
    for _, child in ipairs(container:GetChildren()) do
        if not child:IsA("UIListLayout")
            and not child:IsA("UIPadding")
            and not child:IsA("UIGridLayout") then

            child:Destroy()
        end
    end
end

--==============================================================
-- 34. COLOR UTILITIES
--==============================================================

local function hexToColor(hex)
    hex = string.gsub(hex, "#", "")

    if #hex ~= 6 then
        return Color3.new(1, 1, 1)
    end

    local r = tonumber(string.sub(hex, 1, 2), 16)
    local g = tonumber(string.sub(hex, 3, 4), 16)
    local b = tonumber(string.sub(hex, 5, 6), 16)

    return Color3.fromRGB(r, g, b)
end

local function colorToHex(color)
    return string.format(
        "#%02X%02X%02X",
        math.floor(color.R * 255),
        math.floor(color.G * 255),
        math.floor(color.B * 255)
    )
end

local function randomColor()
    return Color3.fromRGB(
        math.random(40, 255),
        math.random(40, 255),
        math.random(40, 255)
    )
end

--==============================================================
-- 35. UI ROOT
--==============================================================

local ScreenGui = create("ScreenGui", {
    Name = "UltimateNovaUI",

    ResetOnSpawn = false,

    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,

    IgnoreGuiInset = false,
}, PlayerGui)

local Root = create("Frame", {
    Name = "Root",

    BackgroundTransparency = 1,

    Size = UDim2.fromScale(1, 1),
}, ScreenGui)

--==============================================================
-- 36. LAUNCHER
--==============================================================

local Launcher = create("TextButton", {
    Name = "Launcher",

    Text = "N",

    Font = Enum.Font.GothamBlack,

    TextSize = 23,

    TextColor3 = currentTheme().Text,

    BackgroundColor3 = currentTheme().Accent,

    AutoButtonColor = false,

    Size = UDim2.fromOffset(
        CONFIG.LauncherSize,
        CONFIG.LauncherSize
    ),

    Position = UDim2.new(
        0,
        24,
        0.5,
        -CONFIG.LauncherSize / 2
    ),

    Visible = true,
}, Root)

round(Launcher, 16)
stroke(Launcher, currentTheme().Accent, 2)

--==============================================================
-- 37. MAIN WINDOW
--==============================================================

local Window = create("Frame", {
    Name = "Window",

    BackgroundColor3 = currentTheme().Background,

    Size = UDim2.fromOffset(
        CONFIG.WindowSize.X,
        CONFIG.WindowSize.Y
    ),

    Position = UDim2.new(
        0.5,
        -CONFIG.WindowSize.X / 2,
        0.5,
        -CONFIG.WindowSize.Y / 2
    ),

    Visible = true,

    ClipsDescendants = true,
}, Root)

round(Window, SETTINGS.CornerRadius)
stroke(Window, currentTheme().Border)

--==============================================================
-- 38. HEADER
--==============================================================

local TopBar = create("Frame", {
    Name = "TopBar",

    BackgroundColor3 = currentTheme().Panel,

    Size = UDim2.new(1, 0, 0, 50),
}, Window)

round(TopBar, SETTINGS.CornerRadius)

local TopBarCover = create("Frame", {
    BackgroundColor3 = currentTheme().Panel,

    BorderSizePixel = 0,

    Size = UDim2.new(1, 0, 0, 14),

    Position = UDim2.new(0, 0, 1, -14),
}, TopBar)

local Brand = makeLabel(
    TopBar,
    "  ULTIMATE / NOVA",
    15,
    currentTheme().Text,
    CONFIG.FontBold
)

Brand.Size = UDim2.new(0, 220, 1, 0)
Brand.Position = UDim2.new(0, 12, 0, 0)

local VersionLabel = makeLabel(
    TopBar,
    CONFIG.Version,
    11,
    currentTheme().Muted
)

VersionLabel.Size = UDim2.new(0, 120, 1, 0)
VersionLabel.Position = UDim2.new(0, 230, 0, 0)

--==============================================================
-- 39. HEADER TIME
--==============================================================

local HeaderClock = makeLabel(
    TopBar,
    "00:00",
    12,
    currentTheme().Text
)

HeaderClock.Size = UDim2.fromOffset(48, 32)
HeaderClock.Position = UDim2.new(1, -276, 0, 9)
HeaderClock.TextXAlignment = Enum.TextXAlignment.Center

--==============================================================
-- 40. HEADER FPS
--==============================================================

local HeaderFPS = makeLabel(
    TopBar,
    "FPS: --",
    11,
    currentTheme().Muted
)

HeaderFPS.Size = UDim2.fromOffset(58, 32)
HeaderFPS.Position = UDim2.new(1, -222, 0, 9)

--==============================================================
-- 41. HEADER AVATAR
--==============================================================

local HeaderAvatar = create("ImageLabel", {
    Name = "HeaderAvatar",

    BackgroundColor3 = currentTheme().Surface,

    Size = UDim2.fromOffset(32, 32),

    Position = UDim2.new(1, -158, 0, 9),

    Image = "",

    ScaleType = Enum.ScaleType.Crop,
}, TopBar)

round(HeaderAvatar, 16)

--==============================================================
-- 42. HEADER QUICK SETTINGS
--==============================================================

local QuickSettingsButton = makeButton(
    TopBar,
    "⚙",
    32
)

QuickSettingsButton.Size = UDim2.fromOffset(32, 32)
QuickSettingsButton.Position = UDim2.new(1, -120, 0, 9)

--==============================================================
-- 43. HEADER MINIMIZE / CLOSE
--==============================================================

local CloseButton = makeButton(
    TopBar,
    "×",
    32
)

CloseButton.Size = UDim2.fromOffset(32, 32)
CloseButton.Position = UDim2.new(1, -44, 0, 9)
CloseButton.TextSize = 22

local MinimizeButton = makeButton(
    TopBar,
    "–",
    32
)

MinimizeButton.Size = UDim2.fromOffset(32, 32)
MinimizeButton.Position = UDim2.new(1, -82, 0, 9)
MinimizeButton.TextSize = 20

--==============================================================
-- 44. SIDEBAR
--==============================================================

local Sidebar = create("Frame", {
    Name = "Sidebar",

    BackgroundColor3 = currentTheme().Panel,

    Size = UDim2.new(0, 176, 1, -50),

    Position = UDim2.new(0, 0, 0, 50),
}, Window)

local SidebarContent = create("ScrollingFrame", {
    Name = "SidebarContent",

    BackgroundTransparency = 1,

    BorderSizePixel = 0,

    Size = UDim2.new(1, -8, 1, -12),

    Position = UDim2.new(0, 4, 0, 6),

    CanvasSize = UDim2.new(0, 0, 0, 0),

    AutomaticCanvasSize = Enum.AutomaticSize.Y,

    ScrollBarThickness = 3,
}, Sidebar)

padding(SidebarContent, 8)
listLayout(SidebarContent, 5)

--==============================================================
-- 45. CONTENT
--==============================================================

local Content = create("Frame", {
    Name = "Content",

    BackgroundColor3 = currentTheme().Background,

    Size = UDim2.new(1, -176, 1, -50),

    Position = UDim2.new(0, 176, 0, 50),
}, Window)

local ContentHeader = create("Frame", {
    Name = "ContentHeader",

    BackgroundTransparency = 1,

    Size = UDim2.new(1, -24, 0, 54),

    Position = UDim2.new(0, 12, 0, 6),
}, Content)

local PageTitle = makeLabel(
    ContentHeader,
    "Home",
    22,
    currentTheme().Text,
    CONFIG.FontBold
)

PageTitle.Size = UDim2.new(1, 0, 1, 0)

local PageDescription = makeLabel(
    ContentHeader,
    "",
    12,
    currentTheme().Muted
)

PageDescription.Position = UDim2.new(0, 0, 0, 32)
PageDescription.Size = UDim2.new(1, 0, 0, 0)

local PageArea = create("ScrollingFrame", {
    Name = "PageArea",

    BackgroundTransparency = 1,

    BorderSizePixel = 0,

    Size = UDim2.new(1, -24, 1, -72),

    Position = UDim2.new(0, 12, 0, 68),

    CanvasSize = UDim2.new(0, 0, 0, 0),

    AutomaticCanvasSize = Enum.AutomaticSize.Y,

    ScrollBarThickness = 4,
}, Content)

padding(PageArea, 4)
listLayout(PageArea, 12)

--==============================================================
-- 46. NOTIFICATION LAYER
--==============================================================

local NotificationLayer = create("Frame", {
    Name = "NotificationLayer",

    BackgroundTransparency = 1,

    Size = UDim2.new(0, 300, 1, -24),

    Position = UDim2.new(1, -312, 0, 12),
}, Root)

listLayout(NotificationLayer, 8)

--==============================================================
-- 47. TOOLTIP LAYER
--==============================================================

local TooltipLayer = create("Frame", {
    Name = "TooltipLayer",

    BackgroundTransparency = 1,

    Size = UDim2.fromScale(1, 1),

    ZIndex = 100,
}, Root)

--==============================================================
-- 48. MODAL LAYER
--==============================================================

local ModalLayer = create("Frame", {
    Name = "ModalLayer",

    BackgroundTransparency = 1,

    Size = UDim2.fromScale(1, 1),

    Visible = false,

    ZIndex = 90,
}, Root)

local ModalOverlay = create("TextButton", {
    Name = "ModalOverlay",

    Text = "",

    AutoButtonColor = false,

    BackgroundColor3 = Color3.fromRGB(0, 0, 0),

    BackgroundTransparency = 0.4,

    Size = UDim2.fromScale(1, 1),

    ZIndex = 90,
}, ModalLayer)

local ModalContainer = create("Frame", {
    Name = "ModalContainer",
    Active = true,

    BackgroundColor3 = currentTheme().Panel,

    Size = UDim2.fromOffset(360, 220),

    Position = UDim2.new(0.5, -180, 0.5, -110),

    ZIndex = 91,
}, ModalLayer)

round(ModalContainer, 12)
stroke(ModalContainer)
padding(ModalContainer, 12)

--==============================================================
-- 49. SEARCH
--==============================================================

local SearchFrame = create("Frame", {
    Name = "SearchFrame",

    BackgroundColor3 = currentTheme().Surface,

    Size = UDim2.fromOffset(180, 30),

    Position = UDim2.new(1, -474, 0, 10),
}, TopBar)

round(SearchFrame, 8)
stroke(SearchFrame)

local SearchBox = create("TextBox", {
    Name = "SearchBox",

    BackgroundTransparency = 1,

    PlaceholderText = CONFIG.SearchPlaceholder,

    PlaceholderColor3 = currentTheme().Muted,

    Text = "",

    TextColor3 = currentTheme().Text,

    Font = CONFIG.Font,

    TextSize = 12,

    ClearTextOnFocus = false,

    Size = UDim2.new(1, -12, 1, 0),

    Position = UDim2.new(0, 6, 0, 0),

    TextXAlignment = Enum.TextXAlignment.Left,
}, SearchFrame)

--==============================================================
-- 50. WIDGET REGISTRY
--==============================================================

State.Widgets = {
    Dropdown = {},
    ColorPicker = {},
    MultiSelect = {},
    KeybindSelector = {},
    ProgressBar = {},
    Spinner = {},
    Modal = {},
    Tooltip = {},
    ContextMenu = {},
}

--==============================================================
-- 51. PAGE REGISTRY
--==============================================================

local function registerPage(name, description, builder)
    State.Pages[name] = {
        Description = description,
        Builder = builder,
    }
end

--==============================================================
-- 52. CONTROL REGISTRY
--==============================================================

local function registerControl(name, object, kind, value)
    local control = {
        Name = name,
        Object = object,
        Kind = kind,
        Value = value,
    }

    table.insert(State.Controls, control)

    return control
end

--==============================================================
-- 53. END PART 1
--==============================================================

-- PART 1 establishes:
-- CONFIG
-- SETTINGS
-- LOCALE
-- THEMES (25 palettes)
-- STATE
-- UI utilities
-- Root UI
-- Header
-- Sidebar
-- Content
-- Notification layer
-- Modal layer
-- Search
-- Widget registry
-- Page registry
-- Control registry
--
-- PART 2 will continue with:
-- Notification queue and history
-- Dropdown
-- ColorPicker
-- MultiSelect
-- KeybindSelector
-- ProgressBar
-- Spinner
-- Modal Dialog
-- Tooltip
-- ContextMenu
--
-- PART 3 will continue with:
-- New pages
-- Clock
-- Player Info
-- Server Info
-- Music Player
-- FPS & Ping
-- Playground
-- Export / Import
--
-- PART 4 will continue with:
-- Settings
-- Command Palette
-- Navigation
-- Search
-- Animation
-- Audio
-- Splash Screen
-- Easter Egg
-- Cleanup
--==============================================================
-- ULTIMATE / NOVA
-- PART 2 OF 4
-- WIDGETS, TOAST QUEUE, MODALS, INPUT CONTROLS
--==============================================================

--==============================================================
-- 54. TOAST QUEUE
--==============================================================

local ToastQueue = {}
local ToastBusy = false

local ToastIcons = {
    info = "ℹ",
    success = "✓",
    warn = "⚠",
    error = "✕",
}

local ToastColors = {
    info = Color3.fromRGB(100, 160, 255),
    success = Color3.fromRGB(90, 210, 140),
    warn = Color3.fromRGB(235, 180, 70),
    error = Color3.fromRGB(235, 80, 90),
}

local function processToastQueue()
    if ToastBusy then
        return
    end

    ToastBusy = true

    task.spawn(function()
        while #ToastQueue > 0 do
            local item = table.remove(ToastQueue, 1)

            local toast = create("Frame", {
                BackgroundColor3 = currentTheme().Panel,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 72),
            }, NotificationLayer)

            round(toast, SETTINGS.CornerRadius)
            stroke(toast)
            padding(toast, 10)

            local icon = makeLabel(
                toast,
                ToastIcons[item.Type] or ToastIcons.info,
                20,
                ToastColors[item.Type] or ToastColors.info
            )

            icon.Size = UDim2.fromOffset(28, 28)

            local title = makeLabel(
                toast,
                item.Title,
                14,
                currentTheme().Text,
                CONFIG.FontBold
            )

            title.Position = UDim2.new(0, 34, 0, 0)
            title.Size = UDim2.new(1, -34, 0, 24)

            local message = makeLabel(
                toast,
                item.Message,
                12,
                currentTheme().Muted
            )

            message.Position = UDim2.new(0, 34, 0, 24)
            message.Size = UDim2.new(1, -34, 0, 0)

            toast.BackgroundTransparency = 1

            tween(toast, {
                BackgroundTransparency = 0,
            }, 0.2)

            table.insert(State.Notifications, toast)

            local historyEntry = {
                Title = item.Title,
                Message = item.Message,
                Type = item.Type,
                Time = os.date("%H:%M:%S"),
            }
            table.insert(State.NotificationHistory, historyEntry)

            if State.OnHistory then
                State.OnHistory(historyEntry)
            end

            if #State.NotificationHistory > CONFIG.MaxHistory then
                table.remove(State.NotificationHistory, 1)
            end

            task.wait(item.Duration or CONFIG.NotificationDuration)

            if toast and toast.Parent then
                tween(toast, {
                    BackgroundTransparency = 1,
                }, 0.2)

                task.wait(0.2)
                toast:Destroy()
            end
        end

        ToastBusy = false
    end)
end

local function pushToast(title, message, toastType, duration)
    if not SETTINGS.Notifications then
        return
    end

    toastType = toastType or "info"

    table.insert(ToastQueue, {
        Title = title or L("Information"),
        Message = message or "",
        Type = toastType,
        Duration = duration,
    })

    while #ToastQueue > CONFIG.MaxNotifications do
        table.remove(ToastQueue, 1)
    end

    processToastQueue()
end

--==============================================================
-- 55. DROPDOWN
--==============================================================

local function addDropdown(
    parent,
    title,
    options,
    defaultValue,
    callback
)
    local card = makeCard(parent, 70)
    listLayout(card, 8)

    makeLabel(
        card,
        title,
        14,
        currentTheme().Text,
        CONFIG.FontBold
    )

    local button = makeButton(
        card,
        tostring(defaultValue or "Select...") .. "  ▾",
        34
    )

    button.TextXAlignment = Enum.TextXAlignment.Left

    local dropdownFrame = create("Frame", {
        BackgroundColor3 = currentTheme().Panel,
        ClipsDescendants = true,
        Size = UDim2.new(1, 0, 0, 0),
        Visible = false,
    }, card)

    round(dropdownFrame, 8)
    stroke(dropdownFrame)

    local optionLayout = listLayout(dropdownFrame, 4)
    padding(dropdownFrame, 5)

    local selected = defaultValue
    local expanded = false

    local function closeDropdown()
        expanded = false

        tween(dropdownFrame, {
            Size = UDim2.new(1, 0, 0, 0),
        }, 0.15)

        task.wait(0.15)
        dropdownFrame.Visible = false
    end

    local function openDropdown()
        expanded = true
        dropdownFrame.Visible = true

        local height = math.min(
            #options * 34 + 10,
            180
        )

        tween(dropdownFrame, {
            Size = UDim2.new(1, 0, 0, height),
        }, 0.2)
    end

    for _, option in ipairs(options) do
        local optionButton = makeButton(
            dropdownFrame,
            tostring(option),
            30
        )

        optionButton.TextXAlignment = Enum.TextXAlignment.Left

        addConnection(optionButton.Activated:Connect(function()
            selected = option

            button.Text = tostring(selected) .. "  ▾"

            closeDropdown()

            if callback then
                callback(selected)
            end
        end))
    end

    addConnection(button.Activated:Connect(function()
        if expanded then
            closeDropdown()
        else
            openDropdown()
        end
    end))

    return {
        Object = card,

        Get = function()
            return selected
        end,

        Set = function(value)
            if table.find(options, value) then
                selected = value
                button.Text = tostring(selected) .. "  ▾"
            end
        end,
    }
end

--==============================================================
-- 56. RGB COLOR PICKER
--==============================================================

local function addColorPicker(
    parent,
    title,
    defaultColor,
    callback
)
    local card = makeCard(parent, 110)
    listLayout(card, 8)

    makeLabel(
        card,
        title,
        14,
        currentTheme().Text,
        CONFIG.FontBold
    )

    local preview = create("Frame", {
        BackgroundColor3 = defaultColor or Color3.new(1, 1, 1),
        Size = UDim2.new(1, 0, 0, 28),
    }, card)

    round(preview, 6)
    stroke(preview)

    local values = {
        R = math.floor((defaultColor or Color3.new(1, 1, 1)).R * 255),
        G = math.floor((defaultColor or Color3.new(1, 1, 1)).G * 255),
        B = math.floor((defaultColor or Color3.new(1, 1, 1)).B * 255),
    }

    local function updateColor()
        local color = Color3.fromRGB(
            values.R,
            values.G,
            values.B
        )

        preview.BackgroundColor3 = color

        if callback then
            callback(color)
        end
    end

    local function createRGBRow(channel)
        local row = create("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 30),
        }, card)

        local label = makeLabel(
            row,
            channel,
            12,
            currentTheme().Text,
            CONFIG.FontBold
        )

        label.Size = UDim2.fromOffset(22, 30)

        local valueLabel = makeLabel(
            row,
            tostring(values[channel]),
            12,
            currentTheme().Muted
        )

        valueLabel.Size = UDim2.fromOffset(35, 30)
        valueLabel.Position = UDim2.new(1, -35, 0, 0)

        local bar = create("Frame", {
            BackgroundColor3 = currentTheme().Surface,
            Size = UDim2.new(1, -60, 0, 8),
            Position = UDim2.new(0, 30, 0.5, -4),
        }, row)

        round(bar, 5)

        local fill = create("Frame", {
            BackgroundColor3 = currentTheme().Accent,
            Size = UDim2.new(values[channel] / 255, 0, 1, 0),
        }, bar)

        round(fill, 5)

        local active = false

        local function update(input)
            local relative = math.clamp(
                (input.Position.X - bar.AbsolutePosition.X)
                    / math.max(bar.AbsoluteSize.X, 1),
                0,
                1
            )

            values[channel] = math.floor(relative * 255)

            fill.Size = UDim2.new(relative, 0, 1, 0)

            valueLabel.Text = tostring(values[channel])

            updateColor()
        end

        addConnection(bar.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then

                active = true
                update(input)
            end
        end))

        addConnection(UserInputService.InputChanged:Connect(function(input)
            if active and (
                input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch
            ) then
                update(input)
            end
        end))

        addConnection(UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then

                active = false
            end
        end))
    end

    createRGBRow("R")
    createRGBRow("G")
    createRGBRow("B")

    return {
        Object = card,

        Get = function()
            return Color3.fromRGB(
                values.R,
                values.G,
                values.B
            )
        end,

        Set = function(color)
            values.R = math.floor(color.R * 255)
            values.G = math.floor(color.G * 255)
            values.B = math.floor(color.B * 255)
            updateColor()
        end,
    }
end

--==============================================================
-- 57. MULTISELECT
--==============================================================

local function addMultiSelect(
    parent,
    title,
    options,
    defaults,
    callback
)
    local card = makeCard(parent, 100)
    listLayout(card, 8)

    makeLabel(
        card,
        title,
        14,
        currentTheme().Text,
        CONFIG.FontBold
    )

    local selected = {}

    for _, value in ipairs(defaults or {}) do
        selected[value] = true
    end

    local container = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, card)

    listLayout(container, 5)

    for _, option in ipairs(options) do
        local row = create("Frame", {
            BackgroundColor3 = currentTheme().Surface,
            Size = UDim2.new(1, 0, 0, 34),
        }, container)

        round(row, 6)

        local check = makeButton(
            row,
            selected[option] and "✓" or "",
            24
        )

        check.Size = UDim2.fromOffset(24, 24)
        check.Position = UDim2.new(0, 5, 0, 5)

        local label = makeLabel(
            row,
            tostring(option),
            13,
            currentTheme().Text
        )

        label.Position = UDim2.new(0, 36, 0, 0)
        label.Size = UDim2.new(1, -42, 1, 0)

        addConnection(row.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then

                selected[option] = not selected[option]

                check.Text = selected[option] and "✓" or ""

                local result = {}

                for key, value in pairs(selected) do
                    if value then
                        table.insert(result, key)
                    end
                end

                if callback then
                    callback(result)
                end
            end
        end))
    end

    return {
        Object = card,

        Get = function()
            local result = {}

            for key, value in pairs(selected) do
                if value then
                    table.insert(result, key)
                end
            end

            return result
        end,
    }
end

--==============================================================
-- 58. KEYBIND SELECTOR
--==============================================================

local function addKeybindSelector(
    parent,
    title,
    defaultKey,
    callback
)
    local card = makeCard(parent, 54)

    local row = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 32),
    }, card)

    local label = makeLabel(
        row,
        title,
        13,
        currentTheme().Text,
        CONFIG.FontBold
    )

    label.Size = UDim2.new(1, -110, 1, 0)

    local button = makeButton(
        row,
        defaultKey and defaultKey.Name or "None",
        32
    )

    button.Size = UDim2.fromOffset(100, 32)
    button.Position = UDim2.new(1, -100, 0, 0)

    local selectedKey = defaultKey
    local listening = false

    addConnection(button.Activated:Connect(function()
        listening = true
        button.Text = "Press key..."
    end))

    addConnection(UserInputService.InputBegan:Connect(function(input, processed)
        if processed or not listening then
            return
        end

        if input.UserInputType == Enum.UserInputType.Keyboard then
            selectedKey = input.KeyCode

            button.Text = selectedKey.Name

            listening = false

            if callback then
                callback(selectedKey)
            end
        end
    end))

    return {
        Object = card,

        Get = function()
            return selectedKey
        end,
    }
end

--==============================================================
-- 59. PROGRESS BAR
--==============================================================

local function addProgressBar(
    parent,
    title,
    initial,
    maximum
)
    maximum = maximum or 100

    local card = makeCard(parent, 70)
    listLayout(card, 8)

    local heading = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 22),
    }, card)

    local label = makeLabel(
        heading,
        title,
        13,
        currentTheme().Text,
        CONFIG.FontBold
    )

    label.Size = UDim2.new(1, -60, 1, 0)

    local valueLabel = makeLabel(
        heading,
        tostring(initial or 0) .. "%",
        12,
        currentTheme().Muted
    )

    valueLabel.Size = UDim2.fromOffset(60, 22)
    valueLabel.Position = UDim2.new(1, -60, 0, 0)

    local bar = create("Frame", {
        BackgroundColor3 = currentTheme().Surface,
        Size = UDim2.new(1, 0, 0, 12),
    }, card)

    round(bar, 6)

    local fill = create("Frame", {
        BackgroundColor3 = currentTheme().Accent,
        Size = UDim2.new(
            math.clamp((initial or 0) / maximum, 0, 1),
            0,
            1,
            0
        ),
    }, bar)

    round(fill, 6)

    local value = initial or 0

    return {
        Object = card,

        Get = function()
            return value
        end,

        Set = function(newValue, animate)
            value = math.clamp(newValue, 0, maximum)

            valueLabel.Text = tostring(value) .. "%"

            local size = UDim2.new(
                value / maximum,
                0,
                1,
                0
            )

            if animate then
                tween(fill, {
                    Size = size,
                }, 0.25)
            else
                fill.Size = size
            end
        end,
    }
end

--==============================================================
-- 60. SPINNER
--==============================================================

local function addSpinner(parent, title)
    local card = makeCard(parent, 60)

    local spinner = create("Frame", {
        BackgroundColor3 = currentTheme().Accent,
        Size = UDim2.fromOffset(28, 28),
    }, card)

    round(spinner, 14)

    local inner = create("Frame", {
        BackgroundColor3 = currentTheme().PanelAlt,
        Size = UDim2.fromOffset(14, 14),
        Position = UDim2.fromOffset(7, 7),
    }, spinner)

    round(inner, 7)

    local label = makeLabel(
        card,
        title or "Loading...",
        13,
        currentTheme().Text
    )

    label.Position = UDim2.new(0, 40, 0, 0)
    label.Size = UDim2.new(1, -40, 1, 0)

    local running = false
    local connection

    local function start()
        if running then
            return
        end

        running = true

        connection = addConnection(
            RunService.RenderStepped:Connect(function(delta)
                spinner.Rotation = spinner.Rotation
                    + delta * 180
            end)
        )
    end

    local function stop()
        running = false

        if connection and connection.Connected then
            connection:Disconnect()
        end

        spinner.Rotation = 0
    end

    return {
        Object = card,
        Start = start,
        Stop = stop,
        IsRunning = function()
            return running
        end,
    }
end

--==============================================================
-- 61. MODAL DIALOG
--==============================================================

local ModalOpen = false

local function closeModal()
    if not ModalOpen then
        return
    end

    ModalOpen = false

    tween(ModalContainer, {
        Size = UDim2.fromOffset(300, 180),
        BackgroundTransparency = 1,
    }, 0.15)

    tween(ModalOverlay, {
        BackgroundTransparency = 1,
    }, 0.15)

    task.wait(0.15)

    if not ModalOpen then
        ModalLayer.Visible = false
    end
end

local function showModal(
    title,
    message,
    confirmText,
    cancelText,
    callback
)
    if ModalOpen then
        return
    end

    ModalOpen = true

    for _, child in ipairs(ModalContainer:GetChildren()) do
        child:Destroy()
    end

    round(ModalContainer, 12)
    stroke(ModalContainer)
    padding(ModalContainer, 12)
    listLayout(ModalContainer, 8)

    ModalLayer.Visible = true

    ModalContainer.Size = UDim2.fromOffset(300, 180)
    ModalContainer.BackgroundTransparency = 1

    ModalOverlay.BackgroundTransparency = 1

    tween(ModalOverlay, {
        BackgroundTransparency = 0.4,
    }, 0.2)

    tween(ModalContainer, {
        Size = UDim2.fromOffset(360, 220),
        BackgroundTransparency = 0,
    }, 0.2)

    makeLabel(
        ModalContainer,
        title or "Confirm",
        18,
        currentTheme().Text,
        CONFIG.FontBold
    )

    makeLabel(
        ModalContainer,
        message or "",
        13,
        currentTheme().Muted
    )

    local buttonRow = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 36),
    }, ModalContainer)

    listLayout(
        buttonRow,
        8,
        Enum.FillDirection.Horizontal
    )

    local cancelButton = makeButton(
        buttonRow,
        cancelText or "Cancel",
        34
    )

    cancelButton.Size = UDim2.new(0.5, -4, 1, 0)

    local confirmButton = makeButton(
        buttonRow,
        confirmText or "Confirm",
        34
    )

    confirmButton.Size = UDim2.new(0.5, -4, 1, 0)
    confirmButton.BackgroundColor3 = currentTheme().Accent

    addConnection(cancelButton.Activated:Connect(function()
        closeModal()
    end))

    addConnection(confirmButton.Activated:Connect(function()
        closeModal()

        if callback then
            callback()
        end
    end))

end

--==============================================================
-- 62. TOOLTIP
--==============================================================

addConnection(ModalOverlay.Activated:Connect(function()
    closeModal()
end))

State.CloseModal = closeModal

local TooltipObject

local function showTooltip(text, position)
    if TooltipObject then
        TooltipObject:Destroy()
    end

    TooltipObject = create("Frame", {
        BackgroundColor3 = currentTheme().Panel,
        Size = UDim2.fromOffset(220, 40),
        Position = position,
        ZIndex = 100,
    }, TooltipLayer)

    round(TooltipObject, 8)
    stroke(TooltipObject)
    padding(TooltipObject, 8)

    local label = makeLabel(
        TooltipObject,
        text,
        12,
        currentTheme().Text
    )

    label.ZIndex = 101

    TooltipObject.Visible = true
end

local function hideTooltip()
    if TooltipObject then
        TooltipObject:Destroy()
        TooltipObject = nil
    end
end

local function attachTooltip(object, text)
    addConnection(object.MouseEnter:Connect(function()
        showTooltip(
            text,
            UDim2.fromOffset(
                object.AbsolutePosition.X,
                object.AbsolutePosition.Y
                    + object.AbsoluteSize.Y
                    + 4
            )
        )
    end))

    addConnection(object.MouseLeave:Connect(function()
        hideTooltip()
    end))
end

--==============================================================
-- 63. CONTEXT MENU
--==============================================================

local ContextMenuObject

local function closeContextMenu()
    if ContextMenuObject then
        ContextMenuObject:Destroy()
        ContextMenuObject = nil
    end
end

local function showContextMenu(position, options)
    closeContextMenu()

    ContextMenuObject = create("Frame", {
        BackgroundColor3 = currentTheme().Panel,
        Size = UDim2.fromOffset(180, 0),
        Position = position,
        AutomaticSize = Enum.AutomaticSize.Y,
        ZIndex = 80,
    }, Root)

    round(ContextMenuObject, 8)
    stroke(ContextMenuObject)
    padding(ContextMenuObject, 6)
    listLayout(ContextMenuObject, 4)

    for _, option in ipairs(options) do
        local button = makeButton(
            ContextMenuObject,
            option.Name,
            32
        )

        button.ZIndex = 81

        addConnection(button.Activated:Connect(function()
            closeContextMenu()

            if option.Callback then
                option.Callback()
            end
        end))
    end
end

local function attachContextMenu(object, options)
    addConnection(object.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton2 then
            showContextMenu(
                UDim2.fromOffset(
                    input.Position.X,
                    input.Position.Y
                ),
                options
            )
        end
    end))
end

--==============================================================
-- 64. WIDGET REGISTRATION
--==============================================================

State.Widgets.Dropdown = addDropdown
State.Widgets.ColorPicker = addColorPicker
State.Widgets.MultiSelect = addMultiSelect
State.Widgets.KeybindSelector = addKeybindSelector
State.Widgets.ProgressBar = addProgressBar
State.Widgets.Spinner = addSpinner
State.Widgets.Modal = showModal
State.Widgets.Tooltip = attachTooltip
State.Widgets.ContextMenu = attachContextMenu
State.Widgets.Toast = pushToast

--==============================================================
-- 65. END PART 2
--==============================================================
-- PART 3: PAGES / DASHBOARD / LOCAL TOOLS
State.Pages = State.Pages or {}
State.PageObjects = State.PageObjects or {}
State.PageConnections = State.PageConnections or {}
State.PageRegistry = State.PageRegistry or {}

------------------------------------------------------------
-- PAGE UTILITIES
------------------------------------------------------------

local function createPageContainer(name)
    local page = create("Frame", {
        Name = name,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        Visible = false,
    })

    return page
end

local function createPageTitle(parent, title, subtitle)
    local titleLabel = makeLabel(parent, title, 22)
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.Size = UDim2.new(1, -20, 0, 34)

    local subtitleLabel = makeLabel(parent, subtitle or "", 12)
    subtitleLabel.Size = UDim2.new(1, -20, 0, 25)
    subtitleLabel.TextTransparency = 0.25

    return titleLabel, subtitleLabel
end

local function createInfoCard(parent, title, value)
    local card = create("Frame", {
        BackgroundColor3 = currentTheme().Panel,
        Size = UDim2.new(1, 0, 0, 76),
    }, parent)

    round(card, 12)
    stroke(card, 1)

    local titleLabel = makeLabel(card, title, 12)
    titleLabel.Position = UDim2.new(0, 14, 0, 10)
    titleLabel.Size = UDim2.new(1, -28, 0, 20)
    titleLabel.TextTransparency = 0.3

    local valueLabel = makeLabel(card, value or "-", 16)
    valueLabel.Position = UDim2.new(0, 14, 0, 32)
    valueLabel.Size = UDim2.new(1, -28, 0, 30)
    valueLabel.Font = Enum.Font.GothamMedium

    return card, valueLabel
end

local function createScrollablePage(parent)
    local scroll = create("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 4,
    }, parent)

    local layout = listLayout(scroll, 10)
    padding(scroll, 12)

    return scroll, layout
end

local function registerLocalPage(name, frame)
    State.Pages[name] = frame
    State.PageObjects[name] = frame
    State.PageRegistry[name] = frame
end

local function switchLocalPage(name)
    for pageName, page in pairs(State.Pages) do
        if typeof(page) == "Instance" then
            page.Visible = pageName == name
        end
    end

    State.CurrentPage = name
end

------------------------------------------------------------
-- PLAYER INFO PAGE
------------------------------------------------------------
do

local PlayerInfoPage = createPageContainer("PlayerInfoPage")
registerLocalPage("Player Info", PlayerInfoPage)

local playerScroll = createScrollablePage(PlayerInfoPage)

createPageTitle(
    playerScroll,
    "Player Info",
    "Local player information"
)

local playerCards = {}

playerCards.Name = {createInfoCard(
    playerScroll,
    "Username",
    LocalPlayer.Name
)}

playerCards.Display = {createInfoCard(
    playerScroll,
    "Display Name",
    LocalPlayer.DisplayName
)}

playerCards.UserId = {createInfoCard(
    playerScroll,
    "User ID",
    tostring(LocalPlayer.UserId)
)}

playerCards.AccountAge = {createInfoCard(
    playerScroll,
    "Account Age",
    tostring(LocalPlayer.AccountAge) .. " days"
)}

playerCards.Team = {createInfoCard(
    playerScroll,
    "Team",
    LocalPlayer.Team and LocalPlayer.Team.Name or "No Team"
)}

playerCards.Character = {createInfoCard(
    playerScroll,
    "Character",
    LocalPlayer.Character and "Loaded" or "Not Loaded"
)}

local function refreshPlayerInfo()
    playerCards.Display[2].Text = LocalPlayer.DisplayName
    playerCards.Team[2].Text =
        LocalPlayer.Team and LocalPlayer.Team.Name or "No Team"

    playerCards.Character[2].Text =
        LocalPlayer.Character and "Loaded" or "Not Loaded"
end

addConnection(LocalPlayer:GetPropertyChangedSignal("Team"), refreshPlayerInfo)
addConnection(LocalPlayer.CharacterAdded, refreshPlayerInfo)
addConnection(LocalPlayer.CharacterRemoving, refreshPlayerInfo)
end

------------------------------------------------------------
-- SERVER INFO PAGE
------------------------------------------------------------
do

local ServerInfoPage = createPageContainer("ServerInfoPage")
registerLocalPage("Server Info", ServerInfoPage)

local serverScroll = createScrollablePage(ServerInfoPage)

createPageTitle(
    serverScroll,
    "Server Info",
    "Session and experience information"
)

local serverCards = {}

serverCards.Place = {createInfoCard(
    serverScroll,
    "Place ID",
    tostring(game.PlaceId)
)}

serverCards.Job = {createInfoCard(
    serverScroll,
    "Session ID",
    game.JobId ~= "" and game.JobId or "Studio Session"
)}

serverCards.Players = {createInfoCard(
    serverScroll,
    "Players",
    tostring(#Players:GetPlayers())
)}

serverCards.GameName = {createInfoCard(
    serverScroll,
    "Experience",
    game.Name
)}

serverCards.Creator = {createInfoCard(
    serverScroll,
    "Creator ID",
    tostring(game.CreatorId)
)}

serverCards.Version = {createInfoCard(
    serverScroll,
    "Place Version",
    tostring(game.PlaceVersion)
)}

local function refreshServerInfo()
    serverCards.Players[2].Text =
        tostring(#Players:GetPlayers())
end

addConnection(Players.PlayerAdded, refreshServerInfo)
addConnection(Players.PlayerRemoving, refreshServerInfo)
end

------------------------------------------------------------
-- CLOCK PAGE
------------------------------------------------------------
do

local ClockPage = createPageContainer("ClockPage")
registerLocalPage("Clock", ClockPage)

local clockScroll = createScrollablePage(ClockPage)

createPageTitle(
    clockScroll,
    "Clock",
    "Local time and session clock"
)

local clockCard, clockLabel = createInfoCard(
    clockScroll,
    "Local Clock",
    "--:--:--"
)

local dateCard, dateLabel = createInfoCard(
    clockScroll,
    "Date",
    "----"
)

local uptimeCard, uptimeLabel = createInfoCard(
    clockScroll,
    "Session Uptime",
    "0 seconds"
)

local sessionStart = os.clock()

local function formatUptime(seconds)
    seconds = math.floor(seconds)

    local h = math.floor(seconds / 3600)
    local m = math.floor((seconds % 3600) / 60)
    local s = seconds % 60

    return string.format("%02d:%02d:%02d", h, m, s)
end

local clockConnection

clockConnection = RunService.Heartbeat:Connect(function()
    if not ClockPage.Visible then
        return
    end

    local now = os.date("*t")

    clockLabel.Text = string.format(
        "%02d:%02d:%02d",
        now.hour,
        now.min,
        now.sec
    )

    dateLabel.Text = string.format(
        "%04d-%02d-%02d",
        now.year,
        now.month,
        now.day
    )

    uptimeLabel.Text = formatUptime(os.clock() - sessionStart)
end)

addConnection(clockConnection)
end

------------------------------------------------------------
-- MUSIC PLAYER PAGE (UI DEMO)
------------------------------------------------------------
do

local MusicPage = createPageContainer("MusicPage")
registerLocalPage("Music Player", MusicPage)

local musicScroll = createScrollablePage(MusicPage)

createPageTitle(
    musicScroll,
    "Music Player",
    "Playback interface demo"
)

local musicStatusCard, musicStatusLabel =
    createInfoCard(musicScroll, "Status", "Stopped")

local trackCard, trackLabel =
    createInfoCard(musicScroll, "Track", "No Track Selected")

local musicControls = create("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 46),
})

musicControls.Parent = musicScroll

local musicButtonLayout = listLayout(musicControls, 8)
musicButtonLayout.FillDirection = Enum.FillDirection.Horizontal

local playButton = makeButton(musicControls, "Play Demo")
local pauseButton = makeButton(musicControls, "Pause")
local stopButton = makeButton(musicControls, "Stop")

for _, musicButton in ipairs({ playButton, pauseButton, stopButton }) do
    musicButton.Size = UDim2.new(1 / 3, -6, 1, 0)
end

local musicState = "Stopped"

local function updateMusicState(value)
    musicState = value
    musicStatusLabel.Text = value

    pushToast(
        "Music Player",
        "State changed to " .. value,
        "info"
    )
end

addConnection(playButton.Activated, function()
    updateMusicState("Playing (UI Demo)")
end)

addConnection(pauseButton.Activated, function()
    updateMusicState("Paused (UI Demo)")
end)

addConnection(stopButton.Activated, function()
    updateMusicState("Stopped")
end)
end

------------------------------------------------------------
-- PERFORMANCE PAGE
------------------------------------------------------------
do

local PerformancePage = createPageContainer("PerformancePage")
registerLocalPage("FPS & Ping", PerformancePage)

local performanceScroll = createScrollablePage(PerformancePage)

createPageTitle(
    performanceScroll,
    "Performance",
    "Client-side performance monitor"
)

local fpsCard, fpsLabel =
    createInfoCard(performanceScroll, "FPS", "0")

local pingCard, pingLabel =
    createInfoCard(performanceScroll, "Network Ping", "Unavailable")

local frameCount = 0
local fpsElapsed = 0
local currentFPS = 0

local perfConnection

perfConnection = RunService.RenderStepped:Connect(function(dt)
    if not PerformancePage.Visible then
        return
    end

    frameCount += 1
    fpsElapsed += dt

    if fpsElapsed >= 1 then
        currentFPS = frameCount / fpsElapsed

        fpsLabel.Text = string.format(
            "%.0f FPS",
            currentFPS
        )

        frameCount = 0
        fpsElapsed = 0

        local ok, ping = pcall(function()
            return LocalPlayer:GetNetworkPing()
        end)

        if ok and typeof(ping) == "number" then
            pingLabel.Text = string.format(
                "%.0f ms",
                ping * 1000
            )
        else
            pingLabel.Text = "Unavailable"
        end
    end
end)

addConnection(perfConnection)
end

------------------------------------------------------------
-- NOTIFICATION HISTORY PAGE
------------------------------------------------------------
do

local HistoryPage = createPageContainer("HistoryPage")
registerLocalPage("Notification History", HistoryPage)

local historyScroll = createScrollablePage(HistoryPage)

createPageTitle(
    historyScroll,
    "Notification History",
    "Recent UI messages"
)

State.NotificationHistory = State.NotificationHistory or {}

local historyList = create("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
})

historyList.Parent = historyScroll

local historyLayout = listLayout(historyList, 8)

local function addHistoryEntry(title, message)
    local entry = create("Frame", {
        BackgroundColor3 = currentTheme().Panel,
        Size = UDim2.new(1, 0, 0, 66),
    })

    round(entry, 10)
    stroke(entry, 1)

    local titleLabel = makeLabel(entry, title, 13)
    titleLabel.Position = UDim2.new(0, 12, 0, 8)
    titleLabel.Size = UDim2.new(1, -24, 0, 20)

    local msgLabel = makeLabel(entry, message, 11)
    msgLabel.Position = UDim2.new(0, 12, 0, 30)
    msgLabel.Size = UDim2.new(1, -24, 0, 28)
    msgLabel.TextTransparency = 0.25

    entry.Parent = historyList
end

State.OnHistory = function(entry)
    addHistoryEntry(entry.Title .. "  •  " .. entry.Time, entry.Message)
end

local clearHistoryButton = makeButton(
    historyScroll,
    "Clear History"
)

addConnection(clearHistoryButton.Activated, function()
    clearChildren(historyList)

    State.NotificationHistory = {}

    pushToast(
        "History",
        "History cleared",
        "success"
    )
end)
end

------------------------------------------------------------
-- EXPORT / IMPORT PAGE
------------------------------------------------------------
do

local ExportPage = createPageContainer("ExportPage")
registerLocalPage("Export / Import", ExportPage)

local exportScroll = createScrollablePage(ExportPage)

createPageTitle(
    exportScroll,
    "Export / Import",
    "Configuration JSON tools"
)

local exportBox = create("TextBox", {
    BackgroundColor3 = currentTheme().Panel,
    Size = UDim2.new(1, 0, 0, 180),
    Text = "",
    PlaceholderText = "JSON configuration appears here...",
    ClearTextOnFocus = false,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    MultiLine = true,
    Font = Enum.Font.Code,
    TextSize = 13,
})

round(exportBox, 10)
stroke(exportBox, 1)
padding(exportBox, 10)

exportBox.Parent = exportScroll

local exportButton = makeButton(
    exportScroll,
    "Generate JSON"
)

local importButton = makeButton(
    exportScroll,
    "Validate JSON"
)

addConnection(exportButton.Activated, function()
    -- Color3 values cannot be JSON-encoded, so store them as hex
    local safeSettings = {}

    for key, value in pairs(SETTINGS) do
        if typeof(value) == "Color3" then
            safeSettings[key] = colorToHex(value)
        else
            safeSettings[key] = value
        end
    end

    local exportData = {
        version = 1,
        settings = safeSettings,
        theme = State.ThemeName or "Default",
        timestamp = os.time(),
    }

    local success, result = pcall(function()
        return HttpService:JSONEncode(exportData)
    end)

    if success then
        exportBox.Text = result

        pushToast(
            "Export",
            "JSON generated",
            "success"
        )
    else
        pushToast(
            "Export",
            "Failed to generate JSON",
            "error"
        )
    end
end)

addConnection(importButton.Activated, function()
    local success, result = pcall(function()
        return HttpService:JSONDecode(exportBox.Text)
    end)

    if not success then
        pushToast(
            "Import",
            "Invalid JSON",
            "error"
        )

        return
    end

    if typeof(result) ~= "table" then
        pushToast(
            "Import",
            "Expected JSON object",
            "error"
        )

        return
    end

    if typeof(result.settings) ~= "table" then
        pushToast(
            "Import",
            "Missing settings field",
            "error"
        )

        return
    end

    pushToast(
        "Import",
        "JSON validated successfully",
        "success"
    )
end)
end

------------------------------------------------------------
-- PLAYGROUND PAGE
------------------------------------------------------------
do

local PlaygroundPage = createPageContainer("PlaygroundPage")
registerLocalPage("Playground", PlaygroundPage)

local playgroundScroll = createScrollablePage(PlaygroundPage)

createPageTitle(
    playgroundScroll,
    "Playground",
    "Test widgets and interactions"
)

local playgroundCounter = 0

local counterCard, counterLabel =
    createInfoCard(
        playgroundScroll,
        "Button Counter",
        "0"
    )

local counterButton = makeButton(
    playgroundScroll,
    "Click Me"
)

addConnection(counterButton.Activated, function()
    playgroundCounter += 1
    counterLabel.Text = tostring(playgroundCounter)

    pushToast(
        "Playground",
        "Button clicked!",
        "success"
    )
end)

local toastTestButton = makeButton(
    playgroundScroll,
    "Test Notification"
)

addConnection(toastTestButton.Activated, function()
    pushToast(
        "Test",
        "This is a demo notification.",
        "info"
    )
end)

local modalTestButton = makeButton(
    playgroundScroll,
    "Test Modal"
)

addConnection(modalTestButton.Activated, function()
    showModal(
        "Playground",
        "This is a sample modal window.",
        "Close",
        "Cancel"
    )
end)
end

------------------------------------------------------------
-- PAGE VISIBILITY & REGISTRATION
------------------------------------------------------------

-- Keep all registered pages hidden initially.
for _, page in pairs(State.Pages) do
    if typeof(page) == "Instance" then
        page.Visible = false
    end
end

-- This is a local page-switch helper.
State.SwitchPage = switchLocalPage


--========================================================
-- END OF PART 3
--========================================================

--========================================================
-- PART 4 / 4
-- FINAL ASSEMBLY • NAVIGATION • WINDOW WIRING • HOTKEYS • THEMES
--========================================================
-- Re-uses the Window / Sidebar / Content built in PART 1.
--========================================================

local FinalAssembly = {}

ContentHeader.Visible = false -- pages draw their own titles
PageArea.Visible = false

local Navigation = SidebarContent
local PageHost = Content

local pageNames = {
    "Player Info",
    "Server Info",
    "Clock",
    "Music Player",
    "FPS & Ping",
    "Notification History",
    "Export / Import",
    "Playground",
}

local navigationButtons = {}
local selectedPage = nil

------------------------------------------------------------
-- ATTACH REGISTERED PAGES
------------------------------------------------------------

for pageName, page in pairs(State.PageRegistry) do
    page.Parent = PageHost
    page.Size = UDim2.fromScale(1, 1)
    page.Visible = false
end

------------------------------------------------------------
-- NAVIGATION
------------------------------------------------------------

local function selectPage(pageName)
    local target = State.PageRegistry[pageName]

    if not target then
        return
    end

    selectedPage = pageName

    for name, page in pairs(State.PageRegistry) do
        page.Visible = name == pageName
    end

    for name, button in pairs(navigationButtons) do
        if name == pageName then
            button.BackgroundColor3 = currentTheme().Accent
        else
            button.BackgroundColor3 = currentTheme().Panel
        end
    end

    State.CurrentPage = pageName
end

State.SelectPage = selectPage

------------------------------------------------------------
-- CREATE NAV BUTTONS
------------------------------------------------------------

for _, pageName in ipairs(pageNames) do
    local button = create("TextButton", {
        Name = "Nav_" .. pageName:gsub("[^%w]", ""),
        BackgroundColor3 = currentTheme().Panel,
        Text = pageName,
        TextColor3 = currentTheme().Text,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        Size = UDim2.new(1, 0, 0, 38),
        AutoButtonColor = true,
    })

    round(button, 8)
    button.Parent = Navigation

    navigationButtons[pageName] = button

    addConnection(button.Activated, function()
        selectPage(pageName)
    end)
end

------------------------------------------------------------
-- COMMAND PALETTE
------------------------------------------------------------

local CommandPalette = create("Frame", {
    Name = "CommandPalette",
    BackgroundColor3 = currentTheme().Panel,
    Size = UDim2.new(0, 420, 0, 340),
    Position = UDim2.new(0.5, -210, 0.5, -170),
    Visible = false,
    ZIndex = 100,
})

round(CommandPalette, 12)
stroke(CommandPalette, 1)

CommandPalette.Parent = Root

local CommandTitle = makeLabel(
    CommandPalette,
    "Command Palette",
    18
)

CommandTitle.Position = UDim2.new(0, 14, 0, 12)
CommandTitle.Size = UDim2.new(1, -28, 0, 32)
CommandTitle.ZIndex = 101

local CommandSearch = create("TextBox", {
    BackgroundColor3 = currentTheme().Background,
    Text = "",
    PlaceholderText = "Search pages...",
    TextColor3 = currentTheme().Text,
    PlaceholderColor3 = currentTheme().Text,
    TextSize = 14,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false,
    Size = UDim2.new(1, -28, 0, 38),
    Position = UDim2.new(0, 14, 0, 52),
    ZIndex = 101,
})

round(CommandSearch, 8)
CommandSearch.Parent = CommandPalette

local CommandList = create("ScrollingFrame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, -28, 1, -106),
    Position = UDim2.new(0, 14, 0, 100),
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 4,
    ZIndex = 101,
})

CommandList.Parent = CommandPalette

local CommandListLayout = listLayout(CommandList, 5)

------------------------------------------------------------
-- COMMAND PALETTE HELPERS
------------------------------------------------------------

local function clearCommandEntries()
    for _, child in ipairs(CommandList:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end
end

local function populateCommands(searchText)
    clearCommandEntries()

    searchText = string.lower(searchText or "")

    for _, pageName in ipairs(pageNames) do
        if string.find(
            string.lower(pageName),
            searchText,
            1,
            true
        ) then
            local commandButton = create("TextButton", {
                BackgroundColor3 = currentTheme().Background,
                Text = pageName,
                TextColor3 = currentTheme().Text,
                Font = Enum.Font.GothamMedium,
                TextSize = 13,
                Size = UDim2.new(1, 0, 0, 34),
                ZIndex = 102,
            })

            round(commandButton, 8)
            commandButton.Parent = CommandList

            addConnection(commandButton.Activated, function()
                selectPage(pageName)
                CommandPalette.Visible = false
            end)
        end
    end
end

populateCommands("")

addConnection(CommandSearch:GetPropertyChangedSignal("Text"), function()
    populateCommands(CommandSearch.Text)
end)

local function openCommandPalette()
    CommandPalette.Visible = true
    CommandSearch.Text = ""
    populateCommands("")
    CommandSearch:CaptureFocus()
end

local function closeCommandPalette()
    CommandPalette.Visible = false
end

State.OpenCommandPalette = openCommandPalette

------------------------------------------------------------
-- WINDOW WIRING (launcher, close / minimize, drag, search, header)
------------------------------------------------------------

local function setWindowVisible(visible)
    Window.Visible = visible
    Launcher.Visible = not visible
    State.WindowVisible = visible
end

State.SetWindowVisible = setWindowVisible
setWindowVisible(true)

addConnection(CloseButton.Activated, function()
    setWindowVisible(false)
end)

addConnection(MinimizeButton.Activated, function()
    setWindowVisible(false)
end)

addConnection(Launcher.Activated, function()
    setWindowVisible(true)
end)

addConnection(QuickSettingsButton.Activated, function()
    selectPage("Themes")
end)

local dragging = false
local dragStart = nil
local dragOrigin = nil

addConnection(TopBar.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        dragOrigin = Window.Position
    end
end)

addConnection(UserInputService.InputChanged, function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart

        Window.Position = UDim2.new(
            dragOrigin.X.Scale,
            dragOrigin.X.Offset + delta.X,
            dragOrigin.Y.Scale,
            dragOrigin.Y.Offset + delta.Y
        )
    end
end)

addConnection(UserInputService.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = false
    end
end)

addConnection(SearchBox:GetPropertyChangedSignal("Text"), function()
    State.SearchText = SearchBox.Text

    local needle = string.lower(SearchBox.Text)

    for pageName, button in pairs(navigationButtons) do
        button.Visible = needle == ""
            or string.find(string.lower(pageName), needle, 1, true) ~= nil
    end
end)

local headerFrames = 0
local headerElapsed = 0

HeaderClock.Text = os.date("%H:%M")

addConnection(RunService.Heartbeat, function(dt)
    headerFrames += 1
    headerElapsed += dt

    if headerElapsed >= 1 then
        State.FPS = math.floor(headerFrames / headerElapsed + 0.5)

        HeaderFPS.Text = "FPS: " .. State.FPS
        HeaderClock.Text = os.date("%H:%M")

        headerFrames = 0
        headerElapsed = 0
    end
end)

task.spawn(function()
    local ok, image = pcall(function()
        return Players:GetUserThumbnailAsync(
            LocalPlayer.UserId,
            Enum.ThumbnailType.HeadShot,
            Enum.ThumbnailSize.Size48x48
        )
    end)

    if ok and HeaderAvatar.Parent then
        HeaderAvatar.Image = image
    end
end)

------------------------------------------------------------
-- HOTKEYS
------------------------------------------------------------

local toggleKey = Enum.KeyCode.RightControl
local commandKey = Enum.KeyCode.P -- Ctrl + P

addConnection(UserInputService.InputBegan, function(input, processed)
    if input.KeyCode == Enum.KeyCode.Escape then
        closeCommandPalette()

        if State.CloseModal then
            State.CloseModal()
        end

        return
    end

    if processed then
        return
    end

    if input.KeyCode == toggleKey then
        setWindowVisible(not Window.Visible)
    elseif input.KeyCode == commandKey
        and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then

        openCommandPalette()
    end
end)

------------------------------------------------------------
-- THEME SYSTEM (uses the 25 palettes from PART 1)
------------------------------------------------------------
-- Every UI object was coloured with a theme slot, so a theme
-- change simply maps old slot colours to the new theme's colours.

local THEME_SLOTS = {
    "Background", "Panel", "PanelAlt", "Surface", "Text", "Muted",
    "Accent", "AccentSoft", "Border", "Good", "Warn", "Error",
}

local function colorKey(color)
    return math.floor(color.R * 255 + 0.5) * 65536
        + math.floor(color.G * 255 + 0.5) * 256
        + math.floor(color.B * 255 + 0.5)
end

local themeNameList = {}

for themeName in pairs(THEMES) do
    table.insert(themeNameList, themeName)
end

table.sort(themeNameList)

State.ThemeName = SETTINGS.Theme

local function applyTheme(themeName)
    local newTheme = THEMES[themeName]

    if not newTheme then
        pushToast(L("Error"), "Theme not found", "error")
        return
    end

    local oldTheme = currentTheme()

    if oldTheme ~= newTheme then
        local map = {}

        for _, slot in ipairs(THEME_SLOTS) do
            local key = colorKey(oldTheme[slot])

            if map[key] == nil then
                map[key] = newTheme[slot]
            end
        end

        State.CurrentTheme = newTheme

        for _, object in ipairs(ScreenGui:GetDescendants()) do
            if object:IsA("GuiObject") then
                local color = map[colorKey(object.BackgroundColor3)]

                if color then
                    object.BackgroundColor3 = color
                end
            end

            if object:IsA("TextLabel")
                or object:IsA("TextButton")
                or object:IsA("TextBox") then

                local color = map[colorKey(object.TextColor3)]

                if color then
                    object.TextColor3 = color
                end
            end

            if object:IsA("TextBox") then
                local color = map[colorKey(object.PlaceholderColor3)]

                if color then
                    object.PlaceholderColor3 = color
                end
            end

            if object:IsA("UIStroke") then
                local color = map[colorKey(object.Color)]

                if color then
                    object.Color = color
                end
            end
        end
    end

    SETTINGS.Theme = themeName
    State.ThemeName = themeName

    pushToast(
        L("Theme"),
        themeName .. " theme applied",
        "success"
    )
end

State.ApplyTheme = applyTheme

------------------------------------------------------------
-- THEME SWITCHER
------------------------------------------------------------

local ThemePage = createPageContainer("ThemePage")
ThemePage.Name = "ThemePage"

ThemePage.Parent = PageHost

State.Pages["Themes"] = ThemePage
State.PageRegistry["Themes"] = ThemePage
table.insert(pageNames, "Themes")

local themeScroll = createScrollablePage(ThemePage)

createPageTitle(
    themeScroll,
    "Themes",
    "Choose a visual theme"
)

for _, themeName in ipairs(themeNameList) do
    local themeButton = makeButton(
        themeScroll,
        themeName
    )

    addConnection(themeButton.Activated, function()
        applyTheme(themeName)
    end)
end

local themeNavigationButton = create("TextButton", {
    BackgroundColor3 = currentTheme().Panel,
    Text = "Themes",
    TextColor3 = currentTheme().Text,
    TextSize = 12,
    Font = Enum.Font.GothamMedium,
    Size = UDim2.new(1, 0, 0, 38),
})

round(themeNavigationButton, 8)

themeNavigationButton.Parent = Navigation

navigationButtons["Themes"] = themeNavigationButton

addConnection(themeNavigationButton.Activated, function()
    selectPage("Themes")
end)

------------------------------------------------------------
-- SPLASH SCREEN
------------------------------------------------------------

local SplashScreen = create("Frame", {
    Name = "SplashScreen",
    BackgroundColor3 = currentTheme().Background,
    Size = UDim2.new(1, 0, 1, 0),
    ZIndex = 200,
})

SplashScreen.Parent = Root

local SplashText = makeLabel(
    SplashScreen,
    "NOVA",
    36
)

SplashText.AnchorPoint = Vector2.new(0.5, 0.5)
SplashText.Position = UDim2.new(0.5, 0, 0.5, 0)
SplashText.Size = UDim2.new(0, 250, 0, 60)
SplashText.TextXAlignment = Enum.TextXAlignment.Center
SplashText.Font = Enum.Font.GothamBold
SplashText.ZIndex = 201

local SplashSubtext = makeLabel(
    SplashScreen,
    "UI DEMO",
    14
)

SplashSubtext.AnchorPoint = Vector2.new(0.5, 0.5)
SplashSubtext.Position = UDim2.new(0.5, 0, 0.5, 40)
SplashSubtext.Size = UDim2.new(0, 250, 0, 30)
SplashSubtext.TextXAlignment = Enum.TextXAlignment.Center
SplashSubtext.ZIndex = 201

------------------------------------------------------------
-- SPLASH TRANSITION
------------------------------------------------------------

task.delay(1.5, function()
    if not SplashScreen.Parent then
        return
    end

    local fade = tween(SplashScreen, {
            BackgroundTransparency = 1,
        }, 0.5)

    if SplashText then
        tween(SplashText, {
                TextTransparency = 1,
            }, 0.4)
    end

    if SplashSubtext then
        tween(SplashSubtext, {
                TextTransparency = 1,
            }, 0.4)
    end

    task.delay(0.6, function()
        if SplashScreen then
            SplashScreen:Destroy()
        end
    end)
end)

------------------------------------------------------------
-- EASTER EGG
------------------------------------------------------------

local EasterEggCount = 0

addConnection(Brand.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        EasterEggCount += 1

        if EasterEggCount >= 7 then
            EasterEggCount = 0

            pushToast(
                "Secret",
                "You found the NOVA easter egg!",
                "success"
            )
        end
    end
end)

------------------------------------------------------------
-- INITIAL STATE
------------------------------------------------------------

selectPage("Player Info")

------------------------------------------------------------
-- CLEANUP
------------------------------------------------------------

State.Destroy = function()
    State.Destroyed = true

    for _, connection in ipairs(State.Connections or {}) do
        if connection.Connected then
            connection:Disconnect()
        end
    end

    if ScreenGui then
        ScreenGui:Destroy()
    end
end

------------------------------------------------------------
-- FINAL
------------------------------------------------------------

pushToast(
    "NOVA",
    "UI Demo initialized",
    "success"
)

--========================================================
-- END OF PART 4
--========================================================
end

--==============================================================
-- BLOCK B: ULTIMATE FLING UI REDESIGN
--==============================================================
if LOAD_FLING_REDESIGN then
-- Ultimate Fling Hub v3.0 — UI Redesign Shell
-- Lua/Luau UI prototype. Theme launcher, settings, tabs, search, demo list and UI state.
-- The shell intentionally does NOT wire controls to player-directed fling, ESP, or bypass functions.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local THEMES = {
    ["The Golden"] = {bg=Color3.fromRGB(25,20,10), panel=Color3.fromRGB(39,31,16), accent=Color3.fromRGB(245,190,55), text=Color3.fromRGB(255,239,190)},
    ["Flamingo"] = {bg=Color3.fromRGB(30,14,25), panel=Color3.fromRGB(45,24,39), accent=Color3.fromRGB(255,105,180), text=Color3.fromRGB(255,225,240)},
    ["Minecraft"] = {bg=Color3.fromRGB(25,35,22), panel=Color3.fromRGB(39,53,35), accent=Color3.fromRGB(100,190,80), text=Color3.fromRGB(230,245,220)},
    ["GTA 6"] = {bg=Color3.fromRGB(24,22,38), panel=Color3.fromRGB(40,34,58), accent=Color3.fromRGB(255,100,130), text=Color3.fromRGB(240,230,255)},
    ["Lava Split"] = {bg=Color3.fromRGB(30,13,10), panel=Color3.fromRGB(48,22,16), accent=Color3.fromRGB(255,90,25), text=Color3.fromRGB(255,220,200)},
    ["Midnight"] = {bg=Color3.fromRGB(10,14,25), panel=Color3.fromRGB(22,28,44), accent=Color3.fromRGB(100,140,255), text=Color3.fromRGB(220,230,255)},
    ["Cyberpunk"] = {bg=Color3.fromRGB(16,12,30), panel=Color3.fromRGB(31,22,50), accent=Color3.fromRGB(0,255,220), text=Color3.fromRGB(230,255,255)},
    ["Ice"] = {bg=Color3.fromRGB(15,27,35), panel=Color3.fromRGB(26,42,52), accent=Color3.fromRGB(120,220,255), text=Color3.fromRGB(230,250,255)},
    ["Emerald"] = {bg=Color3.fromRGB(12,25,20), panel=Color3.fromRGB(23,40,32), accent=Color3.fromRGB(50,220,145), text=Color3.fromRGB(220,255,240)},
    ["Violet Nebula"] = {bg=Color3.fromRGB(20,12,32), panel=Color3.fromRGB(35,23,50), accent=Color3.fromRGB(180,100,255), text=Color3.fromRGB(245,225,255)},
    ["Solar"] = {bg=Color3.fromRGB(32,23,10), panel=Color3.fromRGB(50,36,16), accent=Color3.fromRGB(255,220,80), text=Color3.fromRGB(255,245,210)},
    ["Minimal"] = {bg=Color3.fromRGB(22,22,24), panel=Color3.fromRGB(35,35,38), accent=Color3.fromRGB(190,190,190), text=Color3.fromRGB(240,240,240)},
}
local themeNames = {}
for name in pairs(THEMES) do table.insert(themeNames,name) end
table.sort(themeNames)

local state = {
    theme="Midnight", animation="Fade", speed="Normal", language="English",
    device="Auto", scale=1, transparency=0, corner=10, accentIntensity=1,
    font="Gotham", reducedMotion=false, sound=false, backgroundEffects=true,
    favourites={}, selectedDemo={}, minimized=false, launcherSkipped=false
}
local gui, main, content, status, reopenBtn
local buildMain
local function tween(obj, duration, props)
    if state.reducedMotion then for k,v in pairs(props) do obj[k]=v end return end
    TweenService:Create(obj,TweenInfo.new(duration,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props):Play()
end
local function notify(msg)
    if not gui then return end
    local n=Instance.new("TextLabel")
    n.Size=UDim2.fromOffset(260,42); n.Position=UDim2.new(1,-280,0,18)
    n.BackgroundColor3=THEMES[state.theme].panel; n.TextColor3=THEMES[state.theme].text
    n.Text=msg; n.Font=Enum.Font.Gotham; n.TextSize=13; n.BorderSizePixel=0
    n.Parent=gui; Instance.new("UICorner",n).CornerRadius=UDim.new(0,8)
    tween(n,.25,{Position=UDim2.new(1,-280,0,18)})
    task.delay(2.2,function() if n.Parent then tween(n,.2,{Position=UDim2.new(1,20,0,18)}); task.wait(.25); n:Destroy() end end)
end
local function applyTheme(root)
    local t=THEMES[state.theme]
    for _,obj in ipairs(root:GetDescendants()) do
        if obj:IsA("Frame") and obj:GetAttribute("Role")=="Panel" then obj.BackgroundColor3=t.panel
        elseif obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
            if obj:GetAttribute("Role")=="Text" then obj.TextColor3=t.text end
            if obj:GetAttribute("Role")=="Accent" then obj.TextColor3=t.accent end
        elseif obj:IsA("UIStroke") and obj:GetAttribute("Role")=="Accent" then obj.Color=t.accent end
    end
    if root:IsA("GuiObject") then root.BackgroundColor3=t.bg end
end
local function make(class,parent,props)
    local o=Instance.new(class); for k,v in pairs(props or {}) do o[k]=v end; o.Parent=parent; return o
end
local function round(obj,r) make("UICorner",obj,{CornerRadius=UDim.new(0,r or state.corner)}) end
local function label(parent,text,size,position,accent)
    local l=make("TextLabel",parent,{BackgroundTransparency=1,Text=text,Font=Enum.Font.Gotham,
        TextSize=size or 13,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=THEMES[state.theme].text,
        Size=UDim2.new(1,-12,0,24),Position=position or UDim2.new(),})
    l:SetAttribute("Role",accent and "Accent" or "Text"); return l
end
local function button(parent,text,callback,y,height)
    local b=make("TextButton",parent,{Size=UDim2.new(1,-8,0,height or 34),Position=UDim2.new(0,4,0,y or 0),
        BackgroundColor3=THEMES[state.theme].panel,Text=text,TextColor3=THEMES[state.theme].text,
        Font=Enum.Font.GothamBold,TextSize=13,BorderSizePixel=0,AutoButtonColor=true})
    round(b,8); b:SetAttribute("Role","Text")
    b.MouseButton1Click:Connect(callback); return b
end
local function clear(parent)
    for _,c in ipairs(parent:GetChildren()) do if not c:IsA("UIListLayout") then c:Destroy() end end
end
local function showLauncher()
    local launch=make("Frame",gui,{Size=UDim2.fromOffset(390,420),Position=UDim2.new(.5,-195,.5,-210),
        BackgroundColor3=THEMES[state.theme].panel,BorderSizePixel=0}); round(launch,14)
    label(launch,"ULTIMATE FLING HUB  •  UI SETUP",16,UDim2.new(0,16,0,12),true)
    label(launch,"Choose appearance before opening the panel.",12,UDim2.new(0,16,0,42))
    local themeBtn, animBtn, langBtn, deviceBtn
    themeBtn=button(launch,"Theme: "..state.theme,function()
        local i=table.find(themeNames,state.theme) or 1; state.theme=themeNames[i%#themeNames+1]
        themeBtn.Text="Theme: "..state.theme; applyTheme(gui)
    end,80,36)
    local anims={"Fade","Slide","Pulse","Orbit","Smooth Morph"}
    animBtn=button(launch,"Animation: "..state.animation,function()
        local i=table.find(anims,state.animation) or 1; state.animation=anims[i%#anims+1]
        animBtn.Text="Animation: "..state.animation
    end,124,36)
    langBtn=button(launch,"Language: "..state.language,function()
        local langs={"English","Russian","Ukrainian"}; local i=table.find(langs,state.language) or 1
        state.language=langs[i%#langs+1]; langBtn.Text="Language: "..state.language
    end,168,36)
    deviceBtn=button(launch,"Device layout: "..state.device,function()
        local opts={"Auto","PC","Phone","Tablet"}; local i=table.find(opts,state.device) or 1
        state.device=opts[i%#opts+1]; deviceBtn.Text="Device layout: "..state.device
    end,212,36)
    button(launch,"Random theme",function() state.theme=themeNames[math.random(1,#themeNames)]; themeBtn.Text="Theme: "..state.theme; applyTheme(gui) end,256,36)
    button(launch,"Skip setup",function() state.launcherSkipped=true; launch:Destroy(); buildMain() end,300,36)
    button(launch,"Launch",function() launch:Destroy(); buildMain() end,344,36)
    applyTheme(gui)
end

function buildMain()
    if main then main:Destroy() end
    main=make("Frame",gui,{Size=UDim2.fromOffset(520*state.scale,600*state.scale),Position=UDim2.new(.5,-260,.5,-300),
        BackgroundColor3=THEMES[state.theme].bg,BorderSizePixel=0}); round(main, state.corner)
    main:SetAttribute("Role","Panel")
    local stroke=make("UIStroke",main,{Color=THEMES[state.theme].accent,Thickness=1.5}); stroke:SetAttribute("Role","Accent")
    local top=make("Frame",main,{Size=UDim2.new(1,0,0,44),BackgroundColor3=THEMES[state.theme].panel,BorderSizePixel=0}); round(top, state.corner)
    label(top,"ULTIMATE FLING HUB  •  MONOLITH",14,UDim2.new(0,14,0,8),true)
    local min=make("TextButton",top,{Size=UDim2.fromOffset(34,30),Position=UDim2.new(1,-76,0,7),Text="—",BackgroundColor3=THEMES[state.theme].panel,TextColor3=THEMES[state.theme].text,BorderSizePixel=0})
    local close=make("TextButton",top,{Size=UDim2.fromOffset(34,30),Position=UDim2.new(1,-38,0,7),Text="×",BackgroundColor3=Color3.fromRGB(150,45,55),TextColor3=Color3.new(1,1,1),BorderSizePixel=0})
    content=make("Frame",main,{Size=UDim2.new(1,-16,1,-150),Position=UDim2.new(0,8,0,88),BackgroundTransparency=1})
    local tabs=make("Frame",main,{Size=UDim2.new(1,-16,0,34),Position=UDim2.new(0,8,0,48),BackgroundTransparency=1})
    local tabNames={"Modes","Targets","Fling All","Settings"}
    local pages={}
    for i,name in ipairs(tabNames) do
        local btn=make("TextButton",tabs,{Size=UDim2.new(.25,-4,1,0),Position=UDim2.new((i-1)*.25,0,0,0),Text=name,
            BackgroundColor3=THEMES[state.theme].panel,TextColor3=THEMES[state.theme].text,BorderSizePixel=0,Font=Enum.Font.GothamBold,TextSize=12})
        round(btn,7)
        local page=make("ScrollingFrame",content,{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,BorderSizePixel=0,
            CanvasSize=UDim2.new(0,0,0,0),ScrollBarThickness=4,Visible=i==1})
        local layout=make("UIListLayout",page,{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() page.CanvasSize=UDim2.new(0,0,0,layout.AbsoluteContentSize.Y+10) end)
        pages[name]=page
        btn.MouseButton1Click:Connect(function() for _,p in pairs(pages) do p.Visible=false end; page.Visible=true end)
    end
    local modes=pages.Modes
    label(modes,"Modes — demonstration controls",14,UDim2.new(0,4,0,0),true)
    local demoModes={"Classic","Magnetic","Orbit","Force","Object","Gravity","Look","Spam"}
    for i,n in ipairs(demoModes) do button(modes,n.."  •  UI preview",function() notify(n.." selected (preview only)") end,30+(i-1)*40,34) end
    local targets=pages.Targets
    label(targets,"Target list preview",14,UDim2.new(0,4,0,0),true)
    local search=make("TextBox",targets,{Size=UDim2.new(1,-8,0,34),Position=UDim2.new(0,4,0,30),Text="Search demo items…",
        BackgroundColor3=THEMES[state.theme].panel,TextColor3=THEMES[state.theme].text,PlaceholderText="Search",BorderSizePixel=0,Font=Enum.Font.Gotham,TextSize=13})
    round(search,8)
    local names={"Demo Alpha","Demo Beta","Demo Gamma","Demo Delta"}
    for i,n in ipairs(names) do button(targets,n,function() state.selectedDemo[n]=not state.selectedDemo[n]; notify(n.." demo selection toggled") end,70+(i-1)*40,34) end
    label(pages["Fling All"],"Mass-action controls are shown as UI placeholders.",13,UDim2.new(0,4,0,4))
    button(pages["Fling All"],"FLING ALL • preview",function() notify("Preview only") end,40,38)
    button(pages["Fling All"],"SAFE MODE • preview",function() notify("Preview only") end,84,38)
    local settings=pages.Settings
    label(settings,"Appearance & preferences",14,UDim2.new(0,4,0,0),true)
    button(settings,"Theme: "..state.theme,function()
        local i=table.find(themeNames,state.theme) or 1; state.theme=themeNames[i%#themeNames+1]; applyTheme(gui); buildMain()
    end,30,34)
    button(settings,"Animation: "..state.animation.." / Speed: "..state.speed,function()
        local a={"Fade","Slide","Pulse","Orbit","Smooth Morph"}; local i=table.find(a,state.animation) or 1; state.animation=a[i%#a+1]; buildMain()
    end,70,34)
    button(settings,"Language: "..state.language,function()
        local a={"English","Russian","Ukrainian"}; local i=table.find(a,state.language) or 1; state.language=a[i%#a+1]; buildMain()
    end,110,34)
    button(settings,"Device: "..state.device,function()
        local a={"Auto","PC","Phone","Tablet"}; local i=table.find(a,state.device) or 1; state.device=a[i%#a+1]; buildMain()
    end,150,34)
    button(settings,"Scale: "..state.scale,function() state.scale=state.scale>=1.2 and .8 or state.scale+.1; buildMain() end,190,34)
    button(settings,"Transparency: "..state.transparency,function() state.transparency=state.transparency>=.5 and 0 or state.transparency+.1; buildMain() end,230,34)
    button(settings,"Corner radius: "..state.corner,function() state.corner=state.corner>=16 and 6 or state.corner+2; buildMain() end,270,34)
    button(settings,"Reduced motion: "..tostring(state.reducedMotion),function() state.reducedMotion=not state.reducedMotion; buildMain() end,310,34)
    button(settings,"Background effects: "..tostring(state.backgroundEffects),function() state.backgroundEffects=not state.backgroundEffects; buildMain() end,350,34)
    button(settings,"UI sound: "..tostring(state.sound),function() state.sound=not state.sound; buildMain() end,390,34)
    button(settings,"Reset preferences",function()
        state.theme="Midnight"; state.animation="Fade"; state.speed="Normal"; state.language="English"; state.device="Auto"
        state.scale=1; state.transparency=0; state.corner=10; state.reducedMotion=false; state.sound=false; state.backgroundEffects=true
        notify("Preferences reset"); buildMain()
    end,430,34)
    button(settings,"Save snapshot (session)",function() notify("Session snapshot captured") end,470,34)
    button(settings,"Restore snapshot (session)",function() notify("No persistent storage in this prototype") end,510,34)
    local panic=make("TextButton",main,{Size=UDim2.new(1,-16,0,42),Position=UDim2.new(0,8,1,-50),BackgroundColor3=Color3.fromRGB(230,190,40),Text="STOP / RESET UI STATE",
        TextColor3=Color3.fromRGB(20,20,20),Font=Enum.Font.GothamBold,TextSize=14,BorderSizePixel=0}); round(panic,8)
    panic.MouseButton1Click:Connect(function() notify("UI preview stopped") end)
    min.MouseButton1Click:Connect(function() main.Visible=false; reopenBtn.Visible=true end)
    close.MouseButton1Click:Connect(function() main:Destroy(); main=nil; reopenBtn.Visible=true end)
    -- draggable title bar
    local drag,origin,pos
    top.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then drag=true; origin=input.Position; pos=main.Position end end)
    top.InputEnded:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then drag=false end end)
    UserInputService.InputChanged:Connect(function(input) if drag and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then local d=input.Position-origin; main.Position=UDim2.new(pos.X.Scale,pos.X.Offset+d.X,pos.Y.Scale,pos.Y.Offset+d.Y) end end)
    applyTheme(gui)
end

gui=make("ScreenGui",LocalPlayer:WaitForChild("PlayerGui"),{Name="UltimateFlingUIRedesign",ResetOnSpawn=false})
reopenBtn=make("TextButton",gui,{Size=UDim2.fromOffset(150,40),Position=UDim2.new(0,20,0,20),Text="OPEN HUB",
    BackgroundColor3=THEMES[state.theme].panel,TextColor3=THEMES[state.theme].text,Font=Enum.Font.GothamBold,TextSize=14,Visible=false,BorderSizePixel=0})
round(reopenBtn,8)
reopenBtn.MouseButton1Click:Connect(function() reopenBtn.Visible=false; buildMain() end)
showLauncher()
end

--==============================================================
-- BLOCK C: ULTIMATE NOVA MERGED UI
--==============================================================
if LOAD_NOVA_MERGED then
--[[
    ULTIMATE / NOVA — merged visual UI prototype
    --------------------------------------------------------------
    Reconstructed as a standalone Roblox LocalScript UI prototype.
    This file is UI-only: demo controls do not fling, teleport, track,
    highlight, or otherwise affect other players or game objects.

    Sections:
      1. Services and configuration
      2. Theme definitions and utility functions
      3. UI construction helpers
      4. Window, launcher, navigation and content panels
      5. Settings, theme selector, search and demo cards
      6. Notifications, preferences and cleanup

    Place in a client-side script context in your own Roblox experience.
]]

local applyTheme, showPage

-- SECTION 01: SERVICES -------------------------------------------------------
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- SECTION 02: CONFIGURATION -------------------------------------------------
local CONFIG = {
    Name = "ULTIMATE / NOVA",
    Version = "UI Prototype 1.0",
    DefaultTheme = "Midnight",
    DefaultTab = "Home",
    AnimationSpeed = 0.18,
    WindowSize = Vector2.new(720, 470),
    MinimumSize = Vector2.new(540, 360),
    LauncherSize = 54,
    SearchPlaceholder = "Search panels and settings...",
    Accent = Color3.fromRGB(125, 92, 255),
    Radius = 10,
    Font = Enum.Font.Gotham,
}

local SETTINGS = {
    Theme = CONFIG.DefaultTheme,
    Accent = CONFIG.Accent,
    Compact = false,
    Motion = true,
    Notifications = true,
    Blur = false,
    FavoriteTabs = {},
    OpenTab = CONFIG.DefaultTab,
}

-- SECTION 03: THEMES ---------------------------------------------------------
local THEMES = {
    Midnight = {
        Background = Color3.fromRGB(17, 18, 24),
        Panel = Color3.fromRGB(24, 25, 33),
        PanelAlt = Color3.fromRGB(30, 32, 41),
        Surface = Color3.fromRGB(38, 40, 50),
        Text = Color3.fromRGB(239, 240, 246),
        Muted = Color3.fromRGB(145, 148, 161),
        Accent = Color3.fromRGB(125, 92, 255),
        AccentSoft = Color3.fromRGB(62, 49, 103),
        Border = Color3.fromRGB(53, 55, 67),
        Good = Color3.fromRGB(92, 195, 139),
        Warn = Color3.fromRGB(230, 177, 83),
    },
    Ocean = {
        Background = Color3.fromRGB(13, 21, 28),
        Panel = Color3.fromRGB(20, 30, 39),
        PanelAlt = Color3.fromRGB(27, 40, 51),
        Surface = Color3.fromRGB(35, 51, 65),
        Text = Color3.fromRGB(237, 245, 249),
        Muted = Color3.fromRGB(142, 165, 179),
        Accent = Color3.fromRGB(44, 170, 214),
        AccentSoft = Color3.fromRGB(34, 78, 98),
        Border = Color3.fromRGB(50, 72, 88),
        Good = Color3.fromRGB(92, 195, 139),
        Warn = Color3.fromRGB(230, 177, 83),
    },
    Rose = {
        Background = Color3.fromRGB(27, 18, 23),
        Panel = Color3.fromRGB(36, 24, 30),
        PanelAlt = Color3.fromRGB(45, 31, 39),
        Surface = Color3.fromRGB(57, 39, 49),
        Text = Color3.fromRGB(248, 239, 243),
        Muted = Color3.fromRGB(170, 143, 155),
        Accent = Color3.fromRGB(235, 105, 156),
        AccentSoft = Color3.fromRGB(103, 50, 73),
        Border = Color3.fromRGB(68, 47, 57),
        Good = Color3.fromRGB(92, 195, 139),
        Warn = Color3.fromRGB(230, 177, 83),
    },
    Light = {
        Background = Color3.fromRGB(232, 235, 242),
        Panel = Color3.fromRGB(246, 247, 250),
        PanelAlt = Color3.fromRGB(225, 228, 236),
        Surface = Color3.fromRGB(215, 219, 228),
        Text = Color3.fromRGB(33, 36, 45),
        Muted = Color3.fromRGB(103, 109, 123),
        Accent = Color3.fromRGB(106, 78, 220),
        AccentSoft = Color3.fromRGB(194, 185, 231),
        Border = Color3.fromRGB(199, 203, 214),
        Good = Color3.fromRGB(55, 150, 104),
        Warn = Color3.fromRGB(190, 132, 45),
    },
}

-- SECTION 04: STATE ----------------------------------------------------------
local State = {
    CurrentTheme = THEMES[SETTINGS.Theme],
    CurrentTab = CONFIG.DefaultTab,
    WindowVisible = true,
    LauncherVisible = true,
    SearchText = "",
    Controls = {},
    Notifications = {},
    Connections = {},
    Pages = {},
    Navigation = {},
    Destroyed = false,
}

-- SECTION 05: UTILITY FUNCTIONS -----------------------------------------------
local function addConnection(connection)
    table.insert(State.Connections, connection)
    return connection
end

local function create(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
        object[key] = value
    end
    if parent then
        object.Parent = parent
    end
    return object
end

local function round(parent, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius or CONFIG.Radius),
    }, parent)
end

local function stroke(parent, color, thickness)
    create("UIStroke", {
        Color = color or State.CurrentTheme.Border,
        Thickness = thickness or 1,
        Transparency = 0,
    }, parent)
end

local function padding(parent, amount)
    create("UIPadding", {
        PaddingTop = UDim.new(0, amount),
        PaddingBottom = UDim.new(0, amount),
        PaddingLeft = UDim.new(0, amount),
        PaddingRight = UDim.new(0, amount),
    }, parent)
end

local function listLayout(parent, gap, direction)
    return create("UIListLayout", {
        Padding = UDim.new(0, gap or 8),
        FillDirection = direction or Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, parent)
end

local function tween(object, properties, duration)
    if not SETTINGS.Motion then
        for key, value in pairs(properties) do
            object[key] = value
        end
        return nil
    end
    local info = TweenInfo.new(
        duration or CONFIG.AnimationSpeed,
        Enum.EasingStyle.Quart,
        Enum.EasingDirection.Out
    )
    local animation = TweenService:Create(object, info, properties)
    animation:Play()
    return animation
end

local function currentTheme()
    return State.CurrentTheme
end

local function makeLabel(parent, text, size, color, font)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Text = text or "",
        TextColor3 = color or currentTheme().Text,
        TextSize = size or 14,
        Font = font or CONFIG.Font,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1, 0, 0, 0),
        TextWrapped = true,
    }, parent)
end

local function addLabel(parent, text, size, color, font)
    return makeLabel(parent, text, size, color, font)
end

local function makeButton(parent, text, height)
    local button = create("TextButton", {
        AutoButtonColor = false,
        BackgroundColor3 = currentTheme().Surface,
        Text = text,
        TextColor3 = currentTheme().Text,
        Font = CONFIG.Font,
        TextSize = 13,
        Size = UDim2.new(1, 0, 0, height or 36),
    }, parent)
    round(button, 8)
    stroke(button)
    return button
end

local function makeCard(parent, height)
    local card = create("Frame", {
        BackgroundColor3 = currentTheme().PanelAlt,
        Size = UDim2.new(1, 0, 0, height or 80),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, parent)
    round(card, 9)
    stroke(card)
    padding(card, 12)
    return card
end

local function makeSection(parent, titleText, descriptionText)
    local section = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, parent)
    listLayout(section, 6)
    makeLabel(section, titleText, 15, currentTheme().Text, Enum.Font.GothamBold)
    if descriptionText and descriptionText ~= "" then
        makeLabel(section, descriptionText, 12, currentTheme().Muted)
    end
    return section
end

local function clearChildren(container)
    for _, child in ipairs(container:GetChildren()) do
        if not child:IsA("UIListLayout") and
           not child:IsA("UIPadding") and
           not child:IsA("UIGridLayout") then
            child:Destroy()
        end
    end
end

-- SECTION 06: ROOT GUI -------------------------------------------------------
local ScreenGui = create("ScreenGui", {
    Name = "UltimateNovaPrototype",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = false,
}, PlayerGui)

local Root = create("Frame", {
    Name = "Root",
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
}, ScreenGui)

-- SECTION 07: LAUNCHER -------------------------------------------------------
local Launcher = create("TextButton", {
    Name = "Launcher",
    Text = "N",
    Font = Enum.Font.GothamBlack,
    TextSize = 23,
    TextColor3 = currentTheme().Text,
    BackgroundColor3 = currentTheme().Accent,
    AutoButtonColor = false,
    Size = UDim2.fromOffset(CONFIG.LauncherSize, CONFIG.LauncherSize),
    Position = UDim2.new(0, 24, 0.5, -CONFIG.LauncherSize / 2),
    Visible = true,
}, Root)
round(Launcher, 16)
stroke(Launcher, currentTheme().Accent, 2)

-- SECTION 08: MAIN WINDOW ----------------------------------------------------
local Window = create("Frame", {
    Name = "Window",
    BackgroundColor3 = currentTheme().Background,
    Size = UDim2.fromOffset(CONFIG.WindowSize.X, CONFIG.WindowSize.Y),
    Position = UDim2.new(0.5, -CONFIG.WindowSize.X / 2,
                         0.5, -CONFIG.WindowSize.Y / 2),
    Visible = true,
    ClipsDescendants = true,
}, Root)
round(Window, 12)
stroke(Window, currentTheme().Border, 1)

local TopBar = create("Frame", {
    Name = "TopBar",
    BackgroundColor3 = currentTheme().Panel,
    Size = UDim2.new(1, 0, 0, 50),
}, Window)
round(TopBar, 12)

local TopBarCover = create("Frame", {
    BackgroundColor3 = currentTheme().Panel,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 14),
    Position = UDim2.new(0, 0, 1, -14),
}, TopBar)

local Brand = makeLabel(TopBar, "  ULTIMATE  /  NOVA", 15,
    currentTheme().Text, Enum.Font.GothamBold)
Brand.Size = UDim2.new(0, 240, 1, 0)
Brand.Position = UDim2.new(0, 12, 0, 0)

local VersionLabel = makeLabel(TopBar, CONFIG.Version, 11,
    currentTheme().Muted)
VersionLabel.Size = UDim2.new(0, 160, 1, 0)
VersionLabel.Position = UDim2.new(0, 260, 0, 0)

local CloseButton = makeButton(TopBar, "×", 32)
CloseButton.Size = UDim2.fromOffset(32, 32)
CloseButton.Position = UDim2.new(1, -44, 0, 9)
CloseButton.TextSize = 22

local MinimizeButton = makeButton(TopBar, "–", 32)
MinimizeButton.Size = UDim2.fromOffset(32, 32)
MinimizeButton.Position = UDim2.new(1, -82, 0, 9)
MinimizeButton.TextSize = 20

-- SECTION 09: SIDEBAR --------------------------------------------------------
local Sidebar = create("Frame", {
    Name = "Sidebar",
    BackgroundColor3 = currentTheme().Panel,
    Size = UDim2.new(0, 176, 1, -50),
    Position = UDim2.new(0, 0, 0, 50),
}, Window)

local SidebarContent = create("ScrollingFrame", {
    Name = "SidebarContent",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.new(1, -8, 1, -12),
    Position = UDim2.new(0, 4, 0, 6),
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 3,
}, Sidebar)
padding(SidebarContent, 8)
listLayout(SidebarContent, 5)

-- SECTION 10: CONTENT --------------------------------------------------------
local Content = create("Frame", {
    Name = "Content",
    BackgroundColor3 = currentTheme().Background,
    Size = UDim2.new(1, -176, 1, -50),
    Position = UDim2.new(0, 176, 0, 50),
}, Window)

local ContentHeader = create("Frame", {
    Name = "ContentHeader",
    BackgroundTransparency = 1,
    Size = UDim2.new(1, -24, 0, 54),
    Position = UDim2.new(0, 12, 0, 6),
}, Content)

local PageTitle = makeLabel(ContentHeader, "Home", 22,
    currentTheme().Text, Enum.Font.GothamBold)
PageTitle.Size = UDim2.new(1, 0, 1, 0)

local PageDescription = makeLabel(ContentHeader, "", 12,
    currentTheme().Muted)
PageDescription.Position = UDim2.new(0, 0, 0, 32)
PageDescription.Size = UDim2.new(1, 0, 0, 0)

local PageArea = create("ScrollingFrame", {
    Name = "PageArea",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.new(1, -24, 1, -72),
    Position = UDim2.new(0, 12, 0, 68),
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 4,
}, Content)
padding(PageArea, 4)
listLayout(PageArea, 12)

-- SECTION 11: NOTIFICATION LAYER ---------------------------------------------
local NotificationLayer = create("Frame", {
    Name = "NotificationLayer",
    BackgroundTransparency = 1,
    Size = UDim2.new(0, 300, 1, -24),
    Position = UDim2.new(1, -312, 0, 12),
}, Root)
listLayout(NotificationLayer, 8)

-- SECTION 12: DRAG HANDLING --------------------------------------------------
local dragging = false
local dragStart = nil
local startPosition = nil

addConnection(TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or
       input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Window.Position
    end
end))

addConnection(UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or
                     input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Window.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end))

addConnection(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or
       input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end))

-- SECTION 13: NOTIFICATIONS --------------------------------------------------
local function notify(title, message, duration)
    if not SETTINGS.Notifications then
        return
    end
    local toast = create("Frame", {
        BackgroundColor3 = currentTheme().Panel,
        Size = UDim2.new(1, 0, 0, 74),
        BackgroundTransparency = 0,
    }, NotificationLayer)
    round(toast, 10)
    stroke(toast)
    padding(toast, 10)
    listLayout(toast, 4)

    makeLabel(toast, title, 14, currentTheme().Text,
        Enum.Font.GothamBold)
    makeLabel(toast, message, 12, currentTheme().Muted)

    table.insert(State.Notifications, toast)
    toast.Position = UDim2.new(1, 30, 0, 0)
    tween(toast, {Position = UDim2.new(0, 0, 0, 0)}, 0.22)

    task.delay(duration or 3, function()
        if toast and toast.Parent then
            tween(toast, {BackgroundTransparency = 1}, 0.2)
            task.wait(0.22)
            toast:Destroy()
        end
    end)
end

-- SECTION 14: CONTROL BUILDERS -----------------------------------------------
local function addToggle(parent, title, description, initial, callback)
    local card = makeCard(parent, 56)
    listLayout(card, 6)
    local row = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 28),
    }, card)
    local label = makeLabel(row, title, 14, currentTheme().Text,
        Enum.Font.GothamBold)
    label.Size = UDim2.new(1, -64, 1, 0)
    local toggle = makeButton(row, initial and "ON" or "OFF", 28)
    toggle.Size = UDim2.fromOffset(52, 28)
    toggle.Position = UDim2.new(1, -52, 0, 0)
    toggle.BackgroundColor3 = initial and currentTheme().Accent
        or currentTheme().Surface
    local state = initial == true
    if description then
        makeLabel(card, description, 12, currentTheme().Muted)
    end
    addConnection(toggle.Activated:Connect(function()
        state = not state
        toggle.Text = state and "ON" or "OFF"
        toggle.BackgroundColor3 = state and currentTheme().Accent
            or currentTheme().Surface
        if callback then
            callback(state)
        end
    end))
    table.insert(State.Controls, {
        Kind = "Toggle",
        Name = title,
        Object = toggle,
        Get = function() return state end,
    })
    return toggle
end

local function addAction(parent, title, description, buttonText, callback)
    local card = makeCard(parent, 64)
    listLayout(card, 6)
    local row = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 34),
    }, card)
    local label = makeLabel(row, title, 14, currentTheme().Text,
        Enum.Font.GothamBold)
    label.Size = UDim2.new(1, -116, 1, 0)
    local button = makeButton(row, buttonText or "Run demo", 32)
    button.Size = UDim2.fromOffset(108, 32)
    button.Position = UDim2.new(1, -108, 0, 0)
    if description then
        makeLabel(card, description, 12, currentTheme().Muted)
    end
    addConnection(button.Activated:Connect(function()
        if callback then
            callback()
        end
    end))
    return button
end

local function addChoice(parent, title, options, selected, callback)
    local card = makeCard(parent, 72)
    listLayout(card, 8)
    makeLabel(card, title, 14, currentTheme().Text,
        Enum.Font.GothamBold)
    local row = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 34),
    }, card)
    local layout = listLayout(row, 6, Enum.FillDirection.Horizontal)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
    for _, option in ipairs(options) do
        local button = makeButton(row, option, 32)
        button.Size = UDim2.new(1 / #options, -6, 1, 0)
        if option == selected then
            button.BackgroundColor3 = currentTheme().Accent
        end
        addConnection(button.Activated:Connect(function()
            for _, other in ipairs(row:GetChildren()) do
                if other:IsA("TextButton") then
                    other.BackgroundColor3 = currentTheme().Surface
                end
            end
            button.BackgroundColor3 = currentTheme().Accent
            if callback then
                callback(option)
            end
        end))
    end
    return card
end

local function addSlider(parent, title, minimum, maximum, initial, callback)
    local card = makeCard(parent, 80)
    listLayout(card, 8)
    local heading = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 20),
    }, card)
    local label = makeLabel(heading, title, 13, currentTheme().Text,
        Enum.Font.GothamBold)
    label.Size = UDim2.new(1, -54, 1, 0)
    local valueLabel = makeLabel(heading, tostring(initial), 12,
        currentTheme().Muted)
    valueLabel.Size = UDim2.fromOffset(50, 20)
    valueLabel.Position = UDim2.new(1, -50, 0, 0)

    local bar = create("Frame", {
        BackgroundColor3 = currentTheme().Surface,
        Size = UDim2.new(1, 0, 0, 8),
    }, card)
    round(bar, 5)
    local fill = create("Frame", {
        BackgroundColor3 = currentTheme().Accent,
        Size = UDim2.new((initial - minimum) / (maximum - minimum), 0, 1, 0),
    }, bar)
    round(fill, 5)
    local handle = create("TextButton", {
        Text = "",
        AutoButtonColor = false,
        BackgroundColor3 = currentTheme().Accent,
        Size = UDim2.fromOffset(16, 16),
        Position = UDim2.new((initial - minimum) / (maximum - minimum), -8, 0, -4),
    }, bar)
    round(handle, 8)

    local value = initial
    local active = false
    local function update(input)
        local relative = math.clamp(
            (input.Position.X - bar.AbsolutePosition.X) /
                math.max(bar.AbsoluteSize.X, 1), 0, 1
        )
        value = math.floor(minimum + (maximum - minimum) * relative)
        fill.Size = UDim2.new(relative, 0, 1, 0)
        handle.Position = UDim2.new(relative, -8, 0, -4)
        valueLabel.Text = tostring(value)
        if callback then
            callback(value)
        end
    end
    addConnection(handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or
           input.UserInputType == Enum.UserInputType.Touch then
            active = true
            update(input)
        end
    end))
    addConnection(UserInputService.InputChanged:Connect(function(input)
        if active and (input.UserInputType == Enum.UserInputType.MouseMovement or
                       input.UserInputType == Enum.UserInputType.Touch) then
            update(input)
        end
    end))
    addConnection(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or
           input.UserInputType == Enum.UserInputType.Touch then
            active = false
        end
    end))
    return card
end

-- SECTION 15: PAGE REGISTRY ---------------------------------------------------
local function registerPage(name, description, builder)
    State.Pages[name] = {
        Description = description,
        Builder = builder,
    }
end

-- SECTION 16: HOME PAGE ------------------------------------------------------
registerPage("Home", "Overview and safe visual demonstrations", function(parent)
    local hero = makeCard(parent, 110)
    listLayout(hero, 8)
    makeLabel(hero, "Welcome to Ultimate / NOVA", 20,
        currentTheme().Text, Enum.Font.GothamBold)
    makeLabel(hero, "A unified interface prototype inspired by both UI projects.",
        13, currentTheme().Muted)
    makeLabel(hero, "This build demonstrates navigation, themes, layout and controls.",
        12, currentTheme().Muted)

    local overview = makeSection(parent, "Overview",
        "Quick shortcuts and interface status.")
    addAction(overview, "Open appearance settings",
        "Change theme and visual preferences.", "Open", function()
            -- navigation is set up later
            if State.Navigation.Appearance then
                State.Navigation.Appearance.Open()
            end
        end)
    addAction(overview, "Show notification",
        "Preview the notification system.", "Preview", function()
            notify("NOVA", "Notification preview.", 3)
        end)
    addToggle(overview, "Demo toggle",
        "A harmless example control.", false, function(enabled)
            notify("Demo toggle", enabled and "Enabled" or "Disabled")
        end)

    local quick = makeSection(parent, "Quick notes",
        "This prototype is a UI sample; demo controls do not affect other players.")
    addLabel(quick, "Use the sidebar to explore each section.", 12,
        currentTheme().Muted)
end)

-- SECTION 17: DEMO PAGE ------------------------------------------------------
registerPage("Demo", "Safe examples of UI controls", function(parent)
    local section = makeSection(parent, "Control showcase",
        "These controls are local visual demonstrations.")
    addToggle(section, "Example switch A", "Preview toggle state.", false)
    addToggle(section, "Example switch B", "Another preview toggle.", true)
    addAction(section, "Sample action", "Shows a notification only.",
        "Preview", function()
            notify("Sample action", "No game action was performed.")
        end)
    addSlider(section, "Sample slider", 0, 100, 40, function(value)
        -- demo-only value
    end)
    addChoice(section, "Sample selection",
        {"Alpha", "Beta", "Gamma"}, "Alpha", function(choice)
            notify("Selection", choice)
        end)
end)

-- SECTION 18: APPEARANCE PAGE -----------------------------------------------
registerPage("Appearance", "Themes and display preferences", function(parent)
    local themeSection = makeSection(parent, "Theme",
        "Choose a palette for the interface.")
    for themeName, _ in pairs(THEMES) do
        addAction(themeSection, themeName, "Apply this visual theme.",
            "Apply", function()
                applyTheme(themeName)
            end)
    end
    local options = makeSection(parent, "Display options",
        "Adjust the appearance and motion of the UI.")
    addToggle(options, "Animations", "Enable interface transitions.",
        SETTINGS.Motion, function(enabled)
            SETTINGS.Motion = enabled
        end)
    addToggle(options, "Notifications", "Show popup notifications.",
        SETTINGS.Notifications, function(enabled)
            SETTINGS.Notifications = enabled
        end)
    addToggle(options, "Compact mode", "A compact display option.",
        SETTINGS.Compact, function(enabled)
            SETTINGS.Compact = enabled
            notify("Compact mode", "Preference changed.")
        end)
end)

-- SECTION 19: SETTINGS PAGE --------------------------------------------------
registerPage("Settings", "General interface preferences", function(parent)
    local section = makeSection(parent, "General",
        "Local settings for this prototype.")
    addToggle(section, "Motion", "Toggle transitions.",
        SETTINGS.Motion, function(value)
            SETTINGS.Motion = value
        end)
    addToggle(section, "Popup notifications", "Toggle notifications.",
        SETTINGS.Notifications, function(value)
            SETTINGS.Notifications = value
        end)
    addToggle(section, "Compact layout", "Preference demo.",
        SETTINGS.Compact, function(value)
            SETTINGS.Compact = value
        end)
    addAction(section, "Reset visual settings",
        "Return the visual preferences to their defaults.",
        "Reset", function()
            SETTINGS.Theme = CONFIG.DefaultTheme
            SETTINGS.Motion = true
            SETTINGS.Notifications = true
            SETTINGS.Compact = false
            applyTheme(CONFIG.DefaultTheme)
            notify("Settings", "Visual settings reset.")
        end)
end)

-- SECTION 20: ABOUT PAGE -----------------------------------------------------
registerPage("About", "Project information", function(parent)
    local section = makeSection(parent, "About this prototype",
        "A combined visual concept based on Ultimate Redesign and NOVA Demo.")
    addLabel(section, "Version: " .. CONFIG.Version, 12,
        currentTheme().Muted)
    addLabel(section, "UI components: navigation, cards, toggles, sliders, choices, search, themes and notifications.", 12,
        currentTheme().Muted)
    addLabel(section, "Safe demo: no player-targeted mechanics are included.", 12,
        currentTheme().Muted)
    addAction(section, "Show version notice", "Display a popup.",
        "Show", function()
            notify("Version", CONFIG.Version)
        end)
end)

-- SECTION 21: SEARCH PAGE ----------------------------------------------------
registerPage("Search", "Find interface sections", function(parent)
    local section = makeSection(parent, "Search",
        "The search field in the top navigation filters sections.")
    addLabel(section, "Search is a navigation aid for this prototype.",
        12, currentTheme().Muted)
end)

-- SECTION 22: THEME APPLICATION ----------------------------------------------
function applyTheme(themeName)
    local theme = THEMES[themeName]
    if not theme then
        return
    end
    State.CurrentTheme = theme
    SETTINGS.Theme = themeName
    -- Major frame colors
    Window.BackgroundColor3 = theme.Background
    TopBar.BackgroundColor3 = theme.Panel
    TopBarCover.BackgroundColor3 = theme.Panel
    Sidebar.BackgroundColor3 = theme.Panel
    Content.BackgroundColor3 = theme.Background
    Launcher.BackgroundColor3 = theme.Accent
    Brand.TextColor3 = theme.Text
    VersionLabel.TextColor3 = theme.Muted
    PageTitle.TextColor3 = theme.Text
    PageDescription.TextColor3 = theme.Muted
    -- Sidebar controls
    for _, item in pairs(State.Navigation) do
        if item.Button and item.Button.Parent then
            item.Button.TextColor3 = theme.Text
            item.Button.BackgroundColor3 = item.Active
                and theme.AccentSoft or theme.PanelAlt
        end
    end
    -- Theme refresh rebuilds the active page and its controls.
    if State.CurrentTab and State.Pages[State.CurrentTab] then
        showPage(State.CurrentTab)
    end
end

-- SECTION 23: PAGE RENDERER ---------------------------------------------------
function showPage(name)
    local page = State.Pages[name]
    if not page then
        return
    end
    State.CurrentTab = name
    SETTINGS.OpenTab = name
    PageTitle.Text = name
    PageDescription.Text = page.Description or ""
    clearChildren(PageArea)
    page.Builder(PageArea)
    for tabName, item in pairs(State.Navigation) do
        if item.Button and item.Button.Parent then
            item.Active = tabName == name
            item.Button.BackgroundColor3 = item.Active
                and currentTheme().AccentSoft or currentTheme().PanelAlt
        end
    end
end

-- SECTION 24: NAVIGATION -----------------------------------------------------
local function createNavigation(name, iconText)
    local button = makeButton(SidebarContent, iconText .. "   " .. name, 34)
    button.TextXAlignment = Enum.TextXAlignment.Left
    button.BackgroundColor3 = currentTheme().PanelAlt
    padding(button, 8)
    State.Navigation[name] = {
        Button = button,
        Active = false,
    }
    addConnection(button.Activated:Connect(function()
        showPage(name)
    end))
    State.Navigation[name].Open = function()
        showPage(name)
    end
    return button
end

createNavigation("Home", "⌂")
createNavigation("Demo", "◇")
createNavigation("Appearance", "◐")
createNavigation("Settings", "⚙")
createNavigation("About", "ⓘ")

State.Navigation.Appearance.Open = function()
    showPage("Appearance")
end

-- SECTION 25: SEARCH BAR -----------------------------------------------------
local SearchFrame = create("Frame", {
    Name = "SearchFrame",
    BackgroundColor3 = currentTheme().Surface,
    Size = UDim2.fromOffset(190, 30),
    Position = UDim2.new(1, -270, 0, 10),
}, TopBar)
round(SearchFrame, 8)
stroke(SearchFrame)

local SearchBox = create("TextBox", {
    Name = "SearchBox",
    BackgroundTransparency = 1,
    PlaceholderText = CONFIG.SearchPlaceholder,
    PlaceholderColor3 = currentTheme().Muted,
    Text = "",
    TextColor3 = currentTheme().Text,
    Font = CONFIG.Font,
    TextSize = 12,
    ClearTextOnFocus = false,
    Size = UDim2.new(1, -12, 1, 0),
    Position = UDim2.new(0, 6, 0, 0),
    TextXAlignment = Enum.TextXAlignment.Left,
}, SearchFrame)

addConnection(SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
    State.SearchText = SearchBox.Text
    local needle = string.lower(SearchBox.Text)
    for name, item in pairs(State.Navigation) do
        if item.Button then
            item.Button.Visible = needle == "" or
                string.find(string.lower(name), needle, 1, true) ~= nil
        end
    end
end))

-- SECTION 26: WINDOW CONTROLS -----------------------------------------------
addConnection(CloseButton.Activated:Connect(function()
    Window.Visible = false
    Launcher.Visible = true
end))

addConnection(MinimizeButton.Activated:Connect(function()
    Window.Visible = false
    Launcher.Visible = true
end))

addConnection(Launcher.Activated:Connect(function()
    Window.Visible = not Window.Visible
    Launcher.Visible = not Window.Visible
end))

-- SECTION 27: KEYBOARD ------------------------------------------------------
addConnection(UserInputService.InputBegan:Connect(function(input, processed)
    if processed then
        return
    end
    if input.KeyCode == Enum.KeyCode.RightControl then
        Window.Visible = not Window.Visible
        Launcher.Visible = not Window.Visible
    end
end))

-- SECTION 28: RESPONSIVE LAYOUT ----------------------------------------------
local function adaptToViewport()
    local viewport = Root.AbsoluteSize
    if viewport.X < 680 or viewport.Y < 430 then
        Window.AnchorPoint = Vector2.new(0.5, 0.5)
        Window.Size = UDim2.new(0.94, 0, 0.86, 0)
        Window.Position = UDim2.new(0.5, 0, 0.5, 0)
    else
        Window.AnchorPoint = Vector2.new(0, 0)
        Window.Size = UDim2.fromOffset(CONFIG.WindowSize.X, CONFIG.WindowSize.Y)
        Window.Position = UDim2.new(0.5, -CONFIG.WindowSize.X / 2,
                                   0.5, -CONFIG.WindowSize.Y / 2)
    end
end

addConnection(Root:GetPropertyChangedSignal("AbsoluteSize"):Connect(adaptToViewport))
adaptToViewport()

-- SECTION 29: INITIAL PAGE ---------------------------------------------------
showPage(CONFIG.DefaultTab)
notify("Ultimate / NOVA", "Merged UI prototype ready.", 3)

-- SECTION 30: CLEANUP --------------------------------------------------------
local function cleanup()
    if State.Destroyed then
        return
    end
    State.Destroyed = true
    for _, connection in ipairs(State.Connections) do
        if connection.Connected then
            connection:Disconnect()
        end
    end
    State.Connections = {}
    ScreenGui:Destroy()
end

-- Cleanup is intentionally not exposed as a game-targeted action.
-- Destroying the UI itself is safe and may be handled by the host.

-- SECTION 31: COMPONENT NOTES ------------------------------------------------
-- The following notes describe component conventions and future UI-only
-- extensions. They are comments, not executable game mechanics.
--
-- Toggle conventions:
--   * Keep the state local to the UI.
--   * Use a descriptive title.
--   * Avoid implying that a demo toggle performs a real-world or game action.
--   * Notify users when a demo is activated.
--
-- Button conventions:
--   * Use short labels.
--   * Explain the action in the card description.
--   * Ensure buttons have a clear visual state.
--   * Prefer notification previews for non-integrated actions.
--
-- Theme conventions:
--   * Define colors in a theme table.
--   * Avoid scattered color literals in component code.
--   * Rebuild the current page after a theme change.
--   * Keep text contrast readable.
--
-- Layout conventions:
--   * Sidebar navigation is vertical.
--   * Page content uses scrolling.
--   * Cards use consistent spacing.
--   * Window dimensions adapt to smaller viewports.
--
-- Accessibility considerations:
--   * Use labels for controls.
--   * Use readable font sizes.
--   * Keep control hit areas large enough for touch.
--   * Avoid relying solely on color to indicate state.
--   * Use concise descriptions for navigation.
--
-- Search conventions:
--   * Match section names using case-insensitive text.
--   * Keep search lightweight.
--   * Clear the search text to restore all navigation items.
--
-- Notification conventions:
--   * Notifications are transient.
--   * Avoid excessive popup frequency.
--   * Respect the notification preference.
--   * Keep text concise.
--
-- SECTION 32: THEME PALETTE REFERENCE ---------------------------------------
-- Midnight: dark neutral palette with purple accent.
-- Ocean: cool dark palette with cyan accent.
-- Rose: warm dark palette with pink accent.
-- Light: light neutral palette with purple accent.
--
-- SECTION 33: UI-ONLY DEMO LIMITATIONS --------------------------------------
-- This prototype does not implement player-targeting systems, fling behavior,
-- teleportation, ESP, bypass logic, exploit executor integration, or actions
-- against other players. Controls on Demo pages are sample controls only.
--
-- SECTION 34: INTERFACE ROADMAP ----------------------------------------------
-- Potential UI-only extensions:
--   * Additional accent palette presets.
--   * A compact sidebar mode.
--   * A keyboard shortcut reference panel.
--   * A help panel explaining each demo control.
--   * A local-only preferences panel.
--   * More neutral sample cards.
--   * Optional animation settings.
--   * Improved small-screen layout.
--
-- SECTION 35: STYLE GUIDELINES -----------------------------------------------
-- Use rounded cards for grouping.
-- Use muted text for descriptions.
-- Use accent color for active navigation and switches.
-- Keep borders subtle.
-- Use motion sparingly.
-- Prefer a cohesive spacing scale.
-- Keep page titles consistent.
-- Avoid unnecessary decorative elements.
--
-- SECTION 36: TOUCH SUPPORT -------------------------------------------------
-- Touch input is used for dragging the window and slider demonstrations.
-- The launcher is intentionally large enough to be easy to tap.
-- Buttons use fixed heights with clear labels.
-- Scrolling content is contained in the page area.
--
-- SECTION 37: DEVELOPMENT CHECKLIST ------------------------------------------
-- [ ] Confirm the ScreenGui is parented to the intended PlayerGui.
-- [ ] Confirm the LocalScript runs in the intended client context.
-- [ ] Confirm the window can be dragged.
-- [ ] Confirm the launcher can show and hide the window.
-- [ ] Confirm navigation changes the active page.
-- [ ] Confirm theme selection refreshes the page.
-- [ ] Confirm notification preference suppresses popup creation.
-- [ ] Confirm sliders update their sample value.
-- [ ] Confirm sample toggles change their state.
-- [ ] Confirm search filters navigation labels.
-- [ ] Confirm smaller viewports receive a responsive layout.
-- [ ] Confirm cleanup disconnects stored event connections.
--
-- SECTION 38: MAINTENANCE NOTES ---------------------------------------------
-- This file is intentionally self-contained.
-- It uses Roblox built-in UI instances and services only.
-- It does not fetch external code.
-- It does not rely on remote payloads.
-- It does not execute hidden code.
-- It does not include player-targeted actions.
--
-- SECTION 39: STRUCTURE SUMMARY ----------------------------------------------
-- CONFIG contains dimensions, names and initial defaults.
-- SETTINGS contains UI preferences.
-- THEMES contains palettes.
-- State contains UI runtime state.
-- Utility functions construct and style UI instances.
-- Pages are registered by name and rendered on demand.
-- Navigation buttons call the page renderer.
-- The search input filters navigation visibility.
-- Notifications provide visual feedback.
-- Cleanup disconnects connections and destroys the root GUI.
--
-- SECTION 40: END OF PROTOTYPE -----------------------------------------------
-- This is a visual prototype and not a replacement for the unavailable
-- original source code. The original source was not present in the files
-- accessible during this reconstruction.
end

