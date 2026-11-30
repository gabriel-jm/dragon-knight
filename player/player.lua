local checkWall = require "collision.check-wall"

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
  interactionDir = "bottom",
  interactionCb = nil
}

local quadNumber = 1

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

function player.load()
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
end

function player:onInteraction(cb)
  self.interactionCb = cb
end

function player:getInteractionTarget()
  local x, y = interactionTarget[self.interactionDir](self)

  return x, y
end

function player.update(map)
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
    player:interactionCb()
  end

  local nextPlayerPos = {
    x = player.x + player.speed * dirx,
    y = player.y + player.speed * diry,
    w = player.w,
    h = player.h
  }
  if not checkWall(map, nextPlayerPos) then
    player.x = player.x + player.speed * dirx
    player.y = player.y + player.speed * diry
  end

  if dir then
    player.interactionDir = dir
  end

  if ani ~= player.ani then
    player.ani = ani
  end

  quadNumber = math.floor(T/40) % 2 + 1
end

function player.draw()
  local quad = player.ani[quadNumber]
  love.graphics.draw(heroSprite, quad, player.x, player.y)

  love.graphics.setColor(250, 0, 0)

  local intTargetX, intTargetY = interactionTarget[player.interactionDir](player)
  love.graphics.circle('fill', intTargetX, intTargetY, 1)
end

return player
