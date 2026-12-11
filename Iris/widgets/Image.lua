local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService        = game:GetService("RunService")

local Types = require(script.Parent.Parent.Types)
local Utils = require(ReplicatedStorage.Utils)


return function(Iris: Types.Internal, widgets: Types.WidgetUtility)
    local abstractImage = {
        hasState = false,
        hasChildren = false,
        Args = {
            ["Image"] = 1,
            ["Size"] = 2,
            ["Rect"] = 3,
            ["ScaleType"] = 4,
            ["ResampleMode"] = 5,
            ["TileSize"] = 6,
            ["SliceCenter"] = 7,
            ["SliceScale"] = 8,
            ["LoadAssetInfo"] = 9,
        },
        Discard = function(thisWidget: Types.Image)
            thisWidget.Instance:Destroy()
        end,
    } :: Types.WidgetClass

    --stylua: ignore
    Iris.WidgetConstructor("Image", widgets.extend(abstractImage, {
        Events = {
            ["hovered"] = widgets.EVENTS.hover(function(thisWidget: Types.Widget)
                return thisWidget.Instance
            end),
        },
        Generate = function(thisWidget: Types.Image)
            local Image = Instance.new("ImageLabel")
            Image.Name = "Iris_Image"
            Image.BackgroundTransparency = 1
            Image.BorderSizePixel = 0
            Image.ImageColor3 = Iris._config.ImageColor
            Image.ImageTransparency = Iris._config.ImageTransparency
            -- Image.LayoutOrder = thisWidget.ZIndex
            -- Iris теперь глобально пересчитывает это по порядку отрисовки

            widgets.applyFrameStyle(Image, true)

            return Image
        end,
        Update = function(thisWidget: Types.Image)
            local Image = thisWidget.Instance :: ImageLabel

            Image.Image = thisWidget.arguments.Image or widgets.ICONS.UNKNOWN_TEXTURE
            Image.Size = thisWidget.arguments.Size
            if thisWidget.arguments.ScaleType then
                Image.ScaleType = thisWidget.arguments.ScaleType
                if thisWidget.arguments.ScaleType == Enum.ScaleType.Tile and thisWidget.arguments.TileSize then
                    Image.TileSize = thisWidget.arguments.TileSize
                elseif thisWidget.arguments.ScaleType == Enum.ScaleType.Slice then
                    if thisWidget.arguments.SliceCenter then
                        Image.SliceCenter = thisWidget.arguments.SliceCenter
                    end
                    if thisWidget.arguments.SliceScale then
                        Image.SliceScale = thisWidget.arguments.SliceScale
                    end
                end
            end

            if thisWidget.arguments.Rect then
                Image.ImageRectOffset = thisWidget.arguments.Rect.Min
                Image.ImageRectSize = Vector2.new(thisWidget.arguments.Rect.Width, thisWidget.arguments.Rect.Height)
            end

            if thisWidget.arguments.ResampleMode then
                Image.ResampleMode = thisWidget.arguments.ResampleMode
            end
        end,
    } :: Types.WidgetClass))

    --stylua: ignore
    Iris.WidgetConstructor("ImageButton", widgets.extend(abstractImage, {
        Events = {
            ["clicked"] = widgets.EVENTS.click(function(thisWidget: Types.Widget)
                return thisWidget.Instance
            end),
            ["rightClicked"] = widgets.EVENTS.rightClick(function(thisWidget: Types.Widget)
                return thisWidget.Instance
            end),
            ["doubleClicked"] = widgets.EVENTS.doubleClick(function(thisWidget: Types.Widget)
                return thisWidget.Instance
            end),
            ["ctrlClicked"] = widgets.EVENTS.ctrlClick(function(thisWidget: Types.Widget)
                return thisWidget.Instance
            end),
            ["hovered"] = widgets.EVENTS.hover(function(thisWidget: Types.Widget)
                return thisWidget.Instance
            end),
        },
        Generate = function(thisWidget: Types.ImageButton)
            local Button = Instance.new("ImageButton")
            Button.Name = "Iris_ImageButton"
            Button.AutomaticSize = Enum.AutomaticSize.XY
            Button.BackgroundColor3 = Iris._config.FrameBgColor
            Button.BackgroundTransparency = Iris._config.FrameBgTransparency
            Button.BorderSizePixel = 0
            Button.Image = ""
            Button.ImageTransparency = 1
            -- Button.LayoutOrder = thisWidget.ZIndex
            -- Iris теперь глобально пересчитывает это по порядку отрисовки
            Button.AutoButtonColor = false

            widgets.applyFrameStyle(Button, true)
            widgets.UIPadding(Button, Vector2.new(Iris._config.ImageBorderSize, Iris._config.ImageBorderSize))

            local Image = Instance.new("ImageLabel")
            Image.Name = "ImageLabel"
            Image.BackgroundTransparency = 1
            Image.BorderSizePixel = 0
            Image.ImageColor3 = Iris._config.ImageColor
            Image.ImageTransparency = Iris._config.ImageTransparency
            Image.Parent = Button

            widgets.applyInteractionHighlights("Background", Button, Button, {
                Color = Iris._config.FrameBgColor,
                Transparency = Iris._config.FrameBgTransparency,
                HoveredColor = Iris._config.FrameBgHoveredColor,
                HoveredTransparency = Iris._config.FrameBgHoveredTransparency,
                ActiveColor = Iris._config.FrameBgActiveColor,
                ActiveTransparency = Iris._config.FrameBgActiveTransparency,
            })

            return Button
        end,
        Update = function(thisWidget: Types.ImageButton)
            local Button = thisWidget.Instance :: TextButton
            local Image: ImageLabel = Button.ImageLabel

            Image.Image = thisWidget.arguments.Image or widgets.ICONS.UNKNOWN_TEXTURE
            Image.Size = thisWidget.arguments.Size
            if thisWidget.arguments.ScaleType then
                Image.ScaleType = thisWidget.arguments.ScaleType
                if thisWidget.arguments.ScaleType == Enum.ScaleType.Tile and thisWidget.arguments.TileSize then
                    Image.TileSize = thisWidget.arguments.TileSize
                elseif thisWidget.arguments.ScaleType == Enum.ScaleType.Slice then
                    if thisWidget.arguments.SliceCenter then
                        Image.SliceCenter = thisWidget.arguments.SliceCenter
                    end
                    if thisWidget.arguments.SliceScale then
                        Image.SliceScale = thisWidget.arguments.SliceScale
                    end
                end
            end

            if thisWidget.arguments.Rect then
                Image.ImageRectOffset = thisWidget.arguments.Rect.Min
                Image.ImageRectSize = Vector2.new(thisWidget.arguments.Rect.Width, thisWidget.arguments.Rect.Height)
            end

            if thisWidget.arguments.ResampleMode then
                Image.ResampleMode = thisWidget.arguments.ResampleMode
            end
        end,
    } :: Types.WidgetClass))

    local function getImageSize(Button: ImageButton)
        local sizeArg: UDim2 = Button.Size
        if sizeArg and sizeArg.X.Scale == 0 and sizeArg.Y.Scale == 0 then
            return math.max(sizeArg.X.Offset, sizeArg.Y.Offset)
        else
            -- Scale-based size - use actual rendered size (may be 0 on first frame)
            local abs = Button.AbsoluteSize
            return math.max(abs.X, abs.Y) > 150
        end
    end
    local function getBadgeRowHeight(Button: ImageButton)
        local size = getImageSize(Button)
        return math.max(10, size / 8)
    end

    local function applyStrikethrough(label: TextLabel, color: Color3)
        local strike = Instance.new("Frame")
        strike.Name = "StrikeLine"
        strike.AnchorPoint = Vector2.new(0, 0.5)
        strike.Position = UDim2.fromScale(0, 0.5)
        strike.Size = UDim2.new(1, 0, 0, 1)
        strike.BackgroundColor3 = color
        strike.BorderSizePixel = 0
        strike.Parent = label
    end

    local function buildBadges(thisWidget: Types.ImageButton)
        local Button = thisWidget.Instance :: ImageButton
        local BadgePill = Button and Button:FindFirstChild("BadgePill") :: Frame
        local badges = thisWidget._badges
        if not BadgePill or not badges then
            return
        end

        for _, child in ipairs(BadgePill:GetChildren()) do
            if child:IsA("GuiObject") then
                child:Destroy()
            end
        end

        if type(badges) ~= "table" or #badges == 0 then
            BadgePill.Visible = false
            return
        end
        BadgePill.Visible = true

        local badgeRowHeight = getBadgeRowHeight(Button)
        BadgePill.Size = UDim2.fromOffset(0, badgeRowHeight)

        for i, badge in ipairs(badges) do
            if badge.image then
                local icon = Instance.new("ImageLabel")
                icon.Name = "BadgeIcon_" .. i
                icon.BackgroundTransparency = 1
                icon.BorderSizePixel = 0
                icon.Image = badge.image or ""
                icon.ImageColor3 = badge.color or Color3.new(1, 1, 1)
                icon.ImageTransparency = badge.transparency or 0
                icon.Size = UDim2.fromOffset(badgeRowHeight, badgeRowHeight)
                icon.LayoutOrder = i
                if badge.rect then
                    icon.ImageRectOffset = badge.rect.Min
                    icon.ImageRectSize = Vector2.new(badge.rect.Width, badge.rect.Height)
                end
                icon.Parent = BadgePill
            else
                local label = Instance.new("TextLabel")
                label.Name = "BadgeText_" .. i
                label.BackgroundTransparency = 1
                label.BorderSizePixel = 0
                label.Font = badge.font or Enum.Font.GothamMedium
                label.Text = badge.text or ""
                label.TextColor3 = badge.color or Color3.new(1, 1, 1)
                label.TextTransparency = badge.transparency or 0
                label.TextSize = badgeRowHeight
                -- Ширина по содержимому, высота - по строке бейджей
                label.AutomaticSize = Enum.AutomaticSize.X
                label.Size = UDim2.new(0, 0, 1, 0)
                label.LayoutOrder = i
                if badge.strikethrough then
                    applyStrikethrough(label, label.TextColor3)
                end
                label.Parent = BadgePill
            end
        end

        local PillPadding = BadgePill:FindFirstChild("PillPadding") :: UIPadding
        if PillPadding then
            local first = badges[1]
            local last  = badges[#badges]
            PillPadding.PaddingLeft  = UDim.new(0, if first["text"] then 3 else 0)
            PillPadding.PaddingRight = UDim.new(0, if  last["text"] then 3 else 0)
        end
    end

    local NonPurchasableAssets = {
        [Enum.AssetType.Audio] = true,

        [Enum.AssetType.LeftArm] = true,
        [Enum.AssetType.RightArm] = true,
        [Enum.AssetType.Torso] = true,
        [Enum.AssetType.LeftLeg] = true,
        [Enum.AssetType.RightLeg] = true,

        [Enum.AssetType.IdleAnimation] = true,
        [Enum.AssetType.WalkAnimation] = true,
        [Enum.AssetType.RunAnimation] = true,
        [Enum.AssetType.JumpAnimation] = true,
        [Enum.AssetType.FallAnimation] = true,
        [Enum.AssetType.ClimbAnimation] = true,
        [Enum.AssetType.SwimAnimation] = true,
        [Enum.AssetType.MoodAnimation] = true,
    }

    local function assetInfoHandler(thisWidget: Types.ImageButton, ok: boolean, info: { [string]: any }, msg: string?)
        local badges = {}
        if ok then
            thisWidget._info = info
            local assetType = info.AssetType and Enum.AssetType:FromName(info.AssetType)
            print("RESULT:", info.Name, info, msg, assetType)
            -- print(debug.traceback())

            if info.Owned then
                table.insert(badges, { image = "rbxassetid://100973128124676" })
            end

            if not info.IsOffSale and info.Price then
                local price  = info.LowestPrice or info.Price
                local base   = info.Price

                table.insert(badges, { image = "rbxasset://textures/ui/common/robux@3x.png" })
                if price ~= base then
                    table.insert(badges, { text = base, strikethrough = true, color = Color3.fromRGB(255, 0, 0) })
                end
                table.insert(badges, { text = price })
            elseif NonPurchasableAssets[assetType] then
                table.insert(badges, { image = "rbxassetid://71273611803297", rect = Rect.new(256, 352, 256+16, 352+16) })  -- Цепь
            end

            if info.IsOffSale and not NonPurchasableAssets[assetType] then
                ok = false
                msg = "not for sale"
            end
        end
        if not ok then
            if msg == "forbidden" then
                table.insert(badges, { image = "rbxassetid://71273611803297", rect = Rect.new(192, 304, 192+16, 304+16) })  -- Красный '!'
            else
                table.insert(badges, { text = msg })
                table.insert(badges, { image = "rbxassetid://71273611803297", rect = Rect.new(128, 304, 128+16, 304+16) })  -- Предупреждение
            end
        end

        thisWidget._badges = badges
        buildBadges(thisWidget)
    end

    -- "layered:123:ff0000|456|789:abc" → { {id=123, tint=Color3(1,0,0)}, {id=456}, {id=789, tint=...} }
    local function parseLayered(spec: string): { { id: number, tint: Color3? } }
        local body = spec:sub(9)
        local result = {}
        for segment in body:gmatch("[^|]+") do
            local idStr, colorHex = segment:match("^(%d+):?(%x*)$")
            if idStr then
                local tint: Color3? = if colorHex and #colorHex > 0 then Color3.fromHex(colorHex) else nil
                table.insert(result, { id = tonumber(idStr), tint = tint })
            end
        end
        return result
    end
    local function ensureLayerCount(container: Frame, n: number): { ImageLabel }
        local layers: { ImageLabel } = {}
        for _, child in container:GetChildren() do
            if child:IsA("ImageLabel") then
                table.insert(layers, child)
            end
        end
        table.sort(layers, function(a, b)
            return (tonumber(a.Name:match("^Layer_(%d+)$") or "0")
                < tonumber(b.Name:match("^Layer_(%d+)$") or "0"))
        end)

        for i = n + 1, #layers do
            layers[i]:Destroy()
            layers[i] = nil
        end

        for i = #layers + 1, n do
            local L = Instance.new("ImageLabel")
            L.Name = "Layer_" .. i
            L.BackgroundTransparency = 1
            L.BorderSizePixel = 0
            L.Size = UDim2.fromScale(1, 1)
            L.ScaleType = Enum.ScaleType.Fit
            L.ZIndex = i
            L.Parent = container
            layers[i] = L
        end
        return layers
    end

    local ASSET_TILE_COLORS = {
        Color               = Color3.fromRGB(0, 0, 0),
        Transparency        = 0.15,
        HoveredColor        = Color3.fromRGB(33, 33, 33),
        HoveredTransparency = 0.05,
        ActiveColor         = Color3.fromRGB(33, 58, 84),
        ActiveTransparency  = 0,
    }

    --stylua: ignore
    Iris.WidgetConstructor("AssetTile", widgets.extend(abstractImage, {
        Events = {
            ["clicked"] = widgets.EVENTS.click(function(thisWidget: Types.Widget)
                return thisWidget.Instance
            end),
            ["rightClicked"] = widgets.EVENTS.rightClick(function(thisWidget: Types.Widget)
                return thisWidget.Instance
            end),
            ["doubleClicked"] = widgets.EVENTS.doubleClick(function(thisWidget: Types.Widget)
                return thisWidget.Instance
            end),
            ["ctrlClicked"] = widgets.EVENTS.ctrlClick(function(thisWidget: Types.Widget)
                return thisWidget.Instance
            end),
            ["hovered"] = widgets.EVENTS.hover(function(thisWidget: Types.Widget)
                return thisWidget.Instance
            end),
        },
        Generate = function(thisWidget: Types.ImageButton)
            local Button = Instance.new("ImageButton")
            Button.Name = "Iris_AssetTile"
            Button.BackgroundColor3       = ASSET_TILE_COLORS.Color
            Button.BackgroundTransparency = ASSET_TILE_COLORS.Transparency
            Button.BorderSizePixel = 0
            Button.Image = ""
            Button.ImageTransparency = 1
            Button.Size = UDim2.fromOffset(100, 100)
            -- Button.LayoutOrder = thisWidget.ZIndex
            -- Iris теперь глобально пересчитывает это по порядку отрисовки
            Button.AutoButtonColor = false
            Button.ScaleType = Enum.ScaleType.Fit

            widgets.applyFrameStyle(Button, true)
            if Iris._config.FrameRounding > 0 then
                widgets.UICorner(Button, Iris._config.FrameRounding)
            end

            local LayerContainer = Instance.new("Frame")
            LayerContainer.Name = "LayerContainer"
            LayerContainer.BackgroundTransparency = 1
            LayerContainer.BorderSizePixel = 0
            LayerContainer.Size = UDim2.fromScale(1, 1)
            LayerContainer.ClipsDescendants = true
            LayerContainer.ZIndex = 0
            LayerContainer.Parent = Button

            -- Заготовка под будущие hover-кнопки (корзина, «надеть», описание).
            -- Пока пустая и невидимая; логика появится в следующих итерациях.
            local HoverOverlay = Instance.new("Frame")
            HoverOverlay.Name = "HoverOverlay"
            HoverOverlay.BackgroundColor3 = Color3.new(0, 0, 0)
            HoverOverlay.BackgroundTransparency = 1
            HoverOverlay.BorderSizePixel = 0
            HoverOverlay.Size = UDim2.fromScale(1, 1)
            HoverOverlay.Visible = false
            HoverOverlay.Parent = Button

            local BadgePill = Instance.new("Frame")
            BadgePill.Name = "BadgePill"
            BadgePill.AnchorPoint = Vector2.new(1, 1)
            BadgePill.Position = UDim2.fromScale(1, 1)
            BadgePill.BackgroundColor3 = Color3.new(1, 1, 1)
            BadgePill.BackgroundTransparency = 0.75
            BadgePill.Size = UDim2.fromOffset(0, getBadgeRowHeight(Button))
            BadgePill.AutomaticSize = Enum.AutomaticSize.X -- растёт по контенту
            BadgePill.BorderSizePixel = 0
            BadgePill.Visible = false
            BadgePill.ZIndex = thisWidget.ZIndex + 1
            BadgePill.Parent = Button

            local PillCorner = Instance.new("UICorner")
            PillCorner.Name = "PillCorner"
            PillCorner.CornerRadius = UDim.new(0, 6)
            PillCorner.Parent = BadgePill

            local PillPadding = Instance.new("UIPadding")
            PillPadding.Name = "PillPadding"
            PillPadding.Parent = BadgePill

            local BadgeLayout = Instance.new("UIListLayout")
            BadgeLayout.FillDirection = Enum.FillDirection.Horizontal
            BadgeLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
            BadgeLayout.VerticalAlignment = Enum.VerticalAlignment.Center
            BadgeLayout.SortOrder = Enum.SortOrder.LayoutOrder
            BadgeLayout.Parent = BadgePill

            widgets.applyInteractionHighlights("Background", Button, Button, ASSET_TILE_COLORS, function()
                return not thisWidget._isLayered
            end)

            thisWidget._badges = {
                { image = "rbxassetid://71273611803297", ["rect"] = Rect.new(176, 480, 176+16, 480+16), }
            }

            return Button
        end,
        Update = function(thisWidget: Types.ImageButton)
            local Button = thisWidget.Instance :: ImageButton
            local container = Button.LayerContainer :: Frame

            Button.Size = thisWidget.arguments.Size or UDim2.fromOffset(150, 150)

            local imgArg = thisWidget.arguments.Image
            local thumbSize = if getImageSize(Button) > 150 then 420 else 150
            local layers: { ImageLabel }
            local infoId: number? = nil
            local isBundle = false
            local isLayered = false

            if type(imgArg) == "number" then
                layers = ensureLayerCount(container, 1)
                layers[1].Image = string.format("rbxthumb://type=Asset&id=%d&w=%d&h=%d", imgArg, thumbSize, thumbSize)
                layers[1].ImageColor3 = Iris._config.ImageColor
                layers[1].ImageTransparency = Iris._config.ImageTransparency
                infoId = imgArg

            elseif type(imgArg) == "string" and imgArg:sub(1, 7) == "bundle:" then
                local bundleId = tonumber(imgArg:sub(8))
                layers = ensureLayerCount(container, 1)
                layers[1].Image = string.format("rbxthumb://type=BundleThumbnail&id=%d&w=%d&h=%d", bundleId, thumbSize, thumbSize)
                layers[1].ImageColor3 = Iris._config.ImageColor
                layers[1].ImageTransparency = Iris._config.ImageTransparency
                infoId = bundleId
                isBundle = true

            elseif type(imgArg) == "string" and imgArg:sub(1, 8) == "layered:" then
                local specs = parseLayered(imgArg)
                layers = ensureLayerCount(container, #specs)
                for i, s in ipairs(specs) do
                    local L = layers[i]
                    L.Image = "rbxassetid://" .. s.id
                    L.ImageColor3 = s.tint or Iris._config.ImageColor
                    L.ImageTransparency = Iris._config.ImageTransparency
                end
                if #specs > 0 then
                    infoId = specs[1].id
                end
                isLayered = true

            else
                layers = ensureLayerCount(container, 1)
                layers[1].Image = widgets.ICONS.UNKNOWN_TEXTURE
                layers[1].ImageColor3 = Iris._config.ImageColor
                layers[1].ImageTransparency = Iris._config.ImageTransparency
            end

            -- Общие свойства для всех активных слоёв
            for _, L in ipairs(layers) do
                if thisWidget.arguments.ScaleType then
                    L.ScaleType = thisWidget.arguments.ScaleType
                end
                if thisWidget.arguments.Rect then
                    L.ImageRectOffset = thisWidget.arguments.Rect.Min
                    L.ImageRectSize = Vector2.new(
                        thisWidget.arguments.Rect.Width,
                        thisWidget.arguments.Rect.Height)
                end
                if thisWidget.arguments.ResampleMode then
                    L.ResampleMode = thisWidget.arguments.ResampleMode
                end
            end

            thisWidget._isLayered = isLayered
            local stroke = Button:FindFirstChildOfClass("UIStroke")
            if isLayered then
                Button.BackgroundTransparency = 1
                if stroke then stroke.Transparency = 1 end
            else
                Button.BackgroundTransparency = ASSET_TILE_COLORS.Transparency
                if stroke then stroke.Transparency = Iris._config.BorderTransparency end
            end

            if thisWidget.arguments.LoadAssetInfo ~= false and infoId then
                if isBundle then
                    Utils.NetAPI.getBundleInfo(infoId, function(ok, info, msg)
                        assetInfoHandler(thisWidget, ok, info, msg)
                    end)
                else
                    Utils.NetAPI.getAssetInfo(infoId, function(ok, info, msg)
                        assetInfoHandler(thisWidget, ok, info, msg)
                    end)
                end
            end

            if thisWidget.arguments.LoadAssetInfo ~= false then
                buildBadges(thisWidget)
            end
        end,
    } :: Types.WidgetClass))

    --stylua: ignore
    Iris.WidgetConstructor("SpectrumImage", widgets.extend(abstractImage, {
        Events = {
            ["hovered"] = widgets.EVENTS.hover(function(thisWidget)
                return thisWidget.Instance
            end),
        },
        Generate = function(thisWidget)
            local Image = Instance.new("ImageLabel")
            Image.Name = "Iris_SpectrumImage"
            Image.BackgroundTransparency = 1
            Image.BorderSizePixel = 0
            Image.ImageColor3 = Iris._config.ImageColor
            Image.ImageTransparency = Iris._config.ImageTransparency
            Image.ScaleType = Enum.ScaleType.Stretch

            widgets.applyFrameStyle(Image, true)

            local spec = Utils.Spectrum.new(0)
            thisWidget._spec = spec
            thisWidget._lastAssetId = 0

            thisWidget._conn = RunService.Heartbeat:Connect(function(td: number)
                local abs = Image.AbsoluteSize
                if abs.X >= 1 and abs.Y >= 1 then
                    local w = math.min(math.round(abs.X), 1024)
                    local h = math.min(math.round(abs.Y), 1024)
                    if w ~= thisWidget._lastAbsW or h ~= thisWidget._lastAbsH then
                        thisWidget._lastAbsW = w
                        thisWidget._lastAbsH = h
                        spec:Resize(w, h)
                        Image.ImageContent = spec:GetImageContent()
                    end
                end
            end)

            return Image
        end,
        Update = function(thisWidget)
            local Image = thisWidget.Instance :: ImageLabel
            local spec = thisWidget._spec

            Image.Size = thisWidget.arguments.Size

            if thisWidget.arguments.ScaleType then
                Image.ScaleType = thisWidget.arguments.ScaleType
            end
            if thisWidget.arguments.ResampleMode then
                Image.ResampleMode = thisWidget.arguments.ResampleMode
            end

            local assetId = thisWidget.arguments.Image
            if type(assetId) == "number" and assetId ~= thisWidget._lastAssetId then
                thisWidget._lastAssetId = assetId
                if assetId > 0 then
                    spec:SetAsset(assetId)
                    spec:Play()
                else
                    spec:Pause()
                end
            end
        end,
        Discard = function(thisWidget)
            if thisWidget._conn then
                thisWidget._conn:Disconnect()
                thisWidget._conn = nil
            end
            if thisWidget._spec then
                thisWidget._spec:Destroy()
                thisWidget._spec = nil
            end
            thisWidget.Instance:Destroy()
        end,
    } :: Types.WidgetClass))
end
