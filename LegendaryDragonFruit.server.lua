-- LEGENDARY DRAGON FRUIT - Roblox Studio starter asset
-- Place this Script in ServerScriptService and press Play.
-- It creates a Tool in StarterPack. Activating it summons a temporary
-- armored dragon showcase with animated wings and magical particles.
-- This is a procedural blockout: replace the primitive geometry with your
-- own meshes for a production-quality character.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local StarterPack = game:GetService("StarterPack")

local TOOL_NAME = "Legendary Dragon Fruit"
local GOLD = Color3.fromRGB(255, 190, 40)
local GOLD_LIGHT = Color3.fromRGB(255, 230, 120)
local TEAL = Color3.fromRGB(0, 220, 190)
local EMERALD = Color3.fromRGB(0, 125, 95)
local BLUE = Color3.fromRGB(25, 55, 125)
local PURPLE = Color3.fromRGB(130, 55, 220)
local DARK = Color3.fromRGB(15, 20, 38)
local RED = Color3.fromRGB(155, 25, 45)

local function makePart(parent, name, size, cf, color, material, shape)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.CFrame = cf
    p.Color = color
    p.Material = material or Enum.Material.SmoothPlastic
    p.Shape = shape or Enum.PartType.Block
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.CanCollide = false
    p.Anchored = true
    p.Parent = parent
    return p
end

local function addGlow(part, color, range, brightness)
    local light = Instance.new("PointLight")
    light.Color = color
    light.Range = range or 12
    light.Brightness = brightness or 2
    light.Parent = part
end

local function addParticles(part, colorA, colorB, rate, speed, lifetime)
    local att = Instance.new("Attachment")
    att.Parent = part
    local em = Instance.new("ParticleEmitter")
    em.Color = ColorSequence.new(colorA, colorB)
    em.LightEmission = 0.9
    em.Rate = rate or 24
    em.Lifetime = NumberRange.new(lifetime or 1, (lifetime or 1) * 1.7)
    em.Speed = NumberRange.new(speed or 1, (speed or 1) * 2)
    em.SpreadAngle = Vector2.new(180, 180)
    em.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.22),
        NumberSequenceKeypoint.new(0.5, 0.12),
        NumberSequenceKeypoint.new(1, 0)
    })
    em.Parent = att
    return em
end

local function addWeldedPart(parent, handle, name, size, offset, color, material, shape)
    local p = makePart(parent, name, size, handle.CFrame * offset, color, material, shape)
    p.Anchored = false
    local weld = Instance.new("WeldConstraint")
    weld.Part0 = handle
    weld.Part1 = p
    weld.Parent = p
    return p
end

