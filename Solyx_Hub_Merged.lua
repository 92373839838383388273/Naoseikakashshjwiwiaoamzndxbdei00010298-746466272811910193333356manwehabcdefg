--[[
    Solyx Hub (Merged)
    Mantidas do Solyx: Informations | Prop | Maps | Troll Players
    Resto: abas/opções do Coquette (sem Credits, Tags, API, WebSocket)
    SEM Gamepass / Horror / Shaders do Solyx
    Biblioteca: redzlib (Solyx)
]]

local oldLoadstring
oldLoadstring = hookfunction(loadstring, function(code, ...)
    if type(code) == "string" and string.match(string.lower(code), "slayer") then
        warn("[Proteção] Tentativa de carregar o Slayer Hub bloqueada!")
        return function() end
    end
    return oldLoadstring(code, ...)
end)

local ultimaExecucaoGlobal = _G.UltimaExecucaoGlobal or 0
local TEMPO_ESPERA = 20
if tick() - ultimaExecucaoGlobal < TEMPO_ESPERA then
    print("Aguarde mais " .. math.ceil(TEMPO_ESPERA - (tick() - ultimaExecucaoGlobal)) .. " segundos.")
    return
end
_G.UltimaExecucaoGlobal = tick()
print("Solyx Hub (Merged) executado!")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local StarterGui = game:GetService("StarterGui")
local TeleportService = game:GetService("TeleportService")
local LocalPlayer = Players.LocalPlayer

local redzlib = loadstring(game:HttpGet("https://raw.githubusercontent.com/92373839838383388273/Naoseikakashshjwiwiaoamzndxbdei00010298-746466272811910193333356manwehabcdefg/refs/heads/main/SolyxHub_Library_AZUL.lua%20(6).txt"))()

local Window = redzlib:MakeWindow({
    Title = "「Solyx Hub」",
    SubTitle = "By: Cafezin | Merged",
    SaveFolder = "SolyxHub_Merged_v1"
})

Window:AddMinimizeButton({
    Button = { Image = "rbxassetid://105488531172632", BackgroundTransparency = 100 },
    Corner = { CornerRadius = UDim.new(35, 1) },
})

task.delay(1, function()
    Window:Dialog({
        Title = "BEM-VINDO AO SOLYX HUB",
        Text = "Informations + Prop + Maps + Troll (Solyx) | Demais abas do Coquette",
        Options = {{ "Open", function()
            pcall(function() redzlib:Notify({ Title = "Solyx Hub", Text = "Bem-vindo(a)!", Duration = 5 }) end)
        end }}
    })
end)

--------------------------------------------------------------------
-- 1) INFORMATIONS (Solyx)
--------------------------------------------------------------------
local InfoTab = Window:MakeTab({ "Informations", "info" })
InfoTab:AddSection({ "Discord Server" })
InfoTab:AddDiscordInvite({
    Name = "Solyx Hub | community",
    Description = "agradecemos por entrar",
    Logo = "rbxassetid://127635882325660",
    Invite = "",
})
InfoTab:AddSection({ "Credits" })
InfoTab:AddParagraph({ "Owner", "cafezin and cookie" })
InfoTab:AddParagraph({ "Programmers", "cafezin" })

local playTimeParagraph = InfoTab:AddParagraph({ Title = "00:00:00", Text = "Script Usage Time:" })
local seconds = 0
task.spawn(function()
    while true do
        task.wait(1)
        seconds += 1
        playTimeParagraph:SetTitle(string.format("%02d:%02d:%02d", math.floor(seconds/3600), math.floor((seconds%3600)/60), seconds%60))
    end
end)

local serverTimeParagraph = InfoTab:AddParagraph({ Title = "00:00:00", Text = "Your Time On The Server" })
task.spawn(function()
    while true do
        task.wait(0.5)
        local s = math.floor(Workspace.DistributedGameTime)
        serverTimeParagraph:SetTitle(string.format("%02d:%02d:%02d", math.floor(s/3600), math.floor((s%3600)/60), s%60))
    end
end)

InfoTab:AddSection({ "Rejoin" })
InfoTab:AddButton({
    Name = "Rejoin",
    Callback = function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end
})

--------------------------------------------------------------------
-- 2) PROP (Solyx)
--------------------------------------------------------------------
local PropTab = Window:MakeTab({ "Prop", "box" })
PropTab:AddSection({ "Prop Molestador" })
PropTab:AddSection({ "Coloque qualquer prop no chão antes de ativar." })

