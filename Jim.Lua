
--[[
    JARVIS - ASSISTÊNCIA MILITAR
    Versão 5.1
    Créditos: Molone945 | ZoroKingSword4

    Removido:
    - Canal de anotações
    - Assessoria gramatical

    Mantido:
    - Cronômetro
    - Documentos
    - JiM (minimizar/restaurar)
    - Notificações
    - Interface adaptável
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Evita duplicação da interface
local oldGui = playerGui:FindFirstChild("JarvisMilitary")
if oldGui then
    oldGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "JarvisMilitary"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

-- CORES
local COLORS = {
    Background = Color3.fromRGB(13, 13, 16),
    Panel = Color3.fromRGB(23, 23, 28),
    Sidebar = Color3.fromRGB(18, 18, 22),
    Element = Color3.fromRGB(34, 34, 41),
    White = Color3.fromRGB(245, 245, 245),
    Gray = Color3.fromRGB(160, 160, 170),
    Green = Color3.fromRGB(80, 190, 125),
    Red = Color3.fromRGB(210, 75, 75)
}

-- FUNÇÕES DE INTERFACE
local function create(class, properties, parent)
    local object = Instance.new(class)

    for property, value in pairs(properties) do
        object[property] = value
    end

    object.Parent = parent
    return object
end

local function corner(object, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius or 8)
    }, object)
end

local function label(parent, text, size, position, dimensions, color)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or COLORS.White,
        TextSize = size,
        Font = Enum.Font.Gotham,
        Position = position,
        Size = dimensions,
        TextWrapped = true
    }, parent)
end

local function button(parent, text, position, dimensions)
    local b = create("TextButton", {
        BackgroundColor3 = COLORS.Element,
        Text = text,
        TextColor3 = COLORS.White,
        TextSize = 13,
        Font = Enum.Font.GothamMedium,
        Position = position,
        Size = dimensions,
        AutoButtonColor = true
    }, parent)

    corner(b, 7)
    return b
end

local function textBox(parent, placeholder, position, dimensions)
    local box = create("TextBox", {
        BackgroundColor3 = COLORS.Element,
        Text = "",
        PlaceholderText = placeholder,
        PlaceholderColor3 = COLORS.Gray,
        TextColor3 = COLORS.White,
        TextSize = 13,
        Font = Enum.Font.Gotham,
        Position = position,
        Size = dimensions,
        ClearTextOnFocus = false
    }, parent)

    corner(box, 7)
    return box
end

-- AJUSTE DE TELA
local camera = workspace.CurrentCamera
local scale = create("UIScale", {
    Scale = 1
}, gui)

local function updateScale()
    camera = workspace.CurrentCamera
    if not camera then return end

    local viewport = camera.ViewportSize
    scale.Scale = math.clamp(
        math.min(viewport.X / 650, viewport.Y / 460),
        0.62,
        1
    )
end

updateScale()

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    task.wait()
    updateScale()
end)

if camera then
    camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

-- PAINEL PRINCIPAL
local main = create("Frame", {
    Name = "Main",
    BackgroundColor3 = COLORS.Panel,
    Size = UDim2.fromOffset(570, 390),
    Position = UDim2.new(0.5, -285, 0.5, -195),
    BorderSizePixel = 0
}, gui)

corner(main, 12)

create("UIStroke", {
    Color = Color3.fromRGB(65, 65, 75),
    Thickness = 1
}, main)

-- CABEÇALHO
local header = create("Frame", {
    BackgroundColor3 = COLORS.Background,
    Size = UDim2.new(1, 0, 0, 48),
    BorderSizePixel = 0
}, main)

corner(header, 12)

label(
    header,
    "JARVIS  |  ASSISTÊNCIA MILITAR  5.1",
    14,
    UDim2.fromOffset(15, 0),
    UDim2.new(1, -65, 1, 0)
).TextXAlignment = Enum.TextXAlignment.Left

local closeButton = button(
    header,
    "X",
    UDim2.new(1, -42, 0, 8),
    UDim2.fromOffset(32, 32)
)

-- MENU LATERAL
local sidebar = create("Frame", {
    BackgroundColor3 = COLORS.Sidebar,
    Position = UDim2.fromOffset(0, 48),
    Size = UDim2.new(0, 145, 1, -48),
    BorderSizePixel = 0
}, main)

local content = create("Frame", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(155, 58),
    Size = UDim2.new(1, -165, 1, -68)
}, main)

local menuTitle = label(
    sidebar,
    "MENU PRINCIPAL",
    11,
    UDim2.fromOffset(12, 15),
    UDim2.new(1, -20, 0, 25),
    COLORS.Gray
)

menuTitle.TextXAlignment = Enum.TextXAlignment.Left

local timerMenu = button(
    sidebar,
    "Cronômetro",
    UDim2.fromOffset(9, 52),
    UDim2.new(1, -18, 0, 38)
)

local documentsMenu = button(
    sidebar,
    "Documentos",
    UDim2.fromOffset(9, 98),
    UDim2.new(1, -18, 0, 38)
)

