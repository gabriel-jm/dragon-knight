local cartographer = require "lib.cartographer"

local mainScene = {}
local heroSprite ---@type love.Image
local heroAnimations = {
  bottom = nil,
  top = nil,
  right = nil,
  left = nil
}
local player = {
  x = 10,
  y = 10,
  w = 16,
  h = 16,
  speed = 0.8,
  ani = heroAnimations.bottom,
  interactionDir = "bottom"
}
local interactionTarget = {
  bottom = function (ply)
    local x = ply.x + ply.w / 2
    local y = ply.y + ply.h + 1

    return x, y
  end,
  top = function (ply)
    local x = ply.x + ply.w / 2
    local y = ply.y - 1

    return x, y
  end,
  right = function (ply)
    local x = ply.x + ply.w + 1
    local y = ply.y + ply.h / 2

    return x, y
  end,
  left = function (ply)
    local x = ply.x - 1
    local y = ply.y + ply.h / 2

    return x, y
  end
}
local quadNumber = 1

local islandMap

local type = "none"

function mainScene.load()
  heroSprite = love.graphics.newImage("assets/knight.png")

  heroAnimations = {
    bottom = {
      love.graphics.newQuad(0, 0, 16, 16, heroSprite),
      love.graphics.newQuad(16, 0, 16, 16, heroSprite)
    },
    top = {
      love.graphics.newQuad(0, 16, 16, 16, heroSprite),
      love.graphics.newQuad(16, 16, 16, 16, heroSprite)
    },
    right = {
      love.graphics.newQuad(0, 32, 16, 16, heroSprite),
      love.graphics.newQuad(16, 32, 16, 16, heroSprite)
    },
    left = {
      love.graphics.newQuad(0, 48, 16, 16, heroSprite),
      love.graphics.newQuad(16, 48, 16, 16, heroSprite)
    }
  }

  player.ani = heroAnimations.bottom

  islandMap = cartographer.load("assets/maps/island/island.lua")
end

local function checkWall(pl)
  local w, h = 14, 14
  local x, y = pl.x +1, pl.y +1

  local topLeft = { x, y }
  local topRight = { x + w, y }
  local bottomLeft = { x, y + h }
  local bottomRight = { x + w, y + h }

  local positions = {
    topLeft,
    topRight,
    bottomLeft,
    bottomRight
  }

  for i=1, #positions do
    local pos = positions[i]
    local tileId = islandMap.layers.bg:getTileAtPixelPosition(
      pos[1],
      pos[2]
    )
    local typ = islandMap:getTileType(tileId)

    if typ == "tree" then
      return true
    end
  end

  return false
end

function mainScene.update()
  local dirx, diry = 0, 0
  local ani = player.ani
  local dir = nil

  if love.keyboard.isDown("right") then
    dirx = 1
    ani = heroAnimations.right
    dir = "right"
  end

  if love.keyboard.isDown("left") then
    dirx = -1
    ani = heroAnimations.left
    dir = "left"
  end

  if love.keyboard.isDown("up") then
    diry = -1
    ani = heroAnimations.top
    dir = "top"
  end

  if love.keyboard.isDown("down") then
    diry = 1
    ani = heroAnimations.bottom
    dir = "bottom"
  end

  if love.keyboard.isDown("x") then
    local x, y = interactionTarget[player.interactionDir](player)
    local tileId = islandMap.layers.bg:getTileAtPixelPosition(
      x, y
    )
    type = islandMap:getTileType(tileId)
  end

  quadNumber = math.floor(T/40) % 2 + 1

  local nextPlayerPos = {
    x = player.x + player.speed * dirx,
    y = player.y + player.speed * diry
  }
  if not checkWall(nextPlayerPos) then
    player.x = player.x + player.speed * dirx
    player.y = player.y + player.speed * diry
  end

  if dir then
    player.interactionDir = dir
  end

  if ani ~= player.ani then
    player.ani = ani
  end
end

function mainScene.draw()
  love.graphics.setColor(255, 255, 255)
  love.graphics.clear({ 200/255, 150/255, 150/255 })

  islandMap:draw()

  local quad = player.ani[quadNumber]
  love.graphics.draw(heroSprite, quad, player.x, player.y)

  love.graphics.print("tile type: "..type, 5, 5)

  love.graphics.setColor(250, 0, 0)

  local intTargetX, intTargetY = interactionTarget[player.interactionDir](player)
  love.graphics.circle('fill', intTargetX, intTargetY, 1)
end

return mainScene
