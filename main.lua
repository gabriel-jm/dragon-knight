local push = require "lib.push"
local mainScene = require "scenes.main-scene"

local windowWidth, windowHeight = love.window.getDesktopDimensions()
windowWidth, windowHeight = windowWidth * 0.85, windowHeight * 0.85
local targetWidth, targetHeight = 240, 160

T = 0
local Scene = {}

function love.load()
  love.graphics.setDefaultFilter("nearest", "nearest")
  -- love.graphics.setNewFont("assets/fonts/pico8.ttf", 5)
  push:setupScreen(targetWidth, targetHeight, windowWidth, windowHeight, {
    fullscreen = false,
    vsync = true,
    resizable = true,
    pixelperfect = false,
    canvas = false
  })

  Scene = mainScene

  if Scene.load then
    Scene.load()
  end
end

function love.resize(w, h)
  push:resize(w, h)
end

function love.update(dt)
  T = T > 999999 and 0 or T + 1

  if love.keyboard.isDown("escape") then
    love.event.quit(0)
  end

  if Scene.update then
    Scene.update(dt)
  end
end

function love.draw()
  push:start()

  if Scene.draw then
    Scene.draw()
  end

  push:finish()
end
