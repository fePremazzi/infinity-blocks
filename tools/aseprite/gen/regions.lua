-- Gera art/regions/<id>.aseprite (640x360, 3 camadas: far, mid, near) para as 6 Regiões.
-- Tudo emenda na horizontal (o parallax rola em x e dá a volta). Cores da Endesga 32.
-- Uso: Aseprite.exe -b --script-param out=<pasta art/regions> --script regions.lua

local W, H = 640, 360

local function rgb(hex, a)
  return Color{ r=tonumber(hex:sub(1,2),16), g=tonumber(hex:sub(3,4),16), b=tonumber(hex:sub(5,6),16), a=a or 255 }
end

-- Ruído de valor que dá a volta em x (período W), com oitavas.
local function hash(ix, iy, seed)
  local n = (ix * 374761393 + iy * 668265263 + seed * 1442695041) & 0xffffffff
  n = ((n ~ (n >> 13)) * 1274126177) & 0xffffffff
  return ((n ~ (n >> 16)) & 0xffff) / 65535
end

local function smooth(t) return t * t * (3 - 2 * t) end

local function value_noise(x, y, cell, seed)
  local period = W // cell
  local gx, gy = x / cell, y / cell
  local x0, y0 = math.floor(gx), math.floor(gy)
  local fx, fy = smooth(gx - x0), smooth(gy - y0)
  local function at(ix, iy) return hash(ix % period, iy, seed) end
  local a = at(x0, y0) + (at(x0 + 1, y0) - at(x0, y0)) * fx
  local b = at(x0, y0 + 1) + (at(x0 + 1, y0 + 1) - at(x0, y0 + 1)) * fx
  return a + (b - a) * fy
end

local function fbm(x, y, seed)
  local total, amp, norm = 0, 1, 0
  for _, cell in ipairs({ 160, 80, 40, 20 }) do
    total = total + value_noise(x, y, cell, seed) * amp
    norm = norm + amp
    amp = amp * 0.5
  end
  return total / norm
end

-- Bayer 4x4 para o pontilhado entre os tons de uma rampa.
local BAYER = { 0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5 }
local function dither(x, y) return (BAYER[(y % 4) * 4 + (x % 4) + 1] + 0.5) / 16 end