label(
    sidebar,
    "MOLONE945\nZOROKINGSWORD4",
    9,
    UDim2.new(0, 8, 1, -47),
    UDim2.new(1, -16, 0, 38),
    COLORS.Gray
)

-- NOTIFICAÇÕES
local function notify(message)
    local notification = create("TextLabel", {
        BackgroundColor3 = COLORS.Element,
        TextColor3 = COLORS.White,
        Text = message,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        Size = UDim2.fromOffset(230, 42),
        Position = UDim2.new(1, 250, 1, -65),
        BorderSizePixel = 0
    }, gui)

    corner(notification, 8)

    TweenService:Create(
        notification,
        TweenInfo.new(0.3),
        {Position = UDim2.new(1, -245, 1, -65)}
    ):Play()

    task.delay(2.5, function()
        if notification.Parent then
            local tween = TweenService:Create(
                notification,
                TweenInfo.new(0.3),
                {Position = UDim2.new(1, 250, 1, -65)}
            )
            tween:Play()
            tween.Completed:Wait()
            notification:Destroy()
        end
    end)
end

-- PÁGINAS
local currentPage = "Cronômetro"

local function clearContent()
    for _, child in ipairs(content:GetChildren()) do
        child:Destroy()
    end
end

-- CRONÔMETRO
local timerRunning = false
local timerRemaining = 0
local floatingTimer

local function formatTime(seconds)
    local minutes = math.floor(seconds / 60)
    local secs = seconds % 60

    return string.format("%02d:%02d", minutes, secs)
end

local function showTimer()
    clearContent()

    label(
        content,
        "CRONÔMETRO",
        20,
        UDim2.fromOffset(0, 5),
        UDim2.new(1, 0, 0, 35)
    ).TextXAlignment = Enum.TextXAlignment.Left

    label(
        content,
        "Configure o tempo da contagem regressiva.",
        11,
        UDim2.fromOffset(0, 42),
        UDim2.new(1, 0, 0, 22),
        COLORS.Gray
    ).TextXAlignment = Enum.TextXAlignment.Left

    local input = textBox(
        content,
        "Tempo em segundos",
        UDim2.fromOffset(0, 82),
        UDim2.fromOffset(180, 38)
    )

    local display = label(
        content,
        "00:00",
        38,
        UDim2.fromOffset(0, 135),
        UDim2.new(1, 0, 0, 65)
    )

    local start = button(
        content,
        "INICIAR",
        UDim2.fromOffset(0, 220),
        UDim2.fromOffset(105, 38)
    )

    local stop = button(
        content,
        "PARAR",
        UDim2.fromOffset(115, 220),
        UDim2.fromOffset(105, 38)
    )

    local reset = button(
        content,
        "REINICIAR",
        UDim2.fromOffset(230, 220),
        UDim2.fromOffset(105, 38)
    )

    start.BackgroundColor3 = COLORS.Green

    start.MouseButton1Click:Connect(function()
        if timerRunning then return end

        local seconds = tonumber(input.Text)

        if not seconds or seconds <= 0 then
            display.Text = "TEMPO INVÁLIDO"
            return
        end

        timerRemaining = math.floor(seconds)
        timerRunning = true

        while timerRunning and timerRemaining > 0 do
            display.Text = formatTime(timerRemaining)

            if floatingTimer then
                floatingTimer.Text = formatTime(timerRemaining)
            end

            task.wait(1)

            if timerRunning then
                timerRemaining -= 1
            end
        end

        if timerRunning and timerRemaining <= 0 then
            timerRunning = false
            display.Text = "FINALIZADO"

            if floatingTimer then
                floatingTimer.Text = "00:00"
            end

            notify("Cronômetro finalizado!")
        end
    end)

    stop.MouseButton1Click:Connect(function()
        timerRunning = false
    end)

    reset.MouseButton1Click:Connect(function()
        timerRunning = false
        timerRemaining = 0
        display.Text = "00:00"

        if floatingTimer then
            floatingTimer.Text = "00:00"
        end
    end)

    local floatingButton = button(
        content,
        "EXIBIR VISOR FLUTUANTE",
        UDim2.fromOffset(0, 275),
        UDim2.fromOffset(220, 34)
    )

    floatingButton.MouseButton1Click:Connect(function()
        if floatingTimer and floatingTimer.Parent then
            floatingTimer.Parent:Destroy()
            floatingTimer = nil
            floatingButton.Text = "EXIBIR VISOR FLUTUANTE"
            return
        end

        local floatFrame = create("Frame", {
            BackgroundColor3 = COLORS.Background,
            Size = UDim2.fromOffset(155, 55),
            Position = UDim2.new(0.5, -77, 0, 80),
            BorderSizePixel = 0
        }, gui)

        corner(floatFrame, 9)

        floatingTimer = label(
            floatFrame,
            formatTime(timerRemaining),
            22,
            UDim2.fromOffset(0, 0),
            UDim2.new(1, 0, 1, 0)
        )

        floatingButton.Text = "OCULTAR VISOR"
    end)
end

-- DOCUMENTOS
local documents = {}
local documentIndex = 1

