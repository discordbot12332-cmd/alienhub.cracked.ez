local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local ThemeGradient = WindUI:Gradient({
    ["100"] = { Color = Color3.fromHex("#4A4A4A"), Transparency = 0 },
    ["0"] = { Color = Color3.fromHex("#30ff6a"), Transparency = 0 },
}, { Rotation = 0 })

WindUI:AddTheme({
    Name = "Alien",
    Accent = Color3.fromHex("#18181b"),
    Background = Color3.fromHex("#101010"),
    Text = Color3.fromHex("#FFFFFF"),
    Icon = ThemeGradient,
    WindowTopbarTitle = ThemeGradient,
    WindowTopbarButtonIcon = ThemeGradient,
    WindowTopbarAuthor = ThemeGradient,
    TabIcon = ThemeGradient,
    PopupTitle = ThemeGradient,
    DialogBackground = Color3.fromHex("#101010"),
    PopupBackground = Color3.fromHex("#101010"),
    WindowBackground = Color3.fromHex("#101010"),
})

local Window = WindUI:CreateWindow({
    Title = "AlienHub | Flick",
    Author = "discord.gg/ZJwTMvkV2z",
    Folder = "AlienHub",
    Theme = "Alien",
    Icon = "rbxassetid://110242772816568",
    Transparent = true,
    User = { Enabled = true, Callback = function() end, Anonymous = false }
})

Window:Tag({ Title = "V1", Color = Color3.fromHex("#30ff6a"), Radius = 13 })

local DiscordData = { member_count = "Loading...", presence_count = "Loading..." }
pcall(function()
    local response = WindUI.Creator.Request({
        Url = "https://discord.com/api/v10/invites/ZJwTMvkV2z?with_counts=true",
        Method = "GET"
    })
    local decoded = HttpService:JSONDecode(response.Body)
    DiscordData.member_count = tostring(decoded.approximate_member_count)
    DiscordData.presence_count = tostring(decoded.approximate_presence_count)
    DiscordData.guild_name = decoded.guild.name
    DiscordData.guild_icon = decoded.guild.id .. "/" .. decoded.guild.icon
    DiscordData.guild_banner = decoded.guild.id .. "/" .. decoded.guild.banner
end)

local InfoTab = Window:Tab({ Title = "Information", Icon = "info" })
local MainTab = Window:Tab({ Title = "Main", Icon = "house" })
local VisualsTab = Window:Tab({ Title = "Visuals", Icon = "eye" })
local GunTab = Window:Tab({ Title = "Gun", Icon = "crosshair" })
local KnifeTab = Window:Tab({ Title = "Knife", Icon = "sword" })
local ShopTab = Window:Tab({ Title = "Shop", Icon = "shopping-cart" })
local MiscTab = Window:Tab({ Title = "Misc", Icon = "zap" })

InfoTab:Section({ Title = "JOIN Discord:", Icon = "info" })
InfoTab:Paragraph({
    Title = DiscordData.guild_name or "AlienHub",
    Desc = " <font color=\"#52525b\">•</font> Member Count: " .. DiscordData.member_count .. "\n <font color=\"#16a34a\">•</font> Online Count: " .. DiscordData.presence_count,
    Image = "https://cdn.discordapp.com/icons/" .. (DiscordData.guild_icon or "") .. ".png",
    Buttons = {
        { Title = "Copy Discord Invite", Icon = "link", Callback = function() setclipboard("https://discord.gg/ZJwTMvkV2z") end },
        { Title = "Update Info", Icon = "refresh-cw", Callback = function() print("Updating...") end }
    }
})

MainTab:Section({ Title = "Player:", Icon = "user-round-cog" })

MainTab:Slider({
    Title = "WalkSpeed",
    Flag = "WalkSpeed",
    Value = { Min = 20, Default = 20, Max = 100 },
    Callback = function(v) 
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then 
            LocalPlayer.Character.Humanoid.WalkSpeed = v 
        end 
    end
})

MainTab:Toggle({
    Title = "No Velocity",
    Flag = "NoVelocity",
    Callback = function(state) getgenv().NoVelocity = state end
})

MainTab:Toggle({
    Title = "Bunny Hop",
    Flag = "BunnyHop",
    Callback = function(state)
        getgenv().BHop = state
        task.spawn(function()
            while getgenv().BHop do
                if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
                    if LocalPlayer.Character.Humanoid.FloorMaterial ~= Enum.Material.Air then
                        LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                    end
                end
                task.wait(getgenv().BHopDelay or 0.01)
            end
        end)
    end
})

MainTab:Slider({
    Title = "Bunny Hop Delay",
    Flag = "BHopDelay",
    Value = { Min = 0, Default = 0.01, Max = 1 },
    Callback = function(v) getgenv().BHopDelay = v end
})

