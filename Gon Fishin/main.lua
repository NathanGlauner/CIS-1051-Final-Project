local player = {
    x = 200,
    y = 100,
    width = 50,
    height = 100,
    drawWidth = 100,
    drawHeight = 100,
    speed = 200,
    idleImage = "",
    WalkingImage = "",
    castingImage = "",
    fishingImage = ""}

local fish1 = {
    x = 100,
    y = 50,
    width = 96,
    height = 48,
    imagePath = "RedGill.png",
    QTEsize = 80,
    name = "RedGill",
    value = 5,
    points = 10
}
local fish2 = {
    x = 100,
    y = 50,
    width = 63,
    height = 23,
    imagePath = "Minnow.png",
    QTEsize = 65,
    name = "Minnow",
    value = 10,
    points = 20
}
local fish3 = {
    x = 100,
    y = 50,
    width = 50,
    height = 50,
    imagePath = "Tropical.png",
    QTEsize = 30,
    name = "Tropical Fish",
    value = 25,
    points = 75
}
local fish4 = {
    x = 100,
    y = 50,
    width = 50,
    height = 50,
    imagePath = "Ghostfish.png",
    QTEsize = 20,
    name = "Ghostfish",
    value = 20,
    points = 50
}
local fish5 = {
    x = 100,
    y = 50,
    width = 50,
    height = 50,
    imagePath = "Shark.png",
    QTEsize = 10,
    name = "Shark",
    value = 100,
    points = 250
}
local hookTypes = {
    {name = "Starter Hook",
    width = 10,
    height = 20,
    drawWidth = 20,
    drawHeight = 20,
    speed = 100,
    maxDepth = 200,
    image = "Hook 1.png",
    cost = 0,
    multiplier = 1
},
    {name = "Weighted Hook",
    width = 10,
    height = 20,
    drawWidth = 20,
    drawHeight = 20,
    speed = 150,
    maxDepth = 340,
    image = "Hook 2.png",
    cost = 250,
    multiplier = 1.5
},
    {name = "Deep Sea Hook",
    width = 10,
    height = 20,
    drawWidth = 20,
    drawHeight = 20,
    speed = 250,
    maxDepth = 600,
    image = "Hook 3.png",
    cost = 1000,
    multiplier = 2.5
}
}
local hookIndex = 1
local selectedHook = hookTypes[hookIndex]
local hook = {
    width = selectedHook.width,
    height = selectedHook.height,
    drawWidth = selectedHook.drawWidth,
    drawHeight = selectedHook.drawHeight,
    speed = selectedHook.speed,
    maxDepth = selectedHook.maxDepth,
    image = nil,
    x = 450,
    y = 100,
}

local depthLimit = hookTypes[hookIndex].maxDepth
local fishInWater = {}
local inventory = {}
local fishingActive = false
local quickTimeEvent = { active = false }
local pendingFish
local fishingMinX = 300
local fishingMaxX = 600
local Hitboxes = false
local fishCounts = {
    ["RedGill"] = 0,
    ["Minnow"] = 0,
    ["Tropical Fish"] = 0,
    ["Ghostfish"] = 0,
    ["Shark"] = 0,
}
local money = 0
local storeOpen = false
local totalPoints = 0

local function isfishing()
    for _, fish in ipairs(fishInWater) do
        local touching =
            hook.x < fish.x + fish.width and
            hook.x + hook.width > fish.x and
            hook.y < fish.y + fish.height and
            hook.y + hook.height > fish.y            
        if touching then
            return fish
        end
    end
    return nil
end
local function placeFishSection1()
    local waterTop = 250
    local waterBottom = 350
    local screenHeight = love.graphics.getHeight()
    local screenWidth = love.graphics.getWidth()
    local fishCount = math.random(2, 8)

    for _ = 1, fishCount do
        local fishType = math.random(1, 2) == 1 and fish1 or fish2
        table.insert(fishInWater, {
            x = math.random(0, screenWidth - fishType.width),
            y = math.random(waterTop, waterBottom - fishType.height),
            width = fishType.width,
            height = fishType.height,
            drawWidth = fishType.drawWidth,
            drawHeight = fishType.drawHeight,
            image = fishType.image,
            speed = math.random(30, 100),
            direction = math.random(0, 1) == 0 and -1 or 1,
            QTEsize = fishType.QTEsize,
            name = fishType.name,
            value = fishType.value,
            points = fishType.points
        })
    end
