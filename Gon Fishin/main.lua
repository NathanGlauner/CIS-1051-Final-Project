
local hook = {
    width = 25,
    height = 25,
    speed = 150,
    x = 450,
    y = 100,
}

local player = {
    x = 400,
    y = 100,
    width = 100,
    height = 150,
    speed = 200
}
local fish1 = {
    x = 100,
    y = 50,
    width = 50,
    height = 50,
    QTEsize = 80
}
local fish2 = {
    x = 100,
    y = 50,
    width = 50,
    height = 25,
    QTEsize = 65
}
local fishInWater = {}
local inventory = {}
local fishingActive = false
local quickTimeEvent = { active = false }
local pendingFish
local fishingMinX = 300
local fishingMaxX = 600
local playerMaxX =  600


-- the fishing activity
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
local function placeFish()
    local waterTop = 200
    local screenHeight = love.graphics.getHeight()
    local screenWidth = love.graphics.getWidth()
    local fishCount = math.random(5, 12)

    for _ = 1, fishCount do
        local fishType = math.random(1, 2) == 1 and fish1 or fish2
        table.insert(fishInWater, {
            x = math.random(0, screenWidth - fishType.width),
            y = math.random(waterTop, screenHeight - fishType.height),
            width = fishType.width,
            height = fishType.height,
            image = fishType.image,
            speed = math.random(30, 100),
            direction = math.random(0, 1) == 0 and -1 or 1,
            QTEsize = fishType.QTEsize
        })
    end
end

local function squaresOverlap()
    local w = quickTimeEvent.rectWidth
    return quickTimeEvent.leftX < quickTimeEvent.rightX + w and
        quickTimeEvent.leftX + w > quickTimeEvent.rightX
end

local function finishQuickTimeEvent(caught)
    if caught and pendingFish then
        table.insert(inventory, pendingFish)
        for index, fish in ipairs(fishInWater) do
            if fish == pendingFish then
                table.remove(fishInWater, index)
                break
            end
        end
        print("Caught a fish! Total fish: " .. #inventory)
    else
        print("Missed the timing; the fish got away.")
    end

    pendingFish = nil
    quickTimeEvent.active = false
    fishingActive = false
    fishInWater = {}
end

local function startQuickTimeEvent(fish)
    local width = (fish and fish.QTEsize) or 50
    local height = 50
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

-- Sets the window size of the game
function love.load()
    love.window.setTitle("Gon Fishin")
    math.randomseed(os.time())

    background = love.graphics.newImage("background2.png")
    player.image = love.graphics.newImage("character.png")
    hook.image = love.graphics.newImage("Hook.png")
    fish1.image = love.graphics.newImage("RedGill.png")
    fish2.image = love.graphics.newImage("fish2.png")
end
function love.keypressed(key)
    if key ~= "space" then
        return
    end

    if quickTimeEvent.active then
        finishQuickTimeEvent(squaresOverlap())
    elseif not fishingActive and
        player.x >= fishingMinX and player.x <= fishingMaxX then
        fishingActive = true
        fishInWater = {}
        placeFish()
        hook.x = player.x + player.width / 6.9 - hook.width / 5
        hook.y = player.y
    end
end
function love.update(dt)
    if quickTimeEvent.active then
        quickTimeEvent.leftX = quickTimeEvent.leftX + quickTimeEvent.speed * dt / math.random(1, 3)
        quickTimeEvent.rightX = quickTimeEvent.rightX - quickTimeEvent.speed * dt / math.random(1, 3)

        if squaresOverlap() then
            local w = quickTimeEvent.rectWidth
    return quickTimeEvent.leftX < quickTimeEvent.rightX + w and
        quickTimeEvent.leftX + w > quickTimeEvent.rightX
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
        elseif love.keyboard.isDown("right") or love.keyboard.isDown("d") then
            player.x = player.x + player.speed * dt
        
        end

        player.x = math.max(0, math.min(player.x, 500))
    else
        if love.keyboard.isDown("left") or love.keyboard.isDown("a") then
            hook.x = hook.x - hook.speed * dt
        elseif love.keyboard.isDown("right") or love.keyboard.isDown("d") then
            hook.x = hook.x + hook.speed * dt
        end

        hook.x = math.max(0, math.min(
            love.graphics.getWidth() - hook.width,
            hook.x
        ))
        hook.y = math.min(
            hook.y + hook.speed * dt / 2.5,
            love.graphics.getHeight() - hook.height
        )

        local caughtFish = isfishing()
        if caughtFish then
            startQuickTimeEvent(caughtFish)
        elseif hook.y >= love.graphics.getHeight() - hook.height then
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

    for _, fish in ipairs(fishInWater) do
        love.graphics.draw(
            fish.image,
            fish.x,
            fish.y,
            0,
            fish.width / fish.image:getWidth(),
            fish.height / fish.image:getHeight()
        )
    end

    if player.image then
        love.graphics.draw(player.image, player.x, player.y)
    end
    if fishingActive and hook.image then
        love.graphics.draw(
            hook.image,
            hook.x,
            hook.y,
            0,
            hook.width / hook.image:getWidth(),
            hook.height / hook.image:getHeight()
        )
    end

    love.graphics.print("Move: A/D or Left/Right | To start fishing: Space", 10, 10)
    love.graphics.print("Fish caught: " .. #inventory, 10, 30)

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
end