MainTab:Toggle({
    Title = "Auto Respawn",
    Flag = "AutoRespawn",
    Callback = function(state)
        getgenv().AutoRespawn = state
        task.spawn(function()
            while getgenv().AutoRespawn do
                if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("Humanoid") or LocalPlayer.Character.Humanoid.Health <= 0 then
                    task.wait(getgenv().RespawnDelay or 0)
                    ReplicatedStorage.Remotes.Command:FireServer("Play")
                end
                task.wait(0.5)
            end
        end)
    end
})

MainTab:Button({ Title = "Lobby", Callback = function() ReplicatedStorage.Remotes.Command:FireServer("Lobby") end })
MainTab:Button({ Title = "Play", Callback = function() ReplicatedStorage.Remotes.Command:FireServer("Play") end })

VisualsTab:Section({ Title = "Visuals:", Icon = "eye" })

VisualsTab:Toggle({ Title = "ESP", Flag = "ESPEnabled", Callback = function(s) getgenv().ESP = s end })
VisualsTab:Colorpicker({ Title = "ESP Color", Default = Color3.new(1,1,1), Callback = function(c) getgenv().ESPColor = c end })
VisualsTab:Toggle({ Title = "Outline", Flag = "ESPOutline", Callback = function(s) getgenv().Outline = s end })
VisualsTab:Slider({ Title = "Field of View", Value = {Min = 60, Default = 70, Max = 120}, Callback = function(v) Camera.FieldOfView = v end })

GunTab:Section({ Title = "Aimbot:", Icon = "crosshair" })

GunTab:Toggle({ Title = "Activate Aimlock", Flag = "AimlockActive", Callback = function(s) getgenv().Aimlock = s end })
GunTab:Dropdown({ Title = "Aimlock Type", Values = {"Nearest Player", "Nearest Mouse"}, Callback = function(v) getgenv().AimType = v end })
GunTab:Toggle({ Title = "Smooth Aimlock", Callback = function(s) getgenv().SmoothAim = s end })
GunTab:Slider({ Title = "Smooth Aimlock Speed", Value = {Min = 100, Default = 400, Max = 1000}, Callback = function(v) getgenv().SmoothSpeed = v end })
GunTab:Dropdown({ Title = "Aim Part", Values = {"Head", "Torso", "Feet"}, Callback = function(v) getgenv().AimPart = v end })

KnifeTab:Section({ Title = "Knife:", Icon = "sword" })

KnifeTab:Toggle({ Title = "Switch To Knife When Close", Flag = "AutoKnifeSwitch", Callback = function(s) getgenv().AutoKnife = s end })
KnifeTab:Slider({ Title = "S.T.K.W.C.T.P. Range", Value = {Min = 1, Default = 10, Max = 50}, Callback = function(v) getgenv().KnifeRange = v end })

ShopTab:Section({ Title = "Knife Crate:", Icon = "sword" })
ShopTab:Button({ Title = "Mass Open Knife Crate", Callback = function() print("Opening Knife Crates...") end })
ShopTab:Slider({ Title = "Knife Crate Count", Value = {Min = 0, Default = 5, Max = 25}, Callback = function(v) getgenv().KnifeCrateCount = v end })

ShopTab:Section({ Title = "Gun Crate:", Icon = "crosshair" })
ShopTab:Button({ Title = "Mass Open Gun Crate", Callback = function() print("Opening Gun Crates...") end })

MiscTab:Section({ Title = "RGB:", Icon = "zap" })

MiscTab:Slider({
    Title = "RGB Re-Apply Speed",
    Flag = "RGBReApplySpeed",
    Value = { Min = 0, Default = 1, Max = 5 },
    Step = 0.1,
    Callback = function(v) getgenv().RGBSpeed = v end
})

MiscTab:Dropdown({ Title = "RGB Type", Values = {"Material", "Highlight"}, Callback = function(v) getgenv().RGBType = v end })
MiscTab:Toggle({ Title = "Change Material To Neon", Value = true, Callback = function(s) getgenv().RGBNeon = s end })

MiscTab:Section({ Title = "Sound Effects" })
MiscTab:Input({ Title = "Hit SFX", Placeholder = "rbxassetid://...", Callback = function(v) getgenv().HitSFX = v end })
MiscTab:Input({ Title = "Critical SFX", Placeholder = "rbxassetid://...", Callback = function(v) getgenv().CritSFX = v end })
MiscTab:Button({ Title = "Apply Custom SFX", Callback = function() print("SFX Applied") end })
MiscTab:Toggle({ Title = "Auto Apply Custom SFX", Callback = function(s) getgenv().AutoSFX = s end })

WindUI:Notify({
    Title = "AlienHub Loaded",
    Content = "ez cracked",
    Duration = 5
})
