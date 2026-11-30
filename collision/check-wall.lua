local function checkWall(map, pl)
  local w, h = pl.w - 2, pl.h - 2
  local x, y = pl.x + 1, pl.y + 1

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
    local tileId = map.layers.bg:getTileAtPixelPosition(
      pos[1],
      pos[2]
    )

    if not tileId then
      return true
    end

    local typ = map:getTileType(tileId)

    if typ == "tree" then
      return true
    end
  end

  return false
end

return checkWall
