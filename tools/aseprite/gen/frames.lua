-- Gera art/frames/frames.aseprite (96x48): molduras de cristal em 9-slice.
--   (0,0)   48x32  Tabuleiro: laterais e fundo de 16 px, sem borda em cima (as Peças nascem acima)
--   (48,0)  24x24  painel (hold e próximas): borda de 8 px, centro vazio
--   (72,0)  12x12  botão normal      (84,0)  12x12 botão em foco
--   (72,12) 12x12  botão desabilitado (84,12) 12x12 botão pressionado
-- Uso: Aseprite.exe -b --script-param out=<arquivo> --script frames.lua

local function rgb(hex, a)
  return Color{ r=tonumber(hex:sub(1,2),16), g=tonumber(hex:sub(3,4),16), b=tonumber(hex:sub(5,6),16), a=a or 255 }
end

local OUTLINE, EDGE, BODY, FACET, SPARK = rgb("181425"), rgb("c0cbdc"), rgb("3a4466"), rgb("5a6988"), rgb("8b9bb4")

local sprite = Sprite(96, 48, ColorMode.RGB)
local img = sprite.cels[1].image
local function px(x, y, c) img:drawPixel(x, y, c) end

-- Cor de uma faixa de cristal de largura w: d vai de 0 (lado de fora) a w-1 (lado de dentro);
-- t corre ao longo da faixa e desenha as facetas diagonais.
local function band(d, t, w)
  if d == 0 or d == w - 1 then return OUTLINE end
  if d == 1 then return EDGE end
  if d == w - 2 then return FACET end
  local k = (t + d) % w
  if k == 0 and d > 2 and d < w - 3 then return SPARK end
  if k < 3 then return FACET end
  return BODY
end

-- Tabuleiro: colunas de 16 px nas laterais (x 0-15 e 32-47) e fundo de 16 px (y 16-31).
for y = 0, 31 do
  for x = 0, 47 do
    local left, right, bottom = x < 16, x >= 32, y >= 16
    local d, t = nil, nil
    if bottom and (left or right) then
      -- canto: a faixa que estiver mais perto da borda de fora manda
      local dx = left and x or (47 - x)
      local dy = 31 - y
      if dx < dy then d, t = dx, y else d, t = dy, x end
    elseif left then d, t = x, y
    elseif right then d, t = 47 - x, y
    elseif bottom then d, t = 31 - y, x
    end
    if d then px(x, y, band(d, t, 16)) end
  end
end

-- Painel: borda de 8 px nos quatro lados.
for y = 0, 23 do
  for x = 0, 23 do
    local d = math.min(x, y, 23 - x, 23 - y)
    if d < 8 then
      local t = (math.min(x, 23 - x) == d) and y or x
      px(48 + x, y, band(d, t, 8))
    end
  end
end

-- Botões: borda de vitral de 4 px e centro preenchido.
local function button(ox, oy, edge, body, line, fill)
  for y = 0, 11 do
    for x = 0, 11 do
      local d = math.min(x, y, 11 - x, 11 - y)
      local c = fill
      if d == 0 then c = OUTLINE
      elseif d == 1 then c = edge
      elseif d == 2 then c = body
      elseif d == 3 then c = line end
      px(ox + x, oy + y, c)
    end
  end
end
button(72, 0, FACET, BODY, rgb("262b44"), rgb("181425", 235))
button(84, 0, rgb("ffffff"), SPARK, FACET, rgb("262b44", 245))
button(72, 12, BODY, rgb("262b44"), rgb("262b44"), rgb("181425", 160))
button(84, 12, rgb("2ce8f5"), rgb("0099db"), FACET, rgb("124e89", 245))

sprite:saveAs(app.params.out)
