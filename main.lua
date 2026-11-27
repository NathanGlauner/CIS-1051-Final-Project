
local player = {
    x = 100,
    y = 400,
    width = 100,
    height = 40,
    speed = 500
}
local fishes = {}
local fishCount = 5
local fishImage

-- Runs once when the game starts
function love.load()
    love.window.setTitle("Gon Fishin")
    math.randomseed(os.time())

    fishImage = love.graphics.newImage("pixil-frame-0.png")

    local screenWidth = love.graphics.getWidth()
    local screenHeight = love.graphics.getHeight()
    local fishWidth = 100
    local fishHeight = fishWidth * fishImage:getHeight() / fishImage:getWidth()
    local maxX = math.max(0, screenWidth - fishWidth)
    local maxY = math.max(0, screenHeight - fishHeight)

    for i = 1, fishCount do
        fishes[i] = {
            x = math.random() * maxX,
            y = maxY * i / (fishCount + 1),
            width = fishWidth,
            height = fishHeight,
            speed = math.random(100, 250),
            direction = math.random(0, 1) == 0 and -1 or 1
        }
    end
end

function love.update(dt)
    -- Move hook
    if love.keyboard.isDown("left") or love.keyboard.isDown("a") then
        player.x = player.x - player.speed * dt
    elseif love.keyboard.isDown("right") or love.keyboard.isDown("d") then
        player.x = player.x + player.speed * dt
    elseif love.keyboard.isDown("up") or love.keyboard.isDown("w") then
        player.y = player.y - player.speed * dt
    elseif love.keyboard.isDown("down") or love.keyboard.isDown("s") then
        player.y = player.y + player.speed * dt
    end

    -- keep hook inside screen
    player.x = math.max(0, math.min(love.graphics.getWidth() - player.width, player.x))
    player.y = math.max(0, math.min(love.graphics.getHeight() - player.height, player.y))

    -- Move fish across the screen, turning around at the edges
    for _, fish in ipairs(fishes) do
        local maxFishX = math.max(0, love.graphics.getWidth() - fish.width)
        fish.x = fish.x + fish.speed * fish.direction * dt

        if fish.x <= 0 then
            fish.x = 0
            fish.direction = 1
        elseif fish.x >= maxFishX then
            fish.x = maxFishX
            fish.direction = -1
        end
    end
end

function love.draw()
    -- Draw player paddle (White)
    love.graphics.setColor(1, .50, 0)
    love.graphics.rectangle("fill", player.x, player.y, player.width, player.height)

    -- Draw fish
    love.graphics.setColor(1, 1, 1)
    for _, fish in ipairs(fishes) do
        love.graphics.draw(
            fishImage,
            fish.x,
            fish.y,
            0,
            fish.width / fishImage:getWidth(),
            fish.height / fishImage:getHeight()
        )
    end
end
