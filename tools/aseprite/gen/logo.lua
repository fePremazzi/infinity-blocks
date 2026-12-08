-- Gera o logo (art/logo/logo.aseprite, 200x80) ou o ícone (art/icons/icon.aseprite, 64x64).
-- Logo: o ∞ de blocos (gemas de 8 px nas cores das 7 Peças) e "INFINITY BLOCKS" em letras de
-- pixel desenhadas à mão (5x7 em dobro), com o degradê de cristal das molduras.
-- Ícone: só o ∞ de blocos sobre um quadrado escuro com borda de cristal.
-- Ícone pequeno (size=16|32|48): os tamanhos do .ico desenhados no próprio tamanho, sem reduzir o
-- de 64 (o 256 é o de 64 em ×4). Em 16, cada célula do ∞ é 1 px; em 32, 2 px; em 48, 4 px.
-- Uso: Aseprite.exe -b --script-param out=<arquivo> --script-param kind=logo|icon [--script-param size=N] --script logo.lua

local function rgb(hex)
  return Color{ r=tonumber(hex:sub(1,2),16), g=tonumber(hex:sub(3,4),16), b=tonumber(hex:sub(5,6),16), a=255 }
end

-- Rampas das Peças (as mesmas de blocks.lua): contorno, sombra, base, luz.
local RAMPS = {
  { "124e89", "0099db", "2ce8f5", "9cf6fb" }, { "be4a2f", "feae34", "fee761", "fff6b0" },
  { "3b2665", "5a3d9a", "9a6bd6", "c5a8ef" }, { "265c42", "3e8948", "63c74d", "a6e58a" },
  { "3e2731", "a22633", "e43b44", "f6757a" }, { "0e2f5c", "124e89", "3d7be0", "8db4f2" },
  { "733e39", "be4a2f", "f77622", "feae34" },
}

-- ∞ em células: dois laços cujos lados de dentro descem em diagonal e se cruzam no centro.
local INFINITY = {
  ".###...###.",
  "#...#.#...#",
  "#....#....#",
  "#...#.#...#",
  ".###...###.",
}

local LETTERS = {
  I = { "#####", "..#..", "..#..", "..#..", "..#..", "..#..", "#####" },
  N = { "#...#", "##..#", "#.#.#", "#.#.#", "#..##", "#...#", "#...#" },
  F = { "#####", "#....", "#....", "####.", "#....", "#....", "#...." },
  T = { "#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.." },
  Y = { "#...#", "#...#", ".#.#.", "..#..", "..#..", "..#..", "..#.." },
  B = { "####.", "#...#", "#...#", "####.", "#...#", "#...#", "####." },
  L = { "#....", "#....", "#....", "#....", "#....", "#....", "#####" },
  O = { ".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###." },
  C = { ".####", "#....", "#....", "#....", "#....", "#....", ".####" },
  K = { "#...#", "#..#.", "#.#..", "##...", "#.#..", "#..#.", "#...#" },
  S = { ".####", "#....", "#....", ".###.", "....#", "....#", "####." },
  [" "] = { ".....", ".....", ".....", ".....", ".....", ".....", "....." },
}

local kind = app.params.kind or "logo"
local size = tonumber(app.params.size or "64")
local W, H = 200, 80
if kind == "icon" then W, H = size, size end
local sprite = Sprite(W, H, ColorMode.RGB)
local img = sprite.cels[1].image
local function px(x, y, c) if x >= 0 and y >= 0 and x < W and y < H then img:drawPixel(x, y, c) end end
local function rect(x0, y0, w, h, c) for y = y0, y0 + h - 1 do for x = x0, x0 + w - 1 do px(x, y, c) end end end

local function gem(ox, oy, size, ramp)
  if size < 4 then
    -- pequena demais para contorno e brilho: só a cor da Peça
    rect(ox, oy, size, size, rgb(ramp[3]))
    return
  end
  if size < 6 then
    -- chanfro simples: a cor da Peça, luz em cima à esquerda e sombra embaixo à direita
    rect(ox, oy, size, size, rgb(ramp[3]))
    rect(ox, oy, size - 1, 1, rgb(ramp[4]))
    rect(ox, oy, 1, size - 1, rgb(ramp[4]))
    rect(ox + 1, oy + size - 1, size - 1, 1, rgb(ramp[2]))
    rect(ox + size - 1, oy + 1, 1, size - 1, rgb(ramp[2]))
    return
  end
  rect(ox, oy, size, size, rgb(ramp[1]))
  rect(ox + 1, oy + 1, size - 2, size - 2, rgb(ramp[2]))
  rect(ox + 1, oy + 1, size - 3, size - 3, rgb(ramp[4]))
  rect(ox + 2, oy + 2, size - 4, size - 4, rgb(ramp[3]))
  px(ox + 2, oy + 2, rgb("ffffff"))
end

-- ∞ de gemas; as cores percorrem as 7 Peças ao longo das células.
local function infinity(ox, oy, cell)
  local n = 0
  for y, row in ipairs(INFINITY) do
    for x = 1, #row do
      if row:sub(x, x) == "#" then
        gem(ox + (x - 1) * cell, oy + (y - 1) * cell, cell, RAMPS[n % 7 + 1])
        n = n + 1
      end
    end
  end
end

-- Letras em dobro com degradê de cristal (claro em cima, escuro embaixo) e contorno escuro.
local GRADIENT = { "ffffff", "ffffff", "c0cbdc", "c0cbdc", "c0cbdc", "8b9bb4", "8b9bb4", "8b9bb4", "8b9bb4", "5a6988", "5a6988", "5a6988", "3a4466", "3a4466" }
local function text(str, ox, oy)
  local outline = rgb("181425")
  local x = ox
  for ch in str:gmatch(".") do
    local g = LETTERS[ch]
    -- contorno primeiro, depois o corpo
    for pass = 1, 2 do
      for gy = 1, 7 do
        for gx = 1, 5 do
          if g[gy]:sub(gx, gx) == "#" then
            local bx, by = x + (gx - 1) * 2, oy + (gy - 1) * 2
            if pass == 1 then rect(bx - 1, by - 1, 4, 4, outline)
            else
              rect(bx, by, 2, 1, rgb(GRADIENT[(gy - 1) * 2 + 1]))
              rect(bx, by + 1, 2, 1, rgb(GRADIENT[(gy - 1) * 2 + 2]))
            end
          end
        end
      end
    end
    x = x + 12
  end
end

if kind == "logo" then
  infinity(56, 0, 8)
  text("INFINITY BLOCKS", 11, 52)
elseif size == 64 then
  -- fundo escuro com borda de cristal de 2 px
  rect(0, 0, W, H, rgb("181425"))
  rect(1, 1, W - 2, H - 2, rgb("c0cbdc"))
  rect(2, 2, W - 4, H - 4, rgb("0b0a14"))
  infinity(4, 19, 5)
else
  local cell = ({ [16] = 1, [32] = 2, [48] = 4 })[size]
  local border = size >= 32 and 1 or 0
  rect(0, 0, W, H, rgb("0b0a14"))
  if border > 0 then
    rect(0, 0, W, 1, rgb("c0cbdc")); rect(0, H - 1, W, 1, rgb("c0cbdc"))
    rect(0, 0, 1, H, rgb("c0cbdc")); rect(W - 1, 0, 1, H, rgb("c0cbdc"))
  end
  infinity((W - 11 * cell) // 2, (H - 5 * cell) // 2, cell)
end

sprite:saveAs(app.params.out)
