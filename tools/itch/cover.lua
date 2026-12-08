-- Capa do itch.io (fatia 9b): 315x250 com a arte do jogo (Região, logo, blocos); o script
-- tools/itch/make_cover.ps1 amplia em 2x para 630x500.
-- Uso: Aseprite.exe -b --script-param root=<repo> --script-param out=<png> --script cover.lua

local root = app.params.root
local W, H = 315, 250
local sprite = Sprite(W, H, ColorMode.RGB)
local img = Image(W, H, ColorMode.RGB)

local function load(rel) return Image{ fromFile = root .. "/" .. rel } end

-- Fundo: as 3 camadas do Cinturão de Anéis, recortadas com o planeta à direita.
for _, layer in ipairs({ "far", "mid", "near" }) do
  local src = load("assets/regions/rings_" .. layer .. ".png")
  img:drawImage(src, Point(-300, -110))
end

-- Escurece um pouco embaixo para os blocos se destacarem.
for y = 150, H - 1 do
  local a = (y - 150) / (H - 150) * 0.55
  for x = 0, W - 1 do
    local c = Color(img:getPixel(x, y))
    img:drawPixel(x, y, Color{ r = c.red * (1 - a), g = c.green * (1 - a), b = c.blue * (1 - a), a = 255 })
  end
end

-- Faixa escura atrás do nome, para ler sobre o planeta.
for y = 58, 84 do
  local edge = math.min(y - 58, 84 - y)
  local a = math.min(1, edge / 4) * 0.6
  for x = 0, W - 1 do
    local c = Color(img:getPixel(x, y))
    img:drawPixel(x, y, Color{ r = c.red * (1 - a), g = c.green * (1 - a), b = c.blue * (1 - a), a = 255 })
  end
end

-- Logo centralizado em cima.
local logo = load("assets/sprites/logo.png")
img:drawImage(logo, Point((W - logo.width) // 2, 14))

-- Blocos do atlas (16 px; linha = Peça na ordem I O T S Z J L).
local atlas = load("assets/sprites/blocks.png")
local function block(kind, x, y)
  local cell = Image(atlas, Rectangle(0, kind * 16, 16, 16))
  img:drawImage(cell, Point(x, y))
end
local I, O, T, S, Z, J, L = 0, 1, 2, 3, 4, 5, 6
-- Pilha embaixo, com um poço para o I que cai.
local stack = {
  "ZZ.TTTJJ.LL.O.SS",
  "IIIIOOJLL.LLLOOS",
  "OOJJJLZZT.OOIIII",
}
local kinds = { I = I, O = O, T = T, S = S, Z = Z, J = J, L = L }
local x0 = (W - 16 * 16) // 2 + 1
for row, line in ipairs(stack) do
  for col = 1, #line do
    local ch = line:sub(col, col)
    if ch ~= "." then block(kinds[ch], x0 + (col - 1) * 16, H - (#stack - row + 1) * 16) end
  end
end
-- Peças caindo: um I em pé sobre o poço e um T girando.
for k = 0, 3 do block(I, x0 + 9 * 16, H - 3 * 16 - 64 - k * 16 + 8) end
block(T, x0 + 2 * 16, 120); block(T, x0 + 3 * 16, 120); block(T, x0 + 4 * 16, 120); block(T, x0 + 3 * 16, 104)
block(O, x0 + 13 * 16, 136); block(O, x0 + 14 * 16, 136); block(O, x0 + 13 * 16, 152); block(O, x0 + 14 * 16, 152)

sprite.cels[1].image = img
sprite:saveAs(app.params.out)