do
    local targetPlayer, propActive = nil, false
    local propList, propConns = {}, {}
    local heartbeatConn, spinConn, rgbConn = nil, nil, nil
    local heightOffset, distance = -5, 3
    local tiltFB, turnLR, tiltSides, spinExtra = 0, 0, 0, 0
    local spinEnabled, rgbEnabled = false, false

    local function isMyProp(obj)
        local n = obj.Name
        return n:find("Prop" .. LocalPlayer.Name) or n:find(LocalPlayer.Name)
    end

    local function trackProp(obj)
        if not obj:FindFirstChild("SetCurrentCFrame") then return end
        for _, v in ipairs(propList) do if v == obj then return end end
        table.insert(propList, obj)
    end

    local function scanProps()
        local wc = Workspace:FindFirstChild("WorkspaceCom")
        if not wc then return end
        for _, folder in ipairs(wc:GetChildren()) do
            if folder:IsA("Folder") or folder:IsA("Model") then
                for _, child in ipairs(folder:GetChildren()) do
                    if isMyProp(child) then trackProp(child) end
                end
            end
        end
    end

    local function watchProps()
        local wc = Workspace:FindFirstChild("WorkspaceCom")
        if not wc then return end
        table.insert(propConns, wc.ChildAdded:Connect(function(child)
            task.wait(0.1)
            if child:IsA("Folder") or child:IsA("Model") then
                table.insert(propConns, child.ChildAdded:Connect(function(c2)
                    task.wait(0.1)
                    if isMyProp(c2) and propActive then trackProp(c2) end
                end))
                for _, c2 in ipairs(child:GetChildren()) do
                    if isMyProp(c2) and propActive then trackProp(c2) end
                end
            end
        end))
    end

    local function cleanPropList()
        for i = #propList, 1, -1 do
            local p = propList[i]
            if not p or not p.Parent or not p:FindFirstChild("SetCurrentCFrame") then
                table.remove(propList, i)
            end
        end
    end

    local playerOpts = {}
    for _, plr in ipairs(Players:GetPlayers()) do table.insert(playerOpts, plr.Name) end

    local propDropdown = PropTab:AddDropdown({
        Name = "Selecione o alvo",
        Options = playerOpts,
        Default = "",
        Callback = function(name)
            targetPlayer = (name and name ~= "") and Players:FindFirstChild(name) or nil
        end
    })

    PropTab:AddButton({
        Name = "Atualizar Lista de Jogadores",
        Callback = function()
            local t = {}
            for _, plr in ipairs(Players:GetPlayers()) do table.insert(t, plr.Name) end
            if propDropdown and propDropdown.Set then propDropdown:Set(t) end
        end
    })

    PropTab:AddToggle({
        Name = "Prop Molestador",
        Default = false,
        Callback = function(on)
            propActive = on
            if on then
                if not targetPlayer then
                    StarterGui:SetCore("SendNotification", { Title = "ERRO", Text = "Selecione um jogador!", Duration = 3 })
                    propActive = false
                    return
                end
                propList = {}
                scanProps()
                watchProps()
                heartbeatConn = RunService.Heartbeat:Connect(function()
                    if not propActive then return end
                    if not targetPlayer or not targetPlayer.Parent then propActive = false return end
                    local char = targetPlayer.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    if not hrp then return end
                    if tick() % 2 < 0.016 then cleanPropList() end
                    for i, v in ipairs(propList) do
                        if v and v.Parent and v:FindFirstChild("SetCurrentCFrame") then
                            local ang = math.rad((i - 1) * (360 / math.max(#propList, 1)))
                            local cf = CFrame.new(
                                hrp.Position + Vector3.new(math.sin(ang) * distance, heightOffset, math.cos(ang) * distance)
                            ) * CFrame.Angles(math.rad(tiltFB), ang + math.rad(turnLR) + spinExtra, math.rad(tiltSides))
                            pcall(function() v.SetCurrentCFrame:InvokeServer(cf) end)
                        end
                    end
                end)
            else
                if heartbeatConn then heartbeatConn:Disconnect() heartbeatConn = nil end
                for _, c in ipairs(propConns) do pcall(function() c:Disconnect() end) end
                propConns, propList = {}, {}
            end
        end
    })

    PropTab:AddToggle({
        Name = "Girar Prop",
        Default = false,
        Callback = function(on)
            spinEnabled = on
            if on then
                spinConn = RunService.Heartbeat:Connect(function()
                    if spinEnabled then spinExtra += 0.1 end
                end)
            else
                if spinConn then spinConn:Disconnect() spinConn = nil end
                spinExtra = 0
            end
        end
    })

    PropTab:AddToggle({
        Name = "Prop RGB",
        Default = false,
        Callback = function(on)
            rgbEnabled = on
            if on then
                rgbConn = RunService.Heartbeat:Connect(function()
                    if not rgbEnabled then return end
                    local color = Color3.fromHSV(tick() * 0.5 % 1, 1, 1)
                    for _, v in ipairs(propList) do
                        if v and v.Parent and v:FindFirstChild("ChangePropColor") then
                            pcall(function() v.ChangePropColor:InvokeServer(color) end)
                        end
                    end
                end)
            else
                if rgbConn then rgbConn:Disconnect() rgbConn = nil end
            end
        end
    })

    PropTab:AddSlider({ Name = "Subir e Descer Prop", Min = -10, Max = 10, Default = -5, Callback = function(v) heightOffset = v end })
    PropTab:AddSlider({ Name = "Distância do Jogador", Min = 1, Max = 10, Default = 3, Callback = function(v) distance = v end })
    PropTab:AddSlider({ Name = "Inclinar Frente/Trás", Min = -180, Max = 180, Default = 0, Callback = function(v) tiltFB = v end })
    PropTab:AddSlider({ Name = "Virar Esquerda/Direita", Min = -180, Max = 180, Default = 0, Callback = function(v) turnLR = v end })
    PropTab:AddSlider({ Name = "Inclinar Lados", Min = -180, Max = 180, Default = 0, Callback = function(v) tiltSides = v end })
end

--------------------------------------------------------------------
-- 3) MAPS (Solyx)
--------------------------------------------------------------------
local MapsTab = Window:MakeTab({ "Maps", "map" })
MapsTab:AddSection({ "Spawnar Mapas" })

local MAP_OPTIONS = { ["Cidade"] = 11420888914, ["FNAF Map"] = 8990982607 }
local selectedMap, activeMapModel, originalPlayerCFrame = "Cidade", nil, nil

MapsTab:AddDropdown({
    Name = "Escolher mapa",
    Options = { "Cidade", "FNAF Map" },
    Default = "Cidade",
    Callback = function(value)
        if MAP_OPTIONS[value] then selectedMap = value end
    end
})

local function removeActiveMap()
    if activeMapModel then pcall(function() activeMapModel:Destroy() end) activeMapModel = nil end
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if root and originalPlayerCFrame then pcall(function() root.CFrame = originalPlayerCFrame end) end
    originalPlayerCFrame = nil
end

MapsTab:AddButton({
    Name = "Spawnar mapa selecionado",
    Callback = function()
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not root then warn("[Solyx] Personagem não encontrado.") return end
        local assetId = MAP_OPTIONS[selectedMap]
        if not assetId then return end
        local ok, objects = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(assetId)) end)
        if not ok or not objects or not objects[1] then warn("[Solyx] Falha ao carregar mapa.") return end
        removeActiveMap()
        local model = objects[1]
        if not model:IsA("Model") then
            local wrapper = Instance.new("Model")
            model.Parent = wrapper
            model = wrapper
        end
        model.Name = "Solyx_" .. selectedMap:gsub("%W", "")
        for _, item in ipairs(model:GetDescendants()) do
            if item:IsA("BaseScript") then item:Destroy()
            elseif item:IsA("BasePart") then item.Anchored = true end
        end
        local boundsCFrame, boundsSize = model:GetBoundingBox()
        local spawnPosition = root.Position + root.CFrame.LookVector * 18
        local desired = Vector3.new(spawnPosition.X, root.Position.Y + 1200 + boundsSize.Y / 2, spawnPosition.Z)
        model:PivotTo(model:GetPivot() + (desired - boundsCFrame.Position))
        model.Parent = Workspace
        activeMapModel = model
        originalPlayerCFrame = root.CFrame
        local spawnPart
        for _, item in ipairs(model:GetDescendants()) do
            if item:IsA("SpawnLocation") or (item:IsA("BasePart") and item.Name:lower():find("spawn")) then
                spawnPart = item
                break
            end
        end
        if spawnPart then
            root.CFrame = spawnPart.CFrame + Vector3.new(0, spawnPart.Size.Y / 2 + 3, 0)
        else
            root.CFrame = CFrame.new(desired + Vector3.new(0, boundsSize.Y / 2 + 5, 0))
        end
    end
})

MapsTab:AddButton({ Name = "Remover mapa spawnado", Callback = removeActiveMap })

