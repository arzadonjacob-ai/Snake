local gridSize = 20
local mapWidth = 300
local mapHeight = 300

local cols, rows
local offsetX = 150
local offsetY = 150

local snake
local food

local direction
local nextDirection

local timer
local moveDelay = 0.12

local score
local gameOver
local won

local winScore = 20

-- Generate random green colors
function randomColor()
    return {
        r = love.math.random(0, 50) / 255,
        g = love.math.random(100, 255) / 255,
        b = love.math.random(0, 100) / 255
    }
end

function love.load()
    love.window.setTitle("Snake")
    love.window.setMode(600, 600)

    love.graphics.setBackgroundColor(0.08, 0.09, 0.12)

    cols = mapWidth / gridSize
    rows = mapHeight / gridSize

    love.math.setRandomSeed(os.time())

    resetGame()
end

function resetGame()
    snake = {
        {x = 5, y = 5},
        {x = 4, y = 5},
        {x = 3, y = 5}
    }

    -- Give every starting segment a color
    for i = 1, #snake do
        local color = randomColor()

        snake[i].r = color.r
        snake[i].g = color.g
        snake[i].b = color.b
    end

    direction = "right"
    nextDirection = "right"

    timer = 0
    score = 0

    gameOver = false
    won = false

    spawnFood()
end

function spawnFood()
    repeat
        food = {
            x = love.math.random(1, cols),
            y = love.math.random(1, rows)
        }

        local valid = true

        for _, part in ipairs(snake) do
            if part.x == food.x and part.y == food.y then
                valid = false
                break
            end
        end

        if valid then break end
    until false
end

function love.update(dt)
    if gameOver or won then return end

    timer = timer + dt

    if timer >= moveDelay then
        timer = timer - moveDelay
        moveSnake()
    end
end

function moveSnake()
    direction = nextDirection

    local oldHead = snake[1]

    local newHead = {
        x = oldHead.x,
        y = oldHead.y,
        r = oldHead.r,
        g = oldHead.g,
        b = oldHead.b
    }

    -- Move head
    if direction == "up" then
        newHead.y = newHead.y - 1
    elseif direction == "down" then
        newHead.y = newHead.y + 1
    elseif direction == "left" then
        newHead.x = newHead.x - 1
    elseif direction == "right" then
        newHead.x = newHead.x + 1
    end

    -- Wall collision
    if newHead.x < 1 or newHead.x > cols or
       newHead.y < 1 or newHead.y > rows then
        gameOver = true
        return
    end

    local ateFood =
        newHead.x == food.x and newHead.y == food.y

    -- Self collision
    local checkLength = #snake

    if not ateFood then
        checkLength = checkLength - 1
    end

    for i = 1, checkLength do
        if newHead.x == snake[i].x and
           newHead.y == snake[i].y then
            gameOver = true
            return
        end
    end

    -- Move body segments
    for i = #snake, 2, -1 do
        snake[i].x = snake[i - 1].x
        snake[i].y = snake[i - 1].y
    end

    -- Update head position
    snake[1].x = newHead.x
    snake[1].y = newHead.y

    -- Eating food
    if ateFood then
        score = score + 1

        -- Check win condition
        if score >= winScore then
            won = true
            return
        end

        -- Add random-colored body segment
        local tail = snake[#snake]

        local newTail = {
            x = tail.x,
            y = tail.y
        }

        local color = randomColor()

        newTail.r = color.r
        newTail.g = color.g
        newTail.b = color.b

        table.insert(snake, newTail)

        spawnFood()
    end
end

function love.keypressed(key)
    if key == "up" or key == "w" then
        if direction ~= "down" then
            nextDirection = "up"
        end

    elseif key == "down" or key == "s" then
        if direction ~= "up" then
            nextDirection = "down"
        end

    elseif key == "left" or key == "a" then
        if direction ~= "right" then
            nextDirection = "left"
        end

    elseif key == "right" or key == "d" then
        if direction ~= "left" then
            nextDirection = "right"
        end

    elseif key == "r" and (gameOver or won) then
        resetGame()
    end
end

function love.draw()

    -- Background
    love.graphics.setColor(0.10, 0.11, 0.14)

    love.graphics.rectangle(
        "fill",
        offsetX,
        offsetY,
        mapWidth,
        mapHeight
    )

    -- Grid
    love.graphics.setColor(0.18, 0.19, 0.23)

    for x = 0, cols do
        love.graphics.line(
            offsetX + x * gridSize,
            offsetY,
            offsetX + x * gridSize,
            offsetY + mapHeight
        )
    end

    for y = 0, rows do
        love.graphics.line(
            offsetX,
            offsetY + y * gridSize,
            offsetX + mapWidth,
            offsetY + y * gridSize
        )
    end

    -- Map border
    love.graphics.setColor(0.4, 0.4, 0.5)

    love.graphics.rectangle(
        "line",
        offsetX,
        offsetY,
        mapWidth,
        mapHeight
    )

    -- Food
    love.graphics.setColor(1, 0.25, 0.3)

    love.graphics.rectangle(
        "fill",
        offsetX + (food.x - 1) * gridSize + 2,
        offsetY + (food.y - 1) * gridSize + 2,
        gridSize - 4,
        gridSize - 4,
        5, 5
    )

    -- Snake
    for i, part in ipairs(snake) do

        love.graphics.setColor(
            part.r or 0.3,
            part.g or 0.8,
            part.b or 0.4
        )

        love.graphics.rectangle(
            "fill",
            offsetX + (part.x - 1) * gridSize + 1,
            offsetY + (part.y - 1) * gridSize + 1,
            gridSize - 2,
            gridSize - 2,
            4, 4
        )
    end

    -- Score above map
    love.graphics.setColor(1, 1, 1)

    love.graphics.printf(
        "Score: " .. score .. " / " .. winScore,
        offsetX,
        offsetY - 30,
        mapWidth,
        "center"
    )

    -- Win or Game Over
    if gameOver or won then

        love.graphics.setColor(0, 0, 0, 0.85)

        love.graphics.rectangle(
            "fill",
            offsetX,
            offsetY,
            mapWidth,
            mapHeight
        )

        if won then
            love.graphics.setColor(0.2, 1, 0.4)

            love.graphics.printf(
                "YOU WIN!",
                offsetX,
                offsetY + 100,
                mapWidth,
                "center"
            )
        else
            love.graphics.setColor(1, 0.3, 0.3)

            love.graphics.printf(
                "GAME OVER",
                offsetX,
                offsetY + 100,
                mapWidth,
                "center"
            )
        end

        love.graphics.setColor(1, 1, 1)

        love.graphics.printf(
            "Score: " .. score ..
            "\nPress R to Restart",
            offsetX,
            offsetY + 140,
            mapWidth,
            "center"
        )
    end
end