local function makeFruitTool()
    local old = StarterPack:FindFirstChild(TOOL_NAME)
    if old then old:Destroy() end

    local tool = Instance.new("Tool")
    tool.Name = TOOL_NAME
    tool.ToolTip = "A legendary fruit that summons the Armored Emerald Dragon"
    tool.RequiresHandle = true
    tool.CanBeDropped = false

    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Shape = Enum.PartType.Ball
    handle.Size = Vector3.new(2.4, 2.4, 2.1)
    handle.Color = TEAL
    handle.Material = Enum.Material.Glass
    handle.TopSurface = Enum.SurfaceType.Smooth
    handle.BottomSurface = Enum.SurfaceType.Smooth
    handle.Parent = tool

    local glow = Instance.new("PointLight")
    glow.Color = TEAL
    glow.Range = 14
    glow.Brightness = 2.5
    glow.Parent = handle

    addWeldedPart(tool, handle, "EmeraldCore", Vector3.new(1.9, 1.9, 1.8), CFrame.new(0, 0, 0), EMERALD, Enum.Material.Neon, Enum.PartType.Ball)
    addWeldedPart(tool, handle, "CoreSheen", Vector3.new(1.45, 1.45, 1.4), CFrame.new(0, 0, -0.18), TEAL, Enum.Material.Glass, Enum.PartType.Ball)

    -- Curved-horn impression, made from tapered gold segments.
    for side = -1, 1, 2 do
        local base = Vector3.new(side * 0.55, 0.75, -0.05)
        local mid = Vector3.new(side * 0.82, 1.15, -0.02)
        local tip = Vector3.new(side * 0.62, 1.55, 0.02)
        local a = addWeldedPart(tool, handle, "GoldenHornBase", Vector3.new(0.28, 0.7, 0.28), CFrame.new(base) * CFrame.Angles(0, 0, math.rad(side * -25)), GOLD, Enum.Material.Metal, Enum.PartType.Cylinder)
        local b = addWeldedPart(tool, handle, "GoldenHornTip", Vector3.new(0.18, 0.55, 0.18), CFrame.new(mid) * CFrame.Angles(0, 0, math.rad(side * 35)), GOLD_LIGHT, Enum.Material.Metal, Enum.PartType.Cylinder)
    end

    addWeldedPart(tool, handle, "PurpleCrownGem", Vector3.new(0.55, 0.65, 0.4), CFrame.new(0, 1.05, -0.65), PURPLE, Enum.Material.Neon, Enum.PartType.Ball)
    addWeldedPart(tool, handle, "CrownPoint", Vector3.new(0.18, 0.48, 0.18), CFrame.new(0, 1.48, -0.65), PURPLE, Enum.Material.Neon, Enum.PartType.Cylinder)

    -- Three orbit bands approximated by small gold spheres around the fruit.
    for band = 1, 3 do
        local radius = 1.45 + (band - 1) * 0.12
        for i = 1, 20 do
            local angle = (i / 20) * math.pi * 2
            local x = math.cos(angle) * radius
            local y = math.sin(angle) * radius * 0.55
            local z = math.sin(angle) * 0.42
            addWeldedPart(tool, handle, "OrbitGold", Vector3.new(0.13, 0.13, 0.13), CFrame.new(x, y, z), band == 2 and GOLD_LIGHT or GOLD, Enum.Material.Neon, Enum.PartType.Ball)
        end
    end

    addWeldedPart(tool, handle, "MidnightSideAccentL", Vector3.new(0.45, 1.2, 0.5), CFrame.new(-1.0, 0.05, 0.1) * CFrame.Angles(0, 0, math.rad(-18)), DARK, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
    addWeldedPart(tool, handle, "MidnightSideAccentR", Vector3.new(0.45, 1.2, 0.5), CFrame.new(1.0, 0.05, 0.1) * CFrame.Angles(0, 0, math.rad(18)), BLUE, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
    addParticles(handle, TEAL, GOLD_LIGHT, 18, 1.5, 1.1)

    tool.Parent = StarterPack
end

makeFruitTool()


local tool = StarterPack:WaitForChild(TOOL_NAME)
local busy = false
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local GOLD = Color3.fromRGB(255, 190, 40)
local GOLD_LIGHT = Color3.fromRGB(255, 230, 120)
local TEAL = Color3.fromRGB(0, 220, 190)
local EMERALD = Color3.fromRGB(0, 125, 95)
local BLUE = Color3.fromRGB(25, 55, 125)
local RED = Color3.fromRGB(155, 25, 45)
local DARK = Color3.fromRGB(15, 20, 38)

local function part(parent, name, size, cf, color, material, shape)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.CFrame = cf
    p.Color = color
    p.Material = material or Enum.Material.SmoothPlastic
    p.Shape = shape or Enum.PartType.Block
    p.Anchored = true
    p.CanCollide = false
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = parent
    return p
end

local function glow(p, color, range, brightness)
    local l = Instance.new("PointLight")
    l.Color = color
    l.Range = range or 20
    l.Brightness = brightness or 3
    l.Parent = p
end

local function dragonEffect(position)
    local fx = Instance.new("Part")
    fx.Name = "DragonTransformationBurst"
    fx.Shape = Enum.PartType.Ball
    fx.Size = Vector3.new(2, 2, 2)
    fx.CFrame = CFrame.new(position)
    fx.Anchored = true
    fx.CanCollide = false
    fx.Material = Enum.Material.Neon
    fx.Color = TEAL
    fx.Transparency = 0.25
    fx.Parent = workspace
    glow(fx, GOLD_LIGHT, 35, 6)
    local tween = TweenService:Create(fx, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = Vector3.new(24, 24, 24), Transparency = 1})
    tween:Play()
    Debris:AddItem(fx, 1)
end

local function createDragon(origin, player)
    local model = Instance.new("Model")
    model.Name = player.Name .. "_LegendaryEmeraldDragon"
    model.Parent = workspace

    -- Dragon faces the direction the player is facing.
    local forward = origin.LookVector
    local base = CFrame.lookAt(origin.Position + forward * 13 + Vector3.new(0, 1, 0), origin.Position + forward * 25 + Vector3.new(0, 1, 0))
    local function at(x, y, z)
        return base * CFrame.new(x, y, z)
    end

    local root = part(model, "DragonRoot", Vector3.new(1, 1, 1), at(0, 0, 0), TEAL, Enum.Material.Neon, Enum.PartType.Ball)
    root.Transparency = 1
    model.PrimaryPart = root

    -- Muscular emerald body, long neck, and armored chest.
    local torso = part(model, "ArmoredBody", Vector3.new(5.2, 4.2, 7), at(0, 0, 0), EMERALD, Enum.Material.Slate, Enum.PartType.Ball)
    local chest = part(model, "RoyalBlueChestPlate", Vector3.new(4.6, 3.7, 1.0), at(0, 0.4, -3.1), BLUE, Enum.Material.Metal, Enum.PartType.Ball)
    local redTrim = part(model, "CrimsonChestTrim", Vector3.new(3.5, 1.2, 0.55), at(0, -1.45, -3.45), RED, Enum.Material.Metal, Enum.PartType.Block)
    local emblem = part(model, "GoldenCrossEmblem", Vector3.new(0.65, 2.8, 0.25), at(0, 0.2, -3.75), GOLD_LIGHT, Enum.Material.Neon, Enum.PartType.Block)
    local crossBar = part(model, "EmblemCrossbar", Vector3.new(2.0, 0.48, 0.28), at(0, 0.35, -3.78), GOLD_LIGHT, Enum.Material.Neon, Enum.PartType.Block)
    glow(emblem, GOLD, 24, 5)

    local neck = part(model, "GoldenScaledNeck", Vector3.new(2.8, 5.3, 2.8), at(0, 3.1, -2.2) * CFrame.Angles(math.rad(-18), 0, 0), Color3.fromRGB(220, 175, 105), Enum.Material.Slate, Enum.PartType.Cylinder)
    local head = part(model, "ArmoredDragonHead", Vector3.new(3.5, 2.8, 3.4), at(0, 6.0, -3.2), Color3.fromRGB(205, 165, 105), Enum.Material.Slate, Enum.PartType.Ball)
    local helmet = part(model, "BlueGoldHelmet", Vector3.new(3.8, 2.2, 3.2), at(0, 6.7, -3.35), BLUE, Enum.Material.Metal, Enum.PartType.Ball)
    local helmetCrest = part(model, "HelmetGoldCrest", Vector3.new(0.55, 2.0, 3.3), at(0, 7.7, -3.4), GOLD, Enum.Material.Metal, Enum.PartType.Block)
    local visor = part(model, "DarkVisor", Vector3.new(2.4, 0.55, 0.18), at(0, 6.75, -4.9), DARK, Enum.Material.Metal, Enum.PartType.Block)
    for side = -1, 1, 2 do
        part(model, "GoldenHorn", Vector3.new(0.55, 2.4, 0.55), at(side * 1.45, 7.7, -2.5) * CFrame.Angles(0, 0, math.rad(side * 24)), GOLD_LIGHT, Enum.Material.Metal, Enum.PartType.Cylinder)
        part(model, "ShoulderArmor", Vector3.new(2.0, 2.0, 2.0), at(side * 2.7, 1.5, -2.0), BLUE, Enum.Material.Metal, Enum.PartType.Ball)
        part(model, "ShoulderGoldTrim", Vector3.new(1.65, 0.35, 1.65), at(side * 2.7, 2.3, -2.0), GOLD, Enum.Material.Metal, Enum.PartType.Ball)
    end

    -- Four sturdy legs with gold claws.
    for _, x in ipairs({-1.9, 1.9}) do
        for _, z in ipairs({-2.1, 2.4}) do
            local leg = part(model, "ArmoredLeg", Vector3.new(1.45, 3.2, 1.55), at(x, -2.7, z), EMERALD, Enum.Material.Slate, Enum.PartType.Cylinder)
            part(model, "BlueLegGuard", Vector3.new(1.55, 1.2, 1.65), at(x, -2.1, z - 0.25), BLUE, Enum.Material.Metal, Enum.PartType.Ball)
            for claw = -1, 1 do
                part(model, "GoldenClaw", Vector3.new(0.32, 0.75, 0.35), at(x + claw * 0.38, -4.15, z - 0.3), GOLD_LIGHT, Enum.Material.Metal, Enum.PartType.Cylinder)
            end
        end
    end

    -- Tail segments taper toward a bright golden tip.
    for i = 1, 5 do
        local z = 3.4 + i * 1.25
        local width = 1.5 - i * 0.19
        part(model, "EmeraldTailSegment", Vector3.new(width, width, 1.65), at(0, -0.15 - i * 0.12, z), EMERALD, Enum.Material.Slate, Enum.PartType.Ball)
    end
    part(model, "GoldenTailTip", Vector3.new(0.45, 0.45, 1.1), at(0, -0.8, 10.2), GOLD_LIGHT, Enum.Material.Neon, Enum.PartType.Ball)

    -- Broad green wings with gold leading edges. Wings flap using tweens.
    local wings = {}
    for side = -1, 1, 2 do
        local wing = part(model, "EmeraldWing", Vector3.new(0.45, 0.35, 8.5), at(side * 3.1, 2.4, -0.3) * CFrame.Angles(0, 0, math.rad(side * 22)), Color3.fromRGB(35, 155, 105), Enum.Material.SmoothPlastic, Enum.PartType.Block)
        wing.Size = Vector3.new(0.5, 0.35, 8.5)
        local membrane = part(model, "WingMembrane", Vector3.new(0.18, 3.7, 7.8), at(side * 5.4, 2.2, 0.0) * CFrame.Angles(0, 0, math.rad(side * 18)), Color3.fromRGB(65, 175, 120), Enum.Material.Fabric, Enum.PartType.Block)
        membrane.Transparency = 0.12
        part(model, "WingGoldRib", Vector3.new(0.22, 0.22, 8.2), at(side * 3.2, 2.4, -0.3) * CFrame.Angles(0, 0, math.rad(side * 22)), GOLD, Enum.Material.Neon, Enum.PartType.Block)
        table.insert(wings, {part = wing, original = wing.CFrame, side = side})
    end

    -- Gold energy along the neck and back.
    for i = 1, 6 do
        part(model, "GoldenScaleGlow", Vector3.new(0.22, 0.22, 1.2), at(0, 3.8 - i * 0.25, -3.2 + i * 0.75), GOLD_LIGHT, Enum.Material.Neon, Enum.PartType.Ball)
    end

    local aura = Instance.new("PointLight")
    aura.Color = GOLD
    aura.Range = 38
    aura.Brightness = 4
    aura.Parent = chest

    local att = Instance.new("Attachment")
    att.Parent = chest
    local particles = Instance.new("ParticleEmitter")
    particles.Color = ColorSequence.new(TEAL, GOLD_LIGHT)
    particles.LightEmission = 1
    particles.Rate = 35
    particles.Lifetime = NumberRange.new(0.7, 1.5)
    particles.Speed = NumberRange.new(2, 6)
    particles.SpreadAngle = Vector2.new(180, 180)
    particles.Size = NumberSequence.new(0.22, 0)
    particles.Parent = att

    -- Wings flap in a slow, looping showcase animation.
    task.spawn(function()
        while model.Parent do
            for _, info in ipairs(wings) do
                local target = info.original * CFrame.Angles(math.rad(info.side * 12), 0, math.rad(info.side * 18))
                TweenService:Create(info.part, TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {CFrame = target}):Play()
            end
            task.wait(0.65)
            for _, info in ipairs(wings) do
                TweenService:Create(info.part, TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {CFrame = info.original}):Play()
            end
            task.wait(0.65)
        end
    end)

    -- Small hover lift for a dramatic reveal.
    local startPivot = model:GetPivot()
    task.spawn(function()
        while model.Parent do
            model:PivotTo(startPivot * CFrame.new(0, 0.45, 0))
            task.wait(0.8)
            if not model.Parent then break end
            model:PivotTo(startPivot)
            task.wait(0.8)
        end
    end)

    Debris:AddItem(model, 14)
    return model
end

tool.Activated:Connect(function()
    if busy then return end
    local character = tool.Parent
    local player = Players:GetPlayerFromCharacter(character)
    if not player then return end
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    busy = true

    local fruitHandle = tool:FindFirstChild("Handle")
    if fruitHandle then fruitHandle.Transparency = 1 end
    for _, d in ipairs(tool:GetDescendants()) do
        if d:IsA("BasePart") then d.Transparency = 1 end
        if d:IsA("ParticleEmitter") then d.Enabled = false end
    end

    local burst = Instance.new("Part")
    burst.Name = "DragonFruitAwakening"
    burst.Shape = Enum.PartType.Ball
    burst.Size = Vector3.new(2, 2, 2)
    burst.CFrame = root.CFrame * CFrame.new(0, 2, -5)
    burst.Anchored = true
    burst.CanCollide = false
    burst.Material = Enum.Material.Neon
    burst.Color = TEAL
    burst.Transparency = 0.15
    burst.Parent = workspace
    local light = Instance.new("PointLight", burst)
    light.Color = GOLD_LIGHT
    light.Range = 32
    light.Brightness = 6
    TweenService:Create(burst, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = Vector3.new(20, 20, 20), Transparency = 1}):Play()
    Debris:AddItem(burst, 1)

    task.wait(0.55)
    createDragon(root.CFrame, player)
    task.wait(14)

    if fruitHandle and fruitHandle.Parent then fruitHandle.Transparency = 0 end
    for _, d in ipairs(tool:GetDescendants()) do
        if d:IsA("BasePart") and d.Name ~= "Handle" then d.Transparency = 0 end
        if d:IsA("ParticleEmitter") then d.Enabled = true end
    end
    busy = false
end)