MapsTab:AddSection({ "Spawnar Carros" })
local selectedCar = "Dominator 1"
MapsTab:AddDropdown({
    Name = "Escolher carro",
    Options = { "Dominator 1", "Dominator 2", "Dominator 3", "TIV 1", "Tornado Shocker", "TIV 2" },
    Default = "Dominator 1",
    Callback = function(v) selectedCar = v end
})
MapsTab:AddButton({
    Name = "Spawnar carro selecionado",
    Callback = function()
        local api = getgenv and getgenv().SolyxVehicleAPI
        if not api or type(api.spawn) ~= "function" then
            warn("[Solyx] Sistema de direção não inicializado.")
            return
        end
        api.spawn(selectedCar)
    end
})
MapsTab:AddButton({
    Name = "Remover carro spawnado",
    Callback = function()
        local api = getgenv and getgenv().SolyxVehicleAPI
        if api and type(api.remove) == "function" then api.remove() end
    end
})

--------------------------------------------------------------------
-- 4) EVENTO (Coquette)
--------------------------------------------------------------------
local EventoTab = Window:MakeTab({ "Evento", "ticket" })
EventoTab:AddSection({ "Carnaval de Verão" })

do
    local ticketCollector = getgenv().CoquetteTicketCollector or {}
    ticketCollector.enabled = false
    ticketCollector.runId = (ticketCollector.runId or 0) + 1
    getgenv().CoquetteTicketCollector = ticketCollector

    local function getTickets()
        local summer = Workspace:FindFirstChild("SummerCarnival")
        local map = summer and summer:FindFirstChild("Map")
        local tickets = map and map:FindFirstChild("Tickets")
        local list = {}
        if not tickets then return list end
        for _, child in ipairs(tickets:GetChildren()) do
            local num = tonumber(child.Name:match("^Ticket(%d+)$"))
            local part = child:FindFirstChild("Ticket")
            if num and part and part:IsA("BasePart") then
                table.insert(list, { number = num, model = child, part = part })
            end
        end
        table.sort(list, function(a, b) return a.number < b.number end)
        return list
    end

    local function stillRunning(id)
        return ticketCollector.enabled and ticketCollector.runId == id
    end

    local function waitWhile(sec, id)
        local t = os.clock() + sec
        while stillRunning(id) and os.clock() < t do task.wait(0.05) end
        return stillRunning(id)
    end

    local function returnPos()
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp and ticketCollector.returnCFrame then
            hrp.CFrame = ticketCollector.returnCFrame
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end
        ticketCollector.returnCFrame = nil
    end

    local function collectPass(runId)
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return 0 end
        local tried = 0
        ticketCollector.returnCFrame = hrp.CFrame
        for _, t in ipairs(getTickets()) do
            if not stillRunning(runId) then break end
            if t.part.LocalTransparencyModifier < 0.95
                and ticketCollector.attempted[t.model] ~= true
                and t.part.Parent
                and t.part:FindFirstChildOfClass("TouchTransmitter") then
                ticketCollector.attempted[t.model] = true
                tried += 1
                pcall(function()
                    hrp.CFrame = t.part.CFrame * CFrame.new(0, 1.5, 0)
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.AssemblyAngularVelocity = Vector3.zero
                    task.wait(0.2)
                    firetouchinterest(hrp, t.part, 0)
                    task.wait(0.1)
                    firetouchinterest(hrp, t.part, 1)
                end)
                waitWhile(1.1, runId)
            end
        end
        returnPos()
        return tried
    end

    EventoTab:AddToggle({
        Name = "Coletar Tickets",
        Description = "Coleta somente os tickets visíveis.",
        Default = false,
        Callback = function(on)
            ticketCollector.enabled = on == true
            ticketCollector.runId += 1
            local runId = ticketCollector.runId
            if ticketCollector.enabled then
                ticketCollector.attempted = {}
                task.spawn(function()
                    while stillRunning(runId) do
                        local tried = collectPass(runId)
                        if stillRunning(runId) then waitWhile(tried == 0 and 3 or 1, runId) end
                    end
                    returnPos()
                end)
            else
                returnPos()
            end
        end
    })
end

EventoTab:AddToggle({
    Name = "Auto Balloon Pop",
    Description = "Auto acerta balões (evento).",
    Default = false,
    Callback = function(on)
        if not on then
            local f = getgenv().CoquetteBalloonFarm
            if f and f.setEnabled then f.setEnabled(false) end
            return
        end
        StarterGui:SetCore("SendNotification", { Title = "Balloon", Text = "Requer Summer Carnival ativo.", Duration = 4 })
    end
})

EventoTab:AddToggle({
    Name = "Auto Basketball",
    Description = "Arremessa na cesta (evento).",
    Default = false,
    Callback = function(on)
        if not on then
            local f = getgenv().CoquetteBasketballFarm
            if f and f.setEnabled then f.setEnabled(false) end
            return
        end
        StarterGui:SetCore("SendNotification", { Title = "Basketball", Text = "Requer Summer Carnival ativo.", Duration = 4 })
    end
})

--------------------------------------------------------------------
-- 5) JOGADOR (Coquette)
--------------------------------------------------------------------
local JogadorTab = Window:MakeTab({ "Jogador", "user" })
JogadorTab:AddSection({ "Movimento" })

local infJump = false
JogadorTab:AddSlider({
    Name = "Speed Player", Min = 16, Max = 888, Default = 16, Increment = 1,
    Callback = function(v)
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = v end
    end
})
JogadorTab:AddSlider({
    Name = "Jumppower", Min = 50, Max = 500, Default = 50, Increment = 1,
    Callback = function(v)
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.JumpPower = v end
    end
})
JogadorTab:AddSlider({
    Name = "Gravity", Min = 0, Max = 1000, Default = 196.2, Increment = 1,
    Callback = function(v) Workspace.Gravity = v end
})
JogadorTab:AddToggle({ Name = "Infinite Jump", Default = false, Callback = function(v) infJump = v end })
UserInputService.JumpRequest:Connect(function()
    if infJump then
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)
JogadorTab:AddButton({
    Name = "Resetar Status (Speed/Jump/Gravity)",
    Callback = function()
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 16 hum.JumpPower = 50 end
        Workspace.Gravity = 196.2
        infJump = false
        StarterGui:SetCore("SendNotification", { Title = "Reset", Text = "Status padrão.", Duration = 3 })
    end
})

