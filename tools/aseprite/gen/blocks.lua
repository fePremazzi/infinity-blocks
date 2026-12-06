-- Gera art/pieces/blocks.aseprite: atlas 64x128 com uma linha por tipo (I O T S Z J L e Lixo)
-- e 4 colunas de 16 px: bloco 16, bloco 8, ghost 16 e símbolo do modo daltônico.
-- Uso: Aseprite.exe -b --script-param out=<arquivo> --script blocks.lua
-- Cores: art/palette/infinity-blocks.gpl (Endesga 32 com os ajustes do T e do J).

local function rgb(hex)
  return Color{ r=tonumber(hex:sub(1,2),16), g=tonumber(hex:sub(3,4),16), b=tonumber(hex:sub(5,6),16), a=255 }
end

-- contorno, sombra, base, luz
local RAMPS = {
  { "124e89", "0099db", "2ce8f5", "9cf6fb" }, -- I
  { "be4a2f", "feae34", "fee761", "fff6b0" }, -- O
  { "3b2665", "5a3d9a", "9a6bd6", "c5a8ef" }, -- T
  { "265c42", "3e8948", "63c74d", "a6e58a" }, -- S
  { "3e2731", "a22633", "e43b44", "f6757a" }, -- Z
  { "0e2f5c", "124e89", "3d7be0", "8db4f2" }, -- J
  { "733e39", "be4a2f", "f77622", "feae34" }, -- L
  { "262b44", "5a6988", "8b9bb4", "c0cbdc" }, -- Lixo
}
local WHITE = rgb("ffffff")

-- Símbolos 6x6 (de 5,5 a 10,10 na célula de 16), "#" = pixel.
local SYMBOLS = {
  { "..##..", "..##..", "..##..", "..##..", "..##..", "..##.." }, -- I: barra
  { "######", "#....#", "#....#", "#....#", "#....#", "######" }, -- O: quadrado vazado
  { "..##..", "..##..", ".####.", ".####.", "######", "######" }, -- T: triângulo
  { "....##", "...###", "..###.", ".###..", "###...", "##...." }, -- S: diagonal /
  { "##....", "###...", ".###..", "..###.", "...###", "....##" }, -- Z: diagonal \
  { "......", "..##..", ".####.", ".####.", "..##..", "......" }, -- J: ponto
  { "..##..", "..##..", "######", "######", "..##..", "..##.." }, -- L: +
}

local sprite = Sprite(64, 128, ColorMode.RGB)
local img = sprite.cels[1].image

local function px(x, y, c) img:drawPixel(x, y, c) end

local function rect(x0, y0, w, h, c)
  for y = y0, y0 + h - 1 do for x = x0, x0 + w - 1 do px(x, y, c) end end
end

-- Gema: contorno de 1 px, luz em cima/à esquerda, sombra embaixo/à direita, face e um brilho.
local function gem(ox, oy, size, ramp)
  local outline, shade, base, light = rgb(ramp[1]), rgb(ramp[2]), rgb(ramp[3]), rgb(ramp[4])
  rect(ox, oy, size, size, outline)
  rect(ox + 1, oy + 1, size - 2, size - 2, shade)
  rect(ox + 1, oy + 1, size - 3, size - 3, light)
  rect(ox + 2, oy + 2, size - 4, size - 4, base)
  if size >= 16 then
    -- faceta: a metade de baixo à direita da face um tom abaixo, como uma gema lapidada
    for y = 0, size - 5 do
      for x = 0, size - 5 do
        if x + y > size - 3 then px(ox + 2 + x, oy + 2 + y, shade) end
      end
    end
    rect(ox + 3, oy + 3, 2, 2, WHITE)
    px(ox + 5, oy + 3, WHITE)
    px(ox + 3, oy + 5, WHITE)
  else
    px(ox + 2, oy + 2, WHITE)
  end
end

-- Ghost: só o contorno de 1 px na cor base da Peça.
local function ghost(ox, oy, ramp)
  local c = rgb(ramp[3])
  for i = 0, 15 do
    px(ox + i, oy, c); px(ox + i, oy + 15, c)
    px(ox, oy + i, c); px(ox + 15, oy + i, c)
  end
end

local function symbol(ox, oy, rows, ramp)
  local c = rgb(ramp[1])
  for y = 1, 6 do
    for x = 1, 6 do
      if rows[y]:sub(x, x) == "#" then px(ox + 4 + x, oy + 4 + y, c) end
    end
  end
end

for row = 1, 8 do
  local oy = (row - 1) * 16
  local ramp = RAMPS[row]
  gem(0, oy, 16, ramp)
  gem(16, oy, 8, ramp)
  ghost(32, oy, ramp)
  if SYMBOLS[row] then symbol(48, oy, SYMBOLS[row], ramp) end
end

sprite:saveAs(app.params.out)
