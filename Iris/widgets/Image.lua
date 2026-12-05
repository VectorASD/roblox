local ReplicatedStorage = game:GetService("ReplicatedStorage")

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
    } :: Types.WidgetClass)
    )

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
    } :: Types.WidgetClass)
    )

    local function getImageSize(Button: ImageButton)
        local sizeArg: UDim2 = Button.Size
        if sizeArg and sizeArg.X.Scale == 0 and sizeArg.Y.Scale == 0 then
            return math.max(sizeArg.X.Offset, sizeArg.Y.Offset)
        else
            -- Scale-based size — use actual rendered size (may be 0 on first frame)
            local abs = Button.AbsoluteSize
            return math.max(abs.X, abs.Y) > 150
        end
    end
    local function getBadgeRowHeight(Button: ImageButton)
        local size = getImageSize(Button)
        return math.max(10, size / 8)
    end

    local function applyStrikethrough(label: TextLabel, color: Color3)
        --[[ Пробуем нативное свойство (в новых версиях клиента)
        if pcall(function()
            label.TextStrikethrough = true
        end) then
            return
        end
        -- Фолбэк: линия через центр текста]]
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
                -- Ширина по содержимому, высота — по строке бейджей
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
            PillPadding.PaddingRight = UDim.new(0, if last["text"]  then 3 else 0)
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
            local ASSET_TILE_COLORS = {
                Color               = Color3.fromRGB(0, 0, 0),
                Transparency        = 0.15,
                HoveredColor        = Color3.fromRGB(33, 33, 33),
                HoveredTransparency = 0.05,
                ActiveColor         = Color3.fromRGB(33, 58, 84),
                ActiveTransparency  = 0,
            }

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

            local Image = Instance.new("ImageLabel")
            Image.Name = "ImageLabel"
            Image.BackgroundTransparency = 1
            Image.BorderSizePixel = 0
            Image.ImageColor3 = Iris._config.ImageColor
            Image.ImageTransparency = Iris._config.ImageTransparency
            Image.Size = UDim2.fromScale(1, 1)
            Image.ScaleType = Enum.ScaleType.Fit
            Image.Parent = Button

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

            widgets.applyInteractionHighlights("Background", Button, Button, ASSET_TILE_COLORS)

            thisWidget._badges = {
                { image = "rbxassetid://71273611803297", ["rect"] = Rect.new(176, 480, 176+16, 480+16), }
            }

            return Button
        end,
        Update = function(thisWidget: Types.ImageButton)
            local Button = thisWidget.Instance :: ImageButton
            local Image: ImageLabel = Button.ImageLabel

            Button.Size = thisWidget.arguments.Size or UDim2.fromOffset(150, 150)

            local imgArg = thisWidget.arguments.Image
            if type(imgArg) == "number" then
                -- Determine thumb resolution based on Size argument
                local size = getImageSize(Button)
                local thumbSize = if size > 150 then 420 else 150
                Image.Image = string.format("rbxthumb://type=Asset&id=%d&w=%d&h=%d", imgArg, thumbSize, thumbSize)

                if thisWidget.arguments.LoadAssetInfo ~= false then
                    Utils.NetAPI.getAssetInfo(imgArg, function(ok: boolean, info: { [string]: any }, msg: string?)
                        assetInfoHandler(thisWidget, ok, info, msg)
                    end)
                end
            elseif type(imgArg) == "string" and imgArg:sub(1, 7) == "bundle:" then
                local bundleId = tonumber(imgArg:sub(8))

                local size = getImageSize(Button)
                local thumbSize = if size > 150 then 420 else 150
                Image.Image = string.format("rbxthumb://type=BundleThumbnail&id=%d&w=%d&h=%d", bundleId, thumbSize, thumbSize)

                if thisWidget.arguments.LoadAssetInfo ~= false then
                    Utils.NetAPI.getBundleInfo(bundleId, function(ok: boolean, info: { [string]: any }, msg: string?)
                        assetInfoHandler(thisWidget, ok, info, msg)
                    end)
                end
            else
                Image.Image = widgets.ICONS.UNKNOWN_TEXTURE
            end

            if thisWidget.arguments.ScaleType then
                Image.ScaleType = thisWidget.arguments.ScaleType
            end

            if thisWidget.arguments.Rect then
                Image.ImageRectOffset = thisWidget.arguments.Rect.Min
                Image.ImageRectSize = Vector2.new(thisWidget.arguments.Rect.Width, thisWidget.arguments.Rect.Height)
            end

            if thisWidget.arguments.ResampleMode then
                Image.ResampleMode = thisWidget.arguments.ResampleMode
            end

            if thisWidget.arguments.LoadAssetInfo ~= false then
                buildBadges(thisWidget)
            end
        end,
    } :: Types.WidgetClass))
end