JogadorTab:AddSection({ "Fogo (casa com churrasqueira)" })
JogadorTab:AddButton({
    Name = "Ativar Fogo",
    Callback = function()
        local hrp = (LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart")
        local lots = Workspace:FindFirstChild("001_Lots")
        local house = lots and lots:FindFirstChild(LocalPlayer.Name .. "House")
        local catchFire = house
            and house:FindFirstChild("HousePickedByPlayer")
            and house.HousePickedByPlayer:FindFirstChild("HouseModel")
            and house.HousePickedByPlayer.HouseModel:FindFirstChild("001_BBQ")
            and house.HousePickedByPlayer.HouseModel["001_BBQ"]:FindFirstChild("CatchFire")
        if catchFire and hrp then
            firetouchinterest(hrp, catchFire, 0)
            task.wait()
            firetouchinterest(hrp, catchFire, 1)
        end
    end
})
local loopFire = false
JogadorTab:AddToggle({
    Name = "Loop Fogo", Default = false,
    Callback = function(v)
        loopFire = v
        if not loopFire then return end
        task.spawn(function()
            while loopFire do
                local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                local lots = Workspace:FindFirstChild("001_Lots")
                local house = lots and lots:FindFirstChild(LocalPlayer.Name .. "House")
                local catchFire = house
                    and house:FindFirstChild("HousePickedByPlayer")
                    and house.HousePickedByPlayer:FindFirstChild("HouseModel")
                    and house.HousePickedByPlayer.HouseModel:FindFirstChild("001_BBQ")
                    and house.HousePickedByPlayer.HouseModel["001_BBQ"]:FindFirstChild("CatchFire")
                if catchFire and hrp then
                    firetouchinterest(hrp, catchFire, 0)
                    task.wait()
                    firetouchinterest(hrp, catchFire, 1)
                end
                task.wait(2)
            end
        end)
    end
})

JogadorTab:AddSection({ "Nome e Bio" })
do
    local nameText, bioText = "Solyx", "Solyx Hub"
    local fontStyle, targetEffect = "Normal", "Name & Bio"
    local nameRemote = ReplicatedStorage:FindFirstChild("RE") and ReplicatedStorage.RE:FindFirstChild("1RPNam1eTex1t")
    local function gothic(str)
        local s = ""
        for i = 1, #str do s ..= "҉" .. str:sub(i, i) end
        return s
    end
    local smallCaps = {
        a="ᴀ",b="ʙ",c="ᴄ",d="ᴅ",e="ᴇ",f="ꜰ",g="ɢ",h="ʜ",i="ɪ",j="ᴊ",k="ᴋ",l="ʟ",
        m="ᴍ",n="ɴ",o="ᴏ",p="ᴘ",q="ǫ",r="ʀ",s="s",t="ᴛ",u="ᴜ",v="ᴠ",w="ᴡ",x="x",y="ʏ",z="ᴢ"
    }
    local function styleText(txt)
        if not txt then return "" end
        if fontStyle == "Gótico" then return gothic(txt) end
        if fontStyle == "Small Caps" then
            return (txt:lower():gsub(".", function(c) return smallCaps[c] or c end))
        end
        return txt
    end
    local function apply(name, bio, target)
        if not nameRemote then return end
        local t = tostring(target or ""):lower()
        local doName, doBio = true, true
        if t:find("name") and not t:find("bio") then doBio = false end
        if t:find("bio") and not t:find("name") then doName = false end
        if doName then nameRemote:FireServer("RolePlayName", styleText(name)) end
        if doBio then nameRemote:FireServer("RolePlayBio", styleText(bio)) end
    end
    JogadorTab:AddTextBox({ Name = "Texto - Name", PlaceholderText = "Nome", Callback = function(t) nameText = t end })
    JogadorTab:AddTextBox({ Name = "Texto - Bio", PlaceholderText = "Bio", Callback = function(t) bioText = t end })
    JogadorTab:AddDropdown({
        Name = "Fontes", Options = { "Normal", "Gótico", "Small Caps" }, Default = "Normal",
        Callback = function(v) fontStyle = v end
    })
    JogadorTab:AddDropdown({
        Name = "Alvo dos Efeitos", Options = { "Name", "Bio", "Name & Bio" }, Default = "Name & Bio",
        Callback = function(v) targetEffect = v end
    })
    JogadorTab:AddButton({
        Name = "Aplicar Nome",
        Callback = function()
            if nameRemote and nameText ~= "" then nameRemote:FireServer("RolePlayName", styleText(nameText)) end
        end
    })
    JogadorTab:AddButton({
        Name = "Aplicar Bio",
        Callback = function()
            if nameRemote and bioText ~= "" then nameRemote:FireServer("RolePlayBio", styleText(bioText)) end
        end
    })
    local typeAnim = false
    JogadorTab:AddToggle({
        Name = "Efeito texto padrão (loop)", Default = false,
        Callback = function(on)
            typeAnim = on
            if not on then return end
            task.spawn(function()
                while typeAnim do
                    local ln, lb = #nameText, #bioText
                    for i = 1, math.max(ln, lb) do
                        if not typeAnim then break end
                        apply(string.sub(nameText, 1, math.min(i, ln)), string.sub(bioText, 1, math.min(i, lb)), targetEffect)
                        task.wait(0.25)
                    end
                    task.wait(0.8)
                    if typeAnim then apply("", "", "both") end
                    task.wait(0.3)
                end
            end)
        end
    })
end

--------------------------------------------------------------------
-- 6) JOGADORES (Coquette)
--------------------------------------------------------------------
local JogadoresTab = Window:MakeTab({ "Jogadores", "users" })
JogadoresTab:AddSection({ "Seleção / Teleporte / View" })

