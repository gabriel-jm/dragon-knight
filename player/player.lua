local checkWall = require "collision.check-wall"

local heroSprite ---@type love.Image
local heroAnimations = {
  top = nil,
  right = nil,
  bottom = nil,
  left = nil
}

local directions = {
  "bottom",
  "top",
  "right",
  "left"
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
  bottom = function (ply)
    local x = ply.x + ply.w / 2
    local y = ply.y + ply.h + 1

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

  local w, h = player.w, player.h
  for i=1, 4 do
    local dir = directions[i]
    heroAnimations[dir] = {
      love.graphics.newQuad(0, (i-1) * w, w, h, heroSprite),
      love.graphics.newQuad(16, (i-1) * h, w, h, heroSprite)
    }
  end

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
  local dir = nil

  if love.keyboard.isDown("right") then
    dirx = 1
    dir = "right"
  end

  if love.keyboard.isDown("left") then
    dirx = -1
    dir = "left"
  end

  if love.keyboard.isDown("up") then
    diry = -1
    dir = "top"
  end

  if love.keyboard.isDown("down") then
    diry = 1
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
    player.ani = heroAnimations[dir]
  end

  quadNumber = math.floor(T/40) % 2 + 1
end

function player.draw()
  local quad = player.ani[quadNumber]
  love.graphics.draw(heroSprite, quad, player.x, player.y)

  local intTargetX, intTargetY = interactionTarget[player.interactionDir](player)
  love.graphics.setColor(250, 0, 0)
  love.graphics.circle('fill', intTargetX, intTargetY, 1)
end

return player