-- Escolhe um tom da rampa para um valor v de 0 a 1 (com pontilhado); nil abaixo do limiar.
local function ramp_color(ramp, v, x, y, threshold)
  if v < threshold then return nil end
  local t = (v - threshold) / (1 - threshold) * #ramp
  local i = math.floor(t + dither(x, y) - 0.5) + 1
  if i < 1 then return nil end
  return ramp[math.min(i, #ramp)]
end

-- Camadas ------------------------------------------------------------------------------------

local function new_region(name)
  local sprite = Sprite(W, H, ColorMode.RGB)
  local far = sprite.layers[1]
  far.name = "far"
  local mid = sprite:newLayer(); mid.name = "mid"
  local near = sprite:newLayer(); near.name = "near"
  local cels = {}
  for _, layer in ipairs({ far, mid, near }) do
    local cel = layer.cels[1] or sprite:newCel(layer, 1)
    cels[layer.name] = cel
  end
  return sprite, cels
end

local function image_of(cel)
  local img = Image(W, H, ColorMode.RGB)
  return img
end

-- Fundo escuro com degradê vertical pontilhado e estrelas (1 px, algumas em cruz).
local function starfield(img, top, bottom, star_colors, density, seed)
  local c_top, c_bottom = rgb(top), rgb(bottom)
  for y = 0, H - 1 do
    local t = y / (H - 1)
    for x = 0, W - 1 do
      img:drawPixel(x, y, (t > dither(x, y) * 0.9 + 0.05) and c_bottom or c_top)
    end
  end
  for i = 1, density do
    local x = math.floor(hash(i, 1, seed) * W)
    local y = math.floor(hash(i, 2, seed) * H)
    local c = rgb(star_colors[1 + math.floor(hash(i, 3, seed) * #star_colors) % #star_colors])
    img:drawPixel(x, y, c)
    if hash(i, 4, seed) > 0.93 then
      img:drawPixel((x + 1) % W, y, c); img:drawPixel((x - 1) % W, y, c)
      if y > 0 then img:drawPixel(x, y - 1, c) end
      if y < H - 1 then img:drawPixel(x, y + 1, c) end
    end
  end
end

-- Nebulosa: fbm com rampa e transparência abaixo do limiar.
local function nebula(img, ramp_hex, threshold, seed, stretch_y)
  local ramp = {}
  for i, h in ipairs(ramp_hex) do ramp[i] = rgb(h) end
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      local v = fbm(x, y * (stretch_y or 1), seed)
      local c = ramp_color(ramp, v, x, y, threshold)
      if c then img:drawPixel(x, y, c) end
    end
  end
end

local function disc(img, cx, cy, r, color_at)
  for y = math.max(0, cy - r), math.min(H - 1, cy + r) do
    for x = cx - r, cx + r do
      local dx, dy = x - cx, y - cy
      local d2 = dx * dx + dy * dy
      if d2 <= r * r then
        local c = color_at(dx, dy, math.sqrt(d2) / r, x, y)
        if c then img:drawPixel(x % W, y, c) end
      end
    end
  end
end

-- Elipse (anel) de espessura th; front=true desenha só a metade de baixo (passa na frente).
local function ring(img, cx, cy, rx, ry, th, colors, half)
  for y = math.max(0, cy - ry - th), math.min(H - 1, cy + ry + th) do
    for x = cx - rx - th, cx + rx + th do
      local dx, dy = (x - cx) / rx, (y - cy) / ry
      local d = math.sqrt(dx * dx + dy * dy)
      local band = (d - 1) * rx / th
      if band >= -1 and band <= 1 and (half == nil or (half == "front" and y >= cy) or (half == "back" and y < cy)) then
        local i = math.floor((band + 1) / 2 * #colors + dither(x, y) * 0.5) + 1
        img:drawPixel(x % W, y, rgb(colors[math.max(1, math.min(#colors, i))]))
      end
    end
  end
end

-- Regiões -------------------------------------------------------------------------------------

local REGIONS = {}

REGIONS.nursery = function(far, mid, near)
  starfield(far, "0b0a14", "181425", { "c0cbdc", "8b9bb4", "ffffff", "2ce8f5" }, 520, 11)
  nebula(mid, { "262b44", "124e89", "68386c", "5a6988", "b55088" }, 0.52, 21)
  -- aglomerados de estrelas jovens com halo
  for i, s in ipairs({ { 120, 90 }, { 470, 250 }, { 300, 60 } }) do
    disc(near, s[1], s[2], 7, function(_, _, d, x, y)
      if d < 0.25 then return rgb("ffffff") end
      if d < 0.55 then return rgb("2ce8f5") end
      if dither(x, y) > d then return rgb("0099db") end
    end)
  end
end

REGIONS.rings = function(far, mid, near)
  starfield(far, "0b0a14", "1a1018", { "ead4aa", "e4a672", "c0cbdc" }, 420, 12)
  nebula(mid, { "3e2731", "733e39", "b86f50" }, 0.6, 22, 2.2)
  local cx, cy, r = 470, 250, 92
  ring(near, cx, cy, 160, 34, 7, { "733e39", "c28569", "e4a672", "ead4aa", "c28569" }, "back")
  disc(near, cx, cy, r, function(dx, dy, d, x, y)
    local band = math.floor((dy + r) / 11) % 4
    local tones = { "be4a2f", "d77643", "e4a672", "d77643" }
    local c = tones[band + 1]
    if dx + dy * 0.6 > r * 0.55 + dither(x, y) * 14 then c = "733e39" end -- sombra
    if d > 0.94 then c = "3e2731" end
    return rgb(c)
  end)
  ring(near, cx, cy, 160, 34, 7, { "733e39", "c28569", "e4a672", "ead4aa", "c28569" }, "front")
end

REGIONS.fractal = function(far, mid, near)
  starfield(far, "0b0a14", "0f1a1c", { "2ce8f5", "c0cbdc", "63c74d" }, 380, 13)
  -- tapete de Sierpinski que se repete pela tela, apagado
  local c1, c2 = rgb("193c3e"), rgb("265c42")
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      local a, b, hole = x, y, false
      for _ = 1, 4 do
        if a % 3 == 1 and b % 3 == 1 then hole = true break end
        a, b = a // 3, b // 3
      end
      if not hole and (x // 27 + y // 27) % 2 == 0 and dither(x, y) > 0.55 then mid:drawPixel(x, y, ((x // 9) % 2 == 0) and c1 or c2) end
    end
  end
  -- losangos aninhados (∞ fractal) em verde-água
  for _, cx in ipairs({ 160, 480 }) do
    for k = 0, 5 do
      local r = 80 // (2 ^ (k * 0.6)) + 6
      local col = ({ "3e8948", "0099db", "2ce8f5", "63c74d", "2ce8f5", "ffffff" })[k + 1]
      for t = -r, r do
        local s = r - math.abs(t)
        for _, p in ipairs({ { cx + t, 180 - s }, { cx + t, 180 + s } }) do
          near:drawPixel(p[1] % W, p[2], rgb(col))
        end
      end
    end
  end
end

REGIONS.supernova = function(far, mid, near)
  starfield(far, "0b0a14", "1e0d10", { "fee761", "feae34", "ffffff" }, 460, 14)
  nebula(mid, { "3e2731", "a22633", "e43b44", "f77622", "feae34" }, 0.48, 24)
  local cx, cy = 200, 170
  -- casca da explosão e raios
  ring(near, cx, cy, 120, 120, 4, { "a22633", "e43b44", "f77622" })
  for i = 0, 15 do
    local ang = i * math.pi / 8
    for d = 14, 70 + (i % 2) * 30 do
      local x = math.floor(cx + math.cos(ang) * d + 0.5)
      local y = math.floor(cy + math.sin(ang) * d + 0.5)
      if y >= 0 and y < H and dither(x, y) < 1 - d / 110 then near:drawPixel(x % W, y, rgb(d < 40 and "fee761" or "f77622")) end
    end
  end
  disc(near, cx, cy, 16, function(_, _, d)
    if d < 0.5 then return rgb("ffffff") end
    if d < 0.8 then return rgb("fee761") end
    return rgb("feae34")
  end)
end

REGIONS.horizon = function(far, mid, near)
  starfield(far, "050409", "0b0a14", { "c0cbdc", "b55088", "8b9bb4" }, 360, 15)
  nebula(mid, { "181425", "3e2731", "68386c" }, 0.5, 25)
  local cx, cy = 430, 160
  ring(near, cx, cy, 120, 26, 8, { "68386c", "b55088", "f6757a", "feae34", "b55088" }, "back")
  disc(near, cx, cy, 44, function(_, _, d)
    if d > 0.92 then return rgb("f6757a") end -- anel de fótons
    return rgb("050409")
  end)
  ring(near, cx, cy, 120, 26, 8, { "68386c", "b55088", "f6757a", "feae34", "b55088" }, "front")
end

REGIONS.drift = function(far, mid, near)
  starfield(far, "0b0a14", "10101c", { "c0cbdc", "8b9bb4" }, 260, 16)
  nebula(mid, { "181425", "262b44" }, 0.58, 26)
  -- poeira esparsa
  for i = 1, 40 do
    near:drawPixel(math.floor(hash(i, 7, 16) * W), math.floor(hash(i, 8, 16) * H), rgb("5a6988"))
  end
end

-- Gera os 6 arquivos --------------------------------------------------------------------------

local ORDER = { "nursery", "rings", "fractal", "supernova", "horizon", "drift" }
for _, id in ipairs(ORDER) do
  local sprite, cels = new_region(id)
  local imgs = { far = Image(W, H, ColorMode.RGB), mid = Image(W, H, ColorMode.RGB), near = Image(W, H, ColorMode.RGB) }
  REGIONS[id](imgs.far, imgs.mid, imgs.near)
  for name, cel in pairs(cels) do cel.image = imgs[name] end
  sprite:saveAs(app.fs.joinPath(app.params.out, id .. ".aseprite"))
  sprite:close()
end