do
    local selectedName, viewing, viewConn = "", false, nil
    local function playerNames()
        local t = {}
        for _, p in ipairs(Players:GetPlayers()) do table.insert(t, p.Name) end
        table.sort(t)
        return t
    end
    local dd = JogadoresTab:AddDropdown({
        Name = "Selecionar Jogador", Options = playerNames(), Default = "",
        Callback = function(n) selectedName = n or "" end
    })
    JogadoresTab:AddButton({
        Name = "Atualizar Lista",
        Callback = function() if dd and dd.Set then dd:Set(playerNames()) end end
    })
    JogadoresTab:AddButton({
        Name = "Teleportar para Jogador",
        Callback = function()
            if selectedName == "" then return end
            local plr = Players:FindFirstChild(selectedName)
            if not (plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")) then return end
            local myChar = LocalPlayer.Character
            if not (myChar and myChar:FindFirstChild("HumanoidRootPart")) then return end
            local hrp = myChar.HumanoidRootPart
            for _, d in ipairs(myChar:GetDescendants()) do
                if d:IsA("BasePart") then d.Velocity = Vector3.zero d.RotVelocity = Vector3.zero d.Anchored = true end
            end
            pcall(function() hrp.CFrame = plr.Character.HumanoidRootPart.CFrame * CFrame.new(0, 2, 0) end)
            task.wait(0.5)
            for _, d in ipairs(myChar:GetDescendants()) do
                if d:IsA("BasePart") then d.Anchored = false d.Velocity = Vector3.zero d.RotVelocity = Vector3.zero end
            end
        end
    })
    JogadoresTab:AddToggle({
        Name = "Visualizar Jogador", Default = false,
        Callback = function(on)
            viewing = on
            if not on then
                if viewConn then viewConn:Disconnect() viewConn = nil end
                if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
                    Workspace.CurrentCamera.CameraSubject = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                    Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
                end
                return
            end
            local plr = Players:FindFirstChild(selectedName)
            if not plr or plr == LocalPlayer then return end
            local function setView()
                if viewing and plr.Character and plr.Character:FindFirstChildOfClass("Humanoid") then
                    Workspace.CurrentCamera.CameraSubject = plr.Character:FindFirstChildOfClass("Humanoid")
                end
            end
            setView()
            viewConn = RunService.Heartbeat:Connect(function() pcall(setView) end)
        end
    })
end

JogadoresTab:AddSection({ "ESP" })
do
    local espOn, espColor, espStore = false, "RGB", {}
    local function getColor()
        if espColor == "RGB" then return Color3.fromHSV(tick() % 5 / 5, 1, 1) end
        local map = {
            Preto = Color3.new(0,0,0), Branco = Color3.new(1,1,1), Vermelho = Color3.new(1,0,0),
            Verde = Color3.new(0,1,0), Azul = Color3.fromRGB(0,170,255), Amarelo = Color3.new(1,1,0),
            Rosa = Color3.fromRGB(255,105,180), Roxo = Color3.fromRGB(128,0,128)
        }
        return map[espColor] or Color3.new(1,1,1)
    end
    local function makeESP(plr, char)
        if plr == LocalPlayer then return end
        local head = char:WaitForChild("Head", 10)
        if not head then return end
        local old = head:FindFirstChild("ESP_Storage")
        if old then old:Destroy() end
        local bill = Instance.new("BillboardGui")
        bill.Name = "ESP_Storage"
        bill.Parent = head
        bill.Adornee = head
        bill.Size = UDim2.new(0, 200, 0, 50)
        bill.StudsOffset = Vector3.new(0, 3, 0)
        bill.AlwaysOnTop = true
        local label = Instance.new("TextLabel")
        label.Parent = bill
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.TextStrokeTransparency = 0.5
        label.Font = Enum.Font.SourceSansBold
        label.TextSize = 14
        label.Text = plr.Name .. " | " .. plr.AccountAge .. " dias"
        label.TextColor3 = getColor()
        local conn
        conn = RunService.Heartbeat:Connect(function()
            if espOn and label:IsDescendantOf(game) then label.TextColor3 = getColor()
            else conn:Disconnect() end
        end)
    end
    local function hookPlayer(plr)
        if espStore[plr] then return end
        espStore[plr] = {}
        table.insert(espStore[plr], plr.CharacterAdded:Connect(function(char)
            if espOn then task.wait(0.5) makeESP(plr, char) end
        end))
        if plr.Character then task.spawn(makeESP, plr, plr.Character) end
    end
    JogadoresTab:AddDropdown({
        Name = "Cor do ESP", Default = "RGB",
        Options = { "RGB", "Branco", "Preto", "Vermelho", "Verde", "Azul", "Amarelo", "Rosa", "Roxo" },
        Callback = function(v) espColor = v end
    })
    JogadoresTab:AddToggle({
        Name = "ESP", Default = false,
        Callback = function(on)
            espOn = on
            if on then
                for _, plr in ipairs(Players:GetPlayers()) do hookPlayer(plr) end
                espStore.System = Players.PlayerAdded:Connect(hookPlayer)
            else
                if espStore.System then espStore.System:Disconnect() end
                for k, v in pairs(espStore) do
                    if type(v) == "table" then for _, c in ipairs(v) do c:Disconnect() end end
                    if k ~= "System" and k.Character then
                        local head = k.Character:FindFirstChild("Head")
                        local gui = head and head:FindFirstChild("ESP_Storage")
                        if gui then gui:Destroy() end
                    end
                end
                espStore = {}
            end
        end
    })
end

JogadoresTab:AddSection({ "Head Sit" })
do
    local headSitName, headSitConn = nil, nil
    local function findPartial(name)
        local low = name:lower()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Name:lower():sub(1, #low) == low then return p end
        end
        return nil
    end
    local function stopHeadSit()
        if headSitConn then headSitConn:Disconnect() headSitConn = nil end
        local char = LocalPlayer.Character
        if char then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hrp then hrp.AssemblyLinearVelocity = Vector3.zero hrp.AssemblyAngularVelocity = Vector3.zero end
            if hum then hum.Sit = false end
        end
    end
    JogadoresTab:AddTextBox({
        Name = "Head Sit - nome parcial", PlaceholderText = "nome",
        Callback = function(t)
            local p = findPartial(t)
            if p then
                headSitName = p.Name
                StarterGui:SetCore("SendNotification", { Title = "Alvo", Text = "Jogador: " .. headSitName, Duration = 3 })
            else headSitName = nil end
        end
    })
    JogadoresTab:AddToggle({
        Name = "Head Sit", Default = false,
        Callback = function(on)
            if not on then stopHeadSit() return end
            if not headSitName then
                StarterGui:SetCore("SendNotification", { Title = "Erro", Text = "Nenhum jogador.", Duration = 3 })
                return
            end
            local plr = Players:FindFirstChild(headSitName)
            if not plr or plr == LocalPlayer then return end
            local char = LocalPlayer.Character
            if not char or not plr.Character then return end
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local head = plr.Character:FindFirstChild("Head")
            local hum = char:FindFirstChildOfClass("Humanoid")
            if not hrp or not head or not hum then return end
            hum.Sit = true
            headSitConn = RunService.Heartbeat:Connect(function()
                if char and plr.Character and head then
                    hrp.CFrame = head.CFrame * CFrame.new(0, head.Size.Y / 2 + 1.2, 0)
                    hrp.AssemblyLinearVelocity = Vector3.zero
                else stopHeadSit() end
            end)
        end
    })
end

JogadoresTab:AddSection({ "Trocar nome das placas" })
do
    local signText, signTarget = "", nil
    local function setSigns(all, text)
        if all then
            for _, p in ipairs(Players:GetPlayers()) do
                if p.Character and p.Character:FindFirstChild("Sign") then
                    pcall(function() p.Character.Sign.ToolSound:FireServer("Sign", "SignWords", text) end)
                end
            end
        elseif signTarget and signTarget.Character and signTarget.Character:FindFirstChild("Sign") then
            pcall(function() signTarget.Character.Sign.ToolSound:FireServer("Sign", "SignWords", text) end)
        end
    end
    local function names()
        local t = {}
        for _, p in ipairs(Players:GetPlayers()) do table.insert(t, p.Name) end
        return t
    end
    local signDD = JogadoresTab:AddDropdown({
        Name = "Selecionar Jogador (placa)", Options = names(), Default = "",
        Callback = function(n) signTarget = (n and n ~= "") and Players:FindFirstChild(n) or nil end
    })
    JogadoresTab:AddButton({ Name = "Atualizar lista placas", Callback = function() if signDD and signDD.Set then signDD:Set(names()) end end })
    JogadoresTab:AddTextBox({ Name = "Texto da placa", PlaceholderText = "Texto", Callback = function(t) signText = t end })
    JogadoresTab:AddButton({ Name = "Placa troca all", Callback = function() setSigns(true, signText) end })
    JogadoresTab:AddButton({ Name = "Placa troca selecionado", Callback = function() setSigns(false, signText) end })
end

--------------------------------------------------------------------
-- 7) EXTRA (Coquette)
--------------------------------------------------------------------
local ExtraTab = Window:MakeTab({ "Extra", "wand" })
ExtraTab:AddSection({ "Drone" })
ExtraTab:AddButton({
    Name = "Drone",
    Callback = function()
        local ok, model = pcall(function() return game:GetObjects("rbxassetid://14449476807")[1] end)
        if not ok or not model then warn("Falha drone") return end
        local hrp = (LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart")
        local primary
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("BasePart") then
                primary = primary or d
                if d.Name == "HumanoidRootPart" or d.Name == "PrimaryPart" then primary = d break end
            end
        end
        if primary then
            model.PrimaryPart = primary
            model.Parent = Workspace
            model:SetPrimaryPartCFrame(hrp.CFrame + hrp.CFrame.LookVector * 8)
        end
    end
})

--------------------------------------------------------------------
-- 8) AVATAR (Coquette)
--------------------------------------------------------------------
local AvatarTab = Window:MakeTab({ "Avatar", "shirt" })
AvatarTab:AddSection({ "Avatar" })
AvatarTab:AddButton({
    Name = "Change Body Color (Cyclic)",
    Callback = function()
        local colors = {
            "Hot pink","Really red","Carnation pink","Cocoa","New Yeller","Lime green",
            "Earth green","Really blue","Toothpaste","Magenta","Institutional white",
            "Smoky grey","Really black","Dirt brown"
        }
        getgenv()._SolyxBodyColorIdx = (getgenv()._SolyxBodyColorIdx or 0) % #colors + 1
        pcall(function()
            ReplicatedStorage.Remotes.ChangeBodyColor:FireServer(colors[getgenv()._SolyxBodyColorIdx])
        end)
    end
})

--------------------------------------------------------------------
-- 9) HOUSE (Coquette)
--------------------------------------------------------------------
local HouseTab = Window:MakeTab({ "House", "Home" })
HouseTab:AddSection({ "Casa" })
HouseTab:AddButton({
    Name = "Ativar Fogo BBQ",
    Callback = function()
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local lots = Workspace:FindFirstChild("001_Lots")
        local house = lots and lots:FindFirstChild(LocalPlayer.Name .. "House")
        local catchFire = house
            and house:FindFirstChild("HousePickedByPlayer")
            and house.HousePickedByPlayer:FindFirstChild("HouseModel")
            and house.HousePickedByPlayer.HouseModel:FindFirstChild("001_BBQ")
            and house.HousePickedByPlayer.HouseModel["001_BBQ"]:FindFirstChild("CatchFire")
        if catchFire and hrp then
            firetouchinterest(hrp, catchFire, 0)
            task.wait()
            firetouchinterest(hrp, catchFire, 1)
        end
    end
})