end
local function placeFishSection2()
    local waterTop = 350
    local waterBottom = 500
    local screenHeight = love.graphics.getHeight()
    local screenWidth = love.graphics.getWidth()
    local fishCount = math.random(2, 6)

    for _ = 1, fishCount do
        local fishType = math.random(1, 2) == 1 and fish3 or fish4
        table.insert(fishInWater, {
            x = math.random(0, screenWidth - fishType.width),
            y = math.random(waterTop, waterBottom - fishType.height),
            width = fishType.width,
            height = fishType.height,
            image = fishType.image,
            speed = math.random(30, 100),
            direction = math.random(0, 1) == 0 and -1 or 1,
            QTEsize = fishType.QTEsize,
            name = fishType.name,
            value = fishType.value * 2,
            points = fishType.points
        })
    end
end
local function placeFishSection3()
    local waterTop = 500
    local screenHeight = love.graphics.getHeight()
    local screenWidth = love.graphics.getWidth()
    local fishCount = math.random(1, 2)

    for _ = 1, fishCount do
        local fishType = math.random(1, 2) == 1 and fish5 or fish4
        table.insert(fishInWater, {
            x = math.random(0, screenWidth - fishType.width),
            y = math.random(waterTop, screenHeight - fishType.height),
            width = fishType.width,
            height = fishType.height,
            image = fishType.image,
            speed = math.random(30, 100),
            direction = math.random(0, 1) == 0 and -1 or 1,
            QTEsize = fishType.QTEsize,
            name = fishType.name,
            value = fishType.value * 4,
            points = fishType.points
        })
    end
end

local function squaresOverlap()
    local width = quickTimeEvent.rectWidth
    return quickTimeEvent.leftX < quickTimeEvent.rightX + width and
        quickTimeEvent.leftX + width > quickTimeEvent.rightX
end
local popup = {
    text = "",
    timer = 0,
}

local function finishQuickTimeEvent(caught)
    if caught and pendingFish then
        table.insert(inventory, pendingFish)
        if pendingFish.name then
            fishCounts[pendingFish.name] = (fishCounts[pendingFish.name] or 0) + 1
        end
        for index, fish in ipairs(fishInWater) do
            if fish == pendingFish then
                table.remove(fishInWater, index)
                break
            end
        end
        local hookMulti = (selectedHook and selectedHook.multiplier) or 1
        local earnedPoints = (pendingFish.points or 0) * selectedHook.multiplier
        totalPoints = totalPoints + earnedPoints
        popup.text = "Caught a " .. (pendingFish.name or "fish") .. "!"
        popup.timer = 2
    else
        popup.text = "The " .. pendingFish.name .. " got away!"
        popup.timer = 2
    end
    
    pendingFish = nil
    quickTimeEvent.active = false
    fishingActive = false
    fishInWater = {}
end

local function startQuickTimeEvent(fish)
    local width = fish.QTEsize or 50
    local height = 50
    quickTimeEvent.leftMultiplier = math.random(50, 150) / 100
    quickTimeEvent.rightMultiplier = math.random(50, 150) / 100
    pendingFish = fish
    quickTimeEvent.active = true
    quickTimeEvent.rectWidth = width
    quickTimeEvent.rectHeight = height
    quickTimeEvent.leftX = 60
    quickTimeEvent.rightX = love.graphics.getWidth() - 60 - width
    quickTimeEvent.y = love.graphics.getHeight() / 2 - height / 2
    quickTimeEvent.speed = 150
    quickTimeEvent.overlapSeen = false
end

local function loadFishImage(fishType)
    fishType.image = love.graphics.newImage(fishType.imagePath)
    fishType.width = fishType.image:getWidth()
    fishType.height = fishType.image:getHeight()
end

local function sellFish()
    local total = 0
    for i = #inventory, 1, -1 do
        local fish = inventory[i]
        total = total + (fish.value or 0)
        if fish.name and fishCounts[fish.name] then
            fishCounts[fish.name] = math.max(0, fishCounts[fish.name] -1)
        end
        table.remove(inventory, i)
    end
    money = money + total
    return total
end

local function equipHook(index)
    local hooktype = hookTypes[index]
    if not hooktype then return end
    hookIndex = index
    selectedHook = hooktype
    hook.width = hooktype.width
    hook.height = hooktype.height
    hook.drawWidth = hooktype.drawWidth
    hook.drawHeight = hooktype.drawHeight
    hook.speed = hooktype.speed
    hook.maxDepth = hooktype.maxDepth
    hook.image = love.graphics.newImage(hooktype.image)
end

local function buyHook(index)
    local hooktype = hookTypes[index]
    if not hooktype then 
        return 
    end
    if hooktype.owned then
        equipHook(index)
    elseif money >= hooktype.cost then
        money = money - hooktype.cost
        hooktype.owned = true
        equipHook(index)
    end
end

