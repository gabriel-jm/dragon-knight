local cartographer = require "lib.cartographer"
local player = require "player.player"

local mainScene = {}

local islandMap

local t = "none"

function mainScene.load()
  player.load()

  islandMap = cartographer.load("assets/maps/island/island.lua")

  player:onInteraction(function (pl)
    local x, y = pl:getInteractionTarget()
    local tileId = islandMap.layers.bg:getTileAtPixelPosition(
      x, y
    )
    t = islandMap:getTileType(tileId)
  end)
end

function mainScene.update()
  player.update(islandMap)
end

function mainScene.draw()
  love.graphics.setColor(255, 255, 255)
  love.graphics.clear({ 200/255, 150/255, 150/255 })

  local dw, dh = 240, 160
  local cx, cy = player.x - dw / 2, player.y - dh / 2

  love.graphics.push()
  love.graphics.translate(-cx, -cy)

  islandMap:draw()

  player.draw()

  love.graphics.pop()

  love.graphics.setColor(250, 255, 255)
  love.graphics.print("tile type: "..t, 5, 5)

  love.graphics.print("get dimensions: "..dw.." "..dh, 5, 15)
  love.graphics.print("cx, cy: "..cx..", "..cy, 5, 25)
end

return mainScene