--------------------------------------------------------------------
-- 10) CAR (Coquette)
--------------------------------------------------------------------
local CarTab = Window:MakeTab({ "Car", "Car" })
CarTab:AddSection({ "Veículos" })
CarTab:AddButton({
    Name = "Delete All Vehicles",
    Callback = function()
        pcall(function() ReplicatedStorage.RE["1Ca1r"]:FireServer("DeleteAllVehicles") end)
    end
})

--------------------------------------------------------------------
-- 11) TOOLS (Coquette)
--------------------------------------------------------------------
local ToolsTab = Window:MakeTab({ "Tools", "tool" })
ToolsTab:AddSection({ "Itens" })
do
    local RE = ReplicatedStorage:FindFirstChild("RE")
    local ToolEvent = RE and RE:FindFirstChild("1Playe1rTrigge1rEven1t")
    local ToolRemote = RE and RE:FindFirstChild("1Too1l")
    local tools = {
        { Title = "Planador", Tool = "Glider" },
        { Title = "Canhão", Tool = "Cannon" },
        { Title = "Bola de Basquete Dourada", Tool = "GoldenBasketball" },
        { Title = "Balão de Água", Tool = "Water Balloon", Type = "Function" },
        { Title = "Lançador de Ovo", Tool = "EggLauncher" },
        { Title = "Cristal Verde", Tool = "UraniumRod" },
        { Title = "Serra Elétrica", Tool = "Chainsaw" },
        { Title = "Ski", Tool = "Skis" },
        { Title = "Money Gun", Tool = "MoneyGun" },
        { Title = "Snowboard", Tool = "Snowboard" },
    }
    for _, tool in ipairs(tools) do
        ToolsTab:AddButton({
            Name = tool.Title,
            Callback = function()
                if tool.Type == "Function" and ToolRemote then
                    ToolRemote:InvokeServer("PickingTools", tool.Tool)
                elseif ToolEvent then
                    ToolEvent:FireServer("AcceptedToolToServer", tool.Tool, LocalPlayer)
                end
            end
        })
    end
end

--------------------------------------------------------------------
-- 12) SPAM (Coquette)
--------------------------------------------------------------------
local SpamTab = Window:MakeTab({ "Spam", "repeat" })
SpamTab:AddSection({ "Chat Spam" })
do
    local textSave, spamOn, spamDelay = "", false, 1
    local function sendchat(msg)
        if not msg or msg == "" then return end
        local tcs = game:GetService("TextChatService")
        local chat = tcs.ChatInputBarConfiguration and tcs.ChatInputBarConfiguration.TargetTextChannel
        if tcs.ChatVersion == Enum.ChatVersion.LegacyChatService then
            pcall(function()
                ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents").SayMessageRequest:FireServer(msg, "All")
            end)
        elseif chat then
            pcall(function() chat:SendAsync(msg) end)
        end
    end
    SpamTab:AddTextBox({ Name = "Texto", PlaceholderText = "mensagem", Callback = function(t) textSave = t end })
    SpamTab:AddSlider({
        Name = "Delay Spam", Min = 0.4, Max = 10, Default = 1, Increment = 0.1,
        Callback = function(v) spamDelay = v end
    })
    SpamTab:AddToggle({
        Name = "Spam Chat", Default = false,
        Callback = function(on)
            spamOn = on
            while spamOn do
                sendchat(textSave)
                task.wait(spamDelay)
            end
        end
    })
    SpamTab:AddButton({ Name = "Enviar 1x", Callback = function() sendchat(textSave) end })
end

--------------------------------------------------------------------
-- 13) RGB (Coquette)
--------------------------------------------------------------------
local RGBTab = Window:MakeTab({ "RGB", "brush" })
RGBTab:AddSection({ "RGB" })
RGBTab:AddParagraph({ "Info", "Use Prop RGB na aba Prop para colorir props." })