function love.keypressed(key)
    if key == "e" then
        if not quickTimeEvent.active and not fishingActive then
            if not storeOpen and player.x <= 180 then
                storeOpen = true
            elseif storeOpen then
                storeOpen = false
            end
        end
        return
    end
    if storeOpen then
        if key == "s" then
            sellFish()
        elseif key == "e" then
            storeOpen = false
        elseif key == "1" then
            buyHook(1)
        elseif key == "2" then
            buyHook(2)
        elseif key == "3" then
            buyHook(3)
        end
        return
    end

    if key ~= "space" then
        return
    end

    if quickTimeEvent.active then
        finishQuickTimeEvent(squaresOverlap())
    elseif not fishingActive and
        player.x >= fishingMinX and player.x <= fishingMaxX  then
        fishingActive = true
        fishInWater = {}
        placeFishSection1()
        placeFishSection2()
        placeFishSection3()
        hook.x = player.x + player.width / 6.9 - hook.width / 5
        hook.y = player.y
        hook.maxY = math.min(
            love.graphics.getHeight() - hook.height,
            hook.y + hook.maxDepth
        )
    end
end
        
function love.update(dt)
    if popup.timer > 0 then
            popup.timer = math.max(0, popup.timer - dt)
            if popup.timer == 0 then
                popup.text = ""
            end
        end
    if quickTimeEvent.active then
        quickTimeEvent.leftX = quickTimeEvent.leftX + quickTimeEvent.speed * quickTimeEvent.leftMultiplier * dt
        quickTimeEvent.rightX = quickTimeEvent.rightX - quickTimeEvent.speed * quickTimeEvent.rightMultiplier * dt

        if squaresOverlap() then
            quickTimeEvent.overlapSeen = true
        elseif quickTimeEvent.leftX > quickTimeEvent.rightX then
            finishQuickTimeEvent(false)
        end
        return
    end

    for _, fish in ipairs(fishInWater) do
        fish.x = fish.x + fish.speed * fish.direction * dt
        local maxX = love.graphics.getWidth() - fish.width

        if fish.x <= 0 then
            fish.x = 0
            fish.direction = 1
        elseif fish.x >= maxX then
            fish.x = maxX
            fish.direction = -1

        end
    end

    if not fishingActive then
        if love.keyboard.isDown("left") or love.keyboard.isDown("a") then
            player.x = player.x - player.speed * dt
            player.direction = -1
        elseif love.keyboard.isDown("right") or love.keyboard.isDown("d") then
            player.x = player.x + player.speed * dt
            player.direction = 1
        end

        player.x = math.max(0, math.min(player.x, 430))
    else
        if love.keyboard.isDown("left") or love.keyboard.isDown("a") then
            hook.x = hook.x - hook.speed * dt / 1
        elseif love.keyboard.isDown("right") or love.keyboard.isDown("d") then
            hook.x = hook.x + hook.speed * dt / 1
        end

        hook.x = math.max(0, math.min(
            love.graphics.getWidth() - hook.width,
            hook.x
        ))
        hook.y = math.min(
            hook.y + hook.speed * dt / 2.5,
            hook.maxY
        )

        local caughtFish = isfishing()
        if caughtFish then
            startQuickTimeEvent(caughtFish)
        elseif hook.y >= hook.maxY then
            fishingActive = false
            fishInWater = {}
        end
    end
end

