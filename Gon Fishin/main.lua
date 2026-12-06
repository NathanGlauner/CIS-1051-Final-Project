local player = {
    x = 300,
    y = 100,
    width = 50,
    height = 50,
    speed = 150,
}
local fish1 = {
    x = 100,
    y = 50,
    speed = math.random(100, 250)
}
local fish2 = {
    x = 100,
    y = 50,
    speed = math.random(100, 250)
}
local fish1count = math.random(3,10)
local fish2count = math.random(2,15)

-- Sets the window size of the game
function love.load{
    love.window.setTitle("Gon Fishin")
    math.randomseed(os.time())

    background = love.graphics.newImage("background2.png")
    player.image = love.graphics.newImage("Hook.png")
    fish1.image = love.graphics.newImage("fish1.png")
    fish2.image = love.graphics.newImage("fish2.png")    
end
}

-- Controls the movement of the hook
function love.load{
    if keyboard.isDown("left") or keyboard.isDown("a") then
        player.x = player.x - player.speed * dt
    elseif keyboard.isDown("right") or keyboard.isDown("d") then
        player.x = player.x + player.speed * dt
    elseif keyboard.isDown("up") or keyboard.isDown("w") then
        player.y = player.y - player.speed * dt
    elseif keyboard.isDown("down") or keyboard.isDown("s") then
        player.y = player.y + player.speed * dt
    end
}

-- randomly places the fish on the screen
function love.load{
    math.randomseed(os.time())
    fish1.x = math.random(0, love.graphics.getWidth() - fish1.width)
    fish1.y = math.random(0, love.graphics.getHeight() - fish1.height
    fish2.x = math.random(0, love.graphics.getWidth() - fish2.width)
    fish2.y = math.random(0, love.graphics.getHeight() - fish2.height
end
}