--------------------------------------------------------------------
-- 14) MUSIC ALL / MUSIC (Coquette)
--------------------------------------------------------------------
local MusicAllTab = Window:MakeTab({ "Music All", "music2" })
MusicAllTab:AddSection({ "Music All" })
MusicAllTab:AddButton({
    Name = "Youtube Music Player",
    Callback = function()
        loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-Youtube-Music-Player-Without-Key-231639"))()
    end
})

local MusicTab = Window:MakeTab({ "Music", "music" })
MusicTab:AddSection({ "Music" })
MusicTab:AddButton({
    Name = "Youtube Music Player",
    Callback = function()
        loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-Youtube-Music-Player-Without-Key-231639"))()
    end
})

--------------------------------------------------------------------
-- 15) TROLL PLAYERS (Solyx + Coquette Troll)
--------------------------------------------------------------------
local TrollTab = Window:MakeTab({ "Troll Players", "skull" })

TrollTab:AddSection({ "Skybox / Map" })
TrollTab:AddButton({
    Name = "Skybox by Bazuka",
    Callback = function()
        loadstring(game:HttpGet("https://api.rubis.app/v2/scrap/qZkSict1retkqFIr/raw"))()
    end
})

TrollTab:AddSection({ "Black Hole / Bring" })
TrollTab:AddButton({
    Name = "Black Hole",
    Description = "Puxa partes",
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/Bac0nHck/Scripts/main/BringFlingPlayers"))()
    end
})

TrollTab:AddSection({ "SitFling" })
do
    local walkflinging = false
    TrollTab:AddToggle({
        Name = "SitFling", Default = false,
        Callback = function(on)
            walkflinging = on
            if not on then return end
            task.spawn(function()
                local n = 0.1
                while walkflinging do
                    RunService.Heartbeat:Wait()
                    local char = LocalPlayer.Character
                    local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
                    if char and root then
                        for _, d in ipairs(char:GetDescendants()) do
                            if d:IsA("BasePart") then d.CanCollide = false end
                        end
                        local vel = root.Velocity
                        pcall(function() root.Velocity = vel * 10000 + Vector3.new(0, 10000, 0) end)
                        RunService.RenderStepped:Wait()
                        if root and root.Parent then pcall(function() root.Velocity = vel end) end
                        RunService.Stepped:Wait()
                        if root and root.Parent then
                            pcall(function() root.Velocity = vel + Vector3.new(0, n, 0) end)
                            n *= -1
                        end
                    end
                end
            end)
        end
    })
end

TrollTab:AddSection({ "Bombas" })
do
    local bombQty, clickDelay, explodeDelay = 15, 0.05, 0.5
    local grabbing, exploding, savedCF = false, false, nil
    local function countBombs(plr)
        local n = 0
        for _, c in ipairs(plr.Backpack:GetChildren()) do if c.Name == "Bomb" then n += 1 end end
        if plr.Character then
            for _, c in ipairs(plr.Character:GetChildren()) do if c.Name == "Bomb" then n += 1 end end
        end
        return n
    end
    TrollTab:AddTextBox({
        Name = "Quantidade de Bombas", PlaceholderText = "15",
        Callback = function(t) local n = tonumber(t) if n then bombQty = n end end
    })
    TrollTab:AddToggle({
        Name = "Pegar Bombas", Default = false,
        Callback = function(on)
            grabbing = on
            if not on then
                if savedCF and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    LocalPlayer.Character.HumanoidRootPart.CFrame = savedCF
                end
                return
            end
            task.spawn(function()
                local hrp = (LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart")
                local bomb = Workspace:FindFirstChild("WorkspaceCom")
                    and Workspace.WorkspaceCom:FindFirstChild("001_CriminalWeapons")
                    and Workspace.WorkspaceCom["001_CriminalWeapons"]:FindFirstChild("GiveTools")
                    and Workspace.WorkspaceCom["001_CriminalWeapons"].GiveTools:FindFirstChild("Bomb")
                if not bomb then warn("Bomb não encontrado") return end
                local cd = bomb:FindFirstChildOfClass("ClickDetector")
                savedCF = hrp.CFrame
                hrp.CFrame = bomb.CFrame + Vector3.new(0, 3, 0)
                if cd then
                    while countBombs(LocalPlayer) < bombQty and grabbing do
                        fireclickdetector(cd, 0)
                        task.wait(clickDelay)
                    end
                end
                if grabbing then hrp.CFrame = savedCF end
            end)
        end
    })
    TrollTab:AddToggle({
        Name = "Explodir Bombas", Default = false,
        Callback = function(on)
            exploding = on
            if not on then return end
            task.spawn(function()
                while exploding do
                    local remote = ReplicatedStorage:FindFirstChild("RE") and ReplicatedStorage.RE:FindFirstChild("1Blo1wBomb1sServe1r")
                    local list = {}
                    for _, c in ipairs(LocalPlayer.Backpack:GetChildren()) do if c.Name == "Bomb" then table.insert(list, c) end end
                    local char = LocalPlayer.Character
                    if char then for _, c in ipairs(char:GetChildren()) do if c.Name == "Bomb" then table.insert(list, c) end end end
                    for _, b in ipairs(list) do
                        b.Parent = char or LocalPlayer.Character
                        task.spawn(function() task.wait() b:Activate() end)
                    end
                    task.wait(explodeDelay)
                    if remote then remote:FireServer("Bomb" .. LocalPlayer.Name) end
                end
            end)
        end
    })
end

TrollTab:AddSection({ "Ações ALL" })
TrollTab:AddButton({
    Name = "Parar ações ALL / Delete Vehicles",
    Callback = function()
        getgenv().CoquetteKillBusAllActive = false
        getgenv().CoquetteBoatAllActive = false
        pcall(function() ReplicatedStorage.RE["1Ca1r"]:FireServer("DeleteAllVehicles") end)
    end
})

--------------------------------------------------------------------
-- 16) PROTECTION (Coquette)
--------------------------------------------------------------------
local ProtTab = Window:MakeTab({ "Protection", "shield" })
ProtTab:AddSection({ "Proteções" })

do
    local noclipOn, noclipConn = false, nil
    ProtTab:AddToggle({
        Name = "Noclip", Default = false,
        Callback = function(on)
            noclipOn = on
            if on then
                noclipConn = RunService.Stepped:Connect(function()
                    local char = LocalPlayer.Character
                    if not char then return end
                    for _, d in ipairs(char:GetDescendants()) do
                        if d:IsA("BasePart") then d.CanCollide = false end
                    end
                end)
            else
                if noclipConn then noclipConn:Disconnect() noclipConn = nil end
            end
        end
    })
end

local voidProt = true
RunService.Heartbeat:Connect(function()
    if voidProt then Workspace.FallenPartsDestroyHeight = 0 / 0 end
end)
ProtTab:AddToggle({
    Name = "Void Protection", Default = true,
    Callback = function(v)
        voidProt = v
        if not v then Workspace.FallenPartsDestroyHeight = -500 end
    end
})