function love.draw()
    if background then
        love.graphics.draw(
            background,
            0,
            0,
            0,
            love.graphics.getWidth() / background:getWidth(),
            love.graphics.getHeight() / background:getHeight()
        )
    end
    if player.image then
        local baseScaleX = player.drawWidth / player.image:getWidth()
        local scaleY = player.drawHeight / player.image:getHeight()
        local offsetX = (player.drawWidth - player.width) / 2
        local offsetY = (player.drawHeight - player.height) / 2
        local drawX = player.x - offsetX
        local scaleX = baseScaleX
        if player.direction == 1 then
            drawX = player.x - offsetX + player.drawWidth
            scaleX = -baseScaleX
        end
        love.graphics.draw(
            player.image,
            drawX,
            player.y - offsetY,
            0,
            scaleX,
            scaleY
        )
        if Hitboxes then
            love.graphics.setColor(1, 0, 0, 0.5)
            love.graphics.rectangle("fill", player.x, player.y, player.width, player.height)
            love.graphics.setColor(1, 1, 1, 1)
        end
    end


    for _, fish in ipairs(fishInWater) do
        local baseScaleX = fish.width / fish.image:getWidth()
        local ScaleY = fish.height / fish.image:getHeight()
        local drawX = fish.x
        local scaleX = baseScaleX

        if fish.direction == -1 then
            drawX = fish.x + fish.width
            scaleX = -baseScaleX
        end

        love.graphics.draw(
            fish.image,
            drawX,
            fish.y,
            0,
            scaleX,
            ScaleY
        )
        if Hitboxes then
            love.graphics.setColor(1, 0, 0, 0.5)
            love.graphics.rectangle("fill", fish.x, fish.y, fish.width, fish.height)
            love.graphics.setColor(1, 1, 1, 1)
        end
    end
    
    if fishingActive and hook.image then
        local scaleX = hook.drawWidth / hook.image:getWidth()
        local scaleY = hook.drawHeight / hook.image:getHeight()
        local offsetX = (hook.drawWidth - hook.width) / 2
        local offsetY = (hook.drawHeight - hook.height) / 2
        if Hitboxes then
            love.graphics.setColor(0, 1, 0, 1)
            love.graphics.rectangle("fill", hook.x, hook.y, hook.width, hook.height)
            love.graphics.setColor(1, 1, 1, 1)
        end

        love.graphics.draw(
            hook.image,
            hook.x - offsetX,
            hook.y - offsetY,
            0,
            scaleX,
            scaleY
        )
    end
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.print("To move: A/D or Left/Right | To start fishing: Space", 450, 10)
    love.graphics.print("RedGill Caught: " .. (fishCounts["RedGill"] or 0), 675, 30)
    love.graphics.print("Minnow Caught: " .. (fishCounts["Minnow"] or 0), 675, 50)
    love.graphics.print("Tropical Fish Caught: " .. (fishCounts["Tropical Fish"] or 0), 660, 70)
    love.graphics.print("Ghostfish Caught: " .. (fishCounts["Ghostfish"] or 0), 665, 90)
    love.graphics.print("Sharks Caught: " .. (fishCounts["Shark"] or 0), 675, 110)
    love.graphics.print("Money: " .. (money or 0), 675, 130)
    love.graphics.print("To open/close store use E", 10, 50)
    love.graphics.print("Points:" ..(totalPoints or 0), 675, 150)
    love.graphics.setColor(1, 1, 1,1)

    if storeOpen == true then
        love.graphics.setColor(0, 0, 0, 1)
        love.graphics.printf("To sell all fish use S", 154, 30, 130, "center")
        love.graphics.printf("Equip Standard Hook with 1", 160, 45, 200)
        love.graphics.printf("Buy ($250) Weighted Hook with 2: Increase depth and points modifier!", 149, 60, 200, "center")
        love.graphics.printf("Buy ($1000) Deep Sea Hook with 3: Increase depth to max and points modifier to max!", 149, 100, 200, "center")
        love.graphics.setColor(1, 1, 1,1)
    end
    if quickTimeEvent.active then
        love.graphics.setColor(0, 0, 0, 0.75)
        love.graphics.rectangle(
            "fill",
            0,
            0,
            love.graphics.getWidth(),
            love.graphics.getHeight()
        )
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.printf(
            "Press SPACE when the squares overlap",
            0,
            quickTimeEvent.y - 50,
            love.graphics.getWidth(),
            "center"
        )
        love.graphics.rectangle(
            "line",
            60,
            quickTimeEvent.y,
            love.graphics.getWidth() - 120,
            quickTimeEvent.rectHeight
        )
        love.graphics.setColor(0.2, 0.8, 1, 1)
        love.graphics.rectangle(
            "fill",
            quickTimeEvent.leftX,
            quickTimeEvent.y,
            quickTimeEvent.rectWidth,
            quickTimeEvent.rectHeight
        )
        love.graphics.setColor(1, 0.7, 0.2, 1)
        love.graphics.rectangle(
            "fill",
            quickTimeEvent.rightX,
            quickTimeEvent.y,
            quickTimeEvent.rectWidth,
            quickTimeEvent.rectHeight
        )
        love.graphics.setColor(1, 1, 1, 1)
    end
    if popup.timer > 0 and popup.text ~= "" then
        local boxWidth = 260
        local boxHeight = 60
        local boxX = (love.graphics.getWidth() - boxWidth) / 2
        local boxY = (love.graphics.getHeight() - boxHeight) / 2
        love.graphics.setColor(0, 0, 0, 0.75)
        love.graphics.rectangle("fill", boxX, boxY, boxWidth, boxHeight, 8, 8)
        
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.rectangle("line", boxX, boxY, boxWidth, boxHeight, 8, 8)
        love.graphics.printf(popup.text, boxX, boxY + 20, boxWidth, "center")
    end
end
function love.load()
    love.window.setTitle("Gon Fishin")
    math.randomseed(os.time())

    background = love.graphics.newImage("Map.png")
    player.image = love.graphics.newImage("character.png")
    hook.image = love.graphics.newImage(selectedHook.image)
    loadFishImage(fish1)
    loadFishImage(fish2)
    loadFishImage(fish3)
    loadFishImage(fish4)
    loadFishImage(fish5)
    
end