local function showDocuments()
    clearContent()

    label(
        content,
        "DOCUMENTOS",
        20,
        UDim2.fromOffset(0, 5),
        UDim2.new(1, 0, 0, 35)
    ).TextXAlignment = Enum.TextXAlignment.Left

    label(
        content,
        "Adicione e organize seus documentos por link.",
        11,
        UDim2.fromOffset(0, 40),
        UDim2.new(1, 0, 0, 22),
        COLORS.Gray
    ).TextXAlignment = Enum.TextXAlignment.Left

    local linkInput = textBox(
        content,
        "Insira o link do documento (HTTPS)",
        UDim2.fromOffset(0, 75),
        UDim2.new(1, 0, 0, 36)
    )

    local tokenInput = textBox(
        content,
        "Código de acesso (opcional)",
        UDim2.fromOffset(0, 120),
        UDim2.new(1, 0, 0, 36)
    )

    local connect = button(
        content,
        "CONECTAR DOCUMENTO",
        UDim2.fromOffset(0, 165),
        UDim2.fromOffset(190, 36)
    )

    connect.BackgroundColor3 = COLORS.Green

    local card = create("Frame", {
        BackgroundColor3 = COLORS.Element,
        Position = UDim2.fromOffset(0, 215),
        Size = UDim2.new(1, 0, 0, 75),
        BorderSizePixel = 0
    }, content)

    corner(card, 8)

    local documentName = label(
        card,
        "Nenhum documento cadastrado",
        12,
        UDim2.fromOffset(10, 5),
        UDim2.new(1, -20, 0, 28)
    )

    documentName.TextXAlignment = Enum.TextXAlignment.Left

    local open = button(
        card,
        "ABRIR DOCUMENTO",
        UDim2.fromOffset(10, 39),
        UDim2.fromOffset(155, 28)
    )

    local previous = button(
        content,
        "<",
        UDim2.fromOffset(0, 305),
        UDim2.fromOffset(40, 30)
    )

    local pageNumber = label(
        content,
        "0 / 0",
        12,
        UDim2.fromOffset(45, 305),
        UDim2.fromOffset(75, 30),
        COLORS.Gray
    )

    local next = button(
        content,
        ">",
        UDim2.fromOffset(125, 305),
        UDim2.fromOffset(40, 30)
    )

    local function refreshDocument()
        local total = #documents

        if total == 0 then
            documentName.Text = "Nenhum documento cadastrado"
            pageNumber.Text = "0 / 0"
            return
        end

        local selected = documents[documentIndex]

        documentName.Text = selected.name
        pageNumber.Text = documentIndex .. " / " .. total
    end

    connect.MouseButton1Click:Connect(function()
        local link = linkInput.Text
        local token = tokenInput.Text

        if not link:match("^https://") then
            notify("Insira um link HTTPS válido.")
            return
        end

        table.insert(documents, {
            name = "Documento " .. (#documents + 1),
            link = link,
            token = token
        })

        documentIndex = #documents
        linkInput.Text = ""
        tokenInput.Text = ""

        refreshDocument()
        notify("Documento adicionado!")
    end)

    previous.MouseButton1Click:Connect(function()
        if #documents == 0 then return end

        documentIndex -= 1

        if documentIndex < 1 then
            documentIndex = #documents
        end

        refreshDocument()
    end)

    next.MouseButton1Click:Connect(function()
        if #documents == 0 then return end

        documentIndex += 1

        if documentIndex > #documents then
            documentIndex = 1
        end

        refreshDocument()
    end)

    open.MouseButton1Click:Connect(function()
        if #documents == 0 then
            notify("Nenhum documento cadastrado.")
            return
        end

        local selected = documents[documentIndex]

        main.Visible = false
        notify("Abrindo documento...")

        local success = pcall(function()
            GuiService:OpenBrowserWindow(selected.link)
        end)

        if not success then
            main.Visible = true
            notify("Não foi possível abrir o navegador.")
        end
    end)

    refreshDocument()
end

-- NAVEGAÇÃO
local function openPage(page)
    currentPage = page

    if page == "Cronômetro" then
        showTimer()
    elseif page == "Documentos" then
        showDocuments()
    end
end

timerMenu.MouseButton1Click:Connect(function()
    openPage("Cronômetro")
end)

documentsMenu.MouseButton1Click:Connect(function()
    openPage("Documentos")
end)

-- BOTÃO JIM: MINIMIZAR E RESTAURAR
local jim = button(
    gui,
    "JiM",
    UDim2.new(0, 15, 0.5, -22),
    UDim2.fromOffset(55, 44)
)

jim.Visible = false
jim.BackgroundColor3 = COLORS.Background
jim.TextSize = 17

closeButton.MouseButton1Click:Connect(function()
    main.Visible = false
    jim.Visible = true
    notify("Bot Zoro: painel minimizado.")
end)

jim.MouseButton1Click:Connect(function()
    main.Visible = true
    jim.Visible = false
    notify("Bot Molo: painel restaurado.")
end)

-- ARRASTAR PAINEL
local dragging = false
local dragStart
local startPosition

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then

        local delta = input.Position - dragStart

        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- INICIALIZAÇÃO
openPage("Cronômetro")
notify("Bot Molo: Jarvis iniciado.")