do
    local antiSit, sitConn = false, nil
    ProtTab:AddToggle({
        Name = "Anti-Sit", Default = false,
        Callback = function(on)
            antiSit = on
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if on then
                if hum then
                    hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
                    sitConn = hum.Seated:Connect(function(active)
                        if antiSit and active then hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
                    end)
                end
            else
                if sitConn then sitConn:Disconnect() sitConn = nil end
                if hum then hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true) end
            end
        end
    })
end

do
    local antiCanoe, antiBall = false, false
    task.spawn(function()
        while true do
            local wc = Workspace:FindFirstChild("WorkspaceCom")
            if wc then
                if antiCanoe then
                    local folder = wc:FindFirstChild("001_CanoeStorage")
                    if folder then
                        for _, canoe in ipairs(folder:GetChildren()) do
                            local owner = canoe:FindFirstChild("Owner")
                            if not owner or owner.Value ~= LocalPlayer then canoe:Destroy() end
                        end
                    end
                end
                if antiBall then
                    local balls = wc:FindFirstChild("001_SoccerBalls")
                    if balls then for _, b in ipairs(balls:GetChildren()) do b:Destroy() end end
                end
            end
            task.wait(0.25)
        end
    end)
    ProtTab:AddToggle({ Name = "Anti Canoe Fling", Default = false, Callback = function(v) antiCanoe = v end })
    ProtTab:AddToggle({ Name = "Anti Ball Fling", Default = false, Callback = function(v) antiBall = v end })
end

ProtTab:AddToggle({
    Name = "Anti-Banana", Default = false,
    Callback = function(on)
        if not on then return end
        for _, d in ipairs(Workspace:GetDescendants()) do
            if string.sub(d.Name, 1, 11) == "BananaPeel_" then
                local touch = d:FindFirstChild("Touch")
                if touch then
                    touch.CanTouch = false
                    local ti = touch:FindFirstChild("TouchInterest")
                    if ti then ti:Destroy() end
                end
            end
        end
    end
})

--------------------------------------------------------------------
-- 17) SCRIPTS (Coquette)
--------------------------------------------------------------------
local ScriptsTab = Window:MakeTab({ "Scripts", "scroll" })
ScriptsTab:AddSection({ "Fly / Utils" })
ScriptsTab:AddButton({
    Name = "Fly GUI",
    Callback = function()
        loadstring(game:HttpGet("https://rawscripts.net/raw/Universal-Script-Fly-gui-v3-30439"))()
    end
})
ScriptsTab:AddButton({
    Name = "Shiftlock",
    Callback = function()
        loadstring(game:HttpGet("https://github.com/ltseverydayyou/uuuuuuu/blob/main/shiftlock?raw=true"))()
    end
})
ScriptsTab:AddButton({
    Name = "Telecinese",
    Callback = function()
        loadstring(game:HttpGetAsync("https://raw.githubusercontent.com/randomstring0/Qwerty/refs/heads/main/qwerty11.lua"))()
    end
})
ScriptsTab:AddButton({
    Name = "Ferramenta de teletransporte",
    Callback = function()
        local mouse = LocalPlayer:GetMouse()
        local tool = Instance.new("Tool")
        tool.RequiresHandle = false
        tool.Name = "TP Tool"
        tool.Activated:Connect(function()
            local hit = mouse.Hit + Vector3.new(0, 2.5, 0)
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(hit.X, hit.Y, hit.Z)
            end
        end)
        tool.Parent = LocalPlayer.Backpack
    end
})

ScriptsTab:AddSection({ "Emotes" })
ScriptsTab:AddButton({
    Name = "emotes gratis 1",
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/7yd7/Hub/refs/heads/Branch/GUIS/Emotes.lua"))()
    end
})
ScriptsTab:AddButton({
    Name = "emotes gratis Gaze",
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/Gazer-Ha/Gaze-stuff/refs/heads/main/Gaze%20emote"))()
    end
})

ScriptsTab:AddSection({ "Outros Coquette" })
ScriptsTab:AddButton({
    Name = "Shaders",
    Callback = function()
        loadstring(game:HttpGet("https://rawscripts.net/raw/Universal-Script-HDR-GRAPHICS-29409"))()
    end
})
ScriptsTab:AddButton({
    Name = "Shaders V2 Brookhaven",
    Callback = function()
        loadstring(game:HttpGet("https://rawscripts.net/raw/Brookhaven-RP-BrookHaven-UltraFX-44718"))()
    end
})
ScriptsTab:AddButton({
    Name = "Buraco Negro",
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/Bac0nHck/Scripts/main/BringFlingPlayers"))()
    end
})
ScriptsTab:AddButton({
    Name = "FE Novo Sus",
    Callback = function()
        loadstring(game:HttpGet("https://pastebin.com/raw/FWwdST5Y"))()
    end
})
ScriptsTab:AddButton({
    Name = "Reverso",
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/0Ben1/fe./main/L"))()
    end
})

--------------------------------------------------------------------
-- 18) TELEPORTES (Coquette)
--------------------------------------------------------------------
local TpTab = Window:MakeTab({ "Teleportes", "map-pin" })
do
    local places = {
        Morro = Vector3.new(-348.64, 65.94, -458.08),
        ["Praça"] = Vector3.new(-26.17, 3.48, -0.93),
        Banco = Vector3.new(1.99, 3.32, 236.65),
        Hospital = Vector3.new(-303.2, 3.4, 13.74),
        Prefeitura = Vector3.new(-354.65, 7.32, -102.16),
        Fazenda = Vector3.new(-766.41, 2.92, -61.1),
        Mercado = Vector3.new(16.31, 3.32, -107.07),
        Shopping = Vector3.new(151.05, 3.52, -190.64),
        Aeroporto = Vector3.new(290.23, 4.32, 42.57),
        Hotel = Vector3.new(159.1, 3.32, 164.97),
        ["Beira-mar 1"] = Vector3.new(55.69, 2.94, -1403.6),
        ["Beira-mar 2"] = Vector3.new(42.39, 2.94, 1336.14),
    }
    local selected = "Praça"
    TpTab:AddDropdown({
        Name = "Locais de Brookhaven", Default = selected,
        Options = { "Morro","Praça","Banco","Hospital","Prefeitura","Fazenda","Mercado","Shopping","Aeroporto","Hotel","Beira-mar 1","Beira-mar 2" },
        Callback = function(v) selected = v end
    })
    TpTab:AddButton({
        Name = "Teleportar",
        Callback = function()
            local pos = places[selected]
            local char = LocalPlayer.Character
            if pos and char and char:FindFirstChild("HumanoidRootPart") then
                char.HumanoidRootPart.CFrame = CFrame.new(pos + Vector3.new(0, 5, 0))
            end
        end
    })
end

print("[Solyx Hub Merged] OK — só Informations, Prop, Maps, Troll Players + abas Coquette. Sem Gamepass/Horror.")
