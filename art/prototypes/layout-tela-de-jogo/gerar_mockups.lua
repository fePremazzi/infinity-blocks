-- PROTÓTIPO DESCARTÁVEL: mockups da tela de jogo do Infinity Blocks (ticket "Layout da tela de jogo em pixel art").
-- Rodar: Aseprite.exe -b --script-param out=<pasta> --script gerar_mockups.lua
local OUT = app.params["out"] or "."
local W, H = 640, 360

local function hex(h, a)
  return app.pixelColor.rgba(tonumber(h:sub(2,3),16), tonumber(h:sub(4,5),16), tonumber(h:sub(6,7),16), a or 255)
end

-- Paleta Endesga 32 (subconjunto usado)
local C = {
  ink = hex("#181425"), night = hex("#262b44"), slate = hex("#3a4466"), steel = hex("#5a6988"),
  mist = hex("#8b9bb4"), pale = hex("#c0cbdc"), white = hex("#ffffff"), cream = hex("#ead4aa"),
  deepblue = hex("#124e89"), plum = hex("#68386c"), rose = hex("#b55088"), teal = hex("#193c3e"),
}

-- Peças: base, luz, sombra
local P = {
  I = { hex("#2ce8f5"), hex("#ffffff"), hex("#0099db") },
  O = { hex("#fee761"), hex("#ffffff"), hex("#feae34") },
  T = { hex("#b55088"), hex("#f6757a"), hex("#68386c") },
  S = { hex("#63c74d"), hex("#fee761"), hex("#3e8948") },
  Z = { hex("#e43b44"), hex("#f6757a"), hex("#a22633") },
  J = { hex("#124e89"), hex("#0099db"), hex("#262b44") },
  L = { hex("#f77622"), hex("#feae34"), hex("#be4a2f") },
  G = { hex("#5a6988"), hex("#8b9bb4"), hex("#3a4466") }, -- Lixo
  F = { hex("#3a4466"), hex("#5a6988"), hex("#262b44") }, -- cristal da moldura
}

-- Símbolos do modo daltônico (6x6)
local SYM = {
  I = {"......","......","######","######","......","......"},
  O = {"######","#....#","#....#","#....#","#....#","######"},
  T = {"......","..##..",".####.","######","......","......"},
  S = {"..##..",".####.","######","######",".####.","..##.."},
  Z = {"##..##",".####.","..##..","..##..",".####.","##..##"},
  J = {"......","..##..",".####.",".####.","..##..","......"},
  L = {"..##..","..##..","######","######","..##..","..##.."},
}

-- Formas (orientação de spawn), coordenadas (col, linha) com linha para baixo
local SHAPE = {
  I = {{0,0},{1,0},{2,0},{3,0}}, O = {{0,0},{1,0},{0,1},{1,1}},
  T = {{1,0},{0,1},{1,1},{2,1}}, S = {{1,0},{2,0},{0,1},{1,1}},
  Z = {{0,0},{1,0},{1,1},{2,1}}, J = {{0,0},{0,1},{1,1},{2,1}},
  L = {{2,0},{0,1},{1,1},{2,1}},
}

local function px(img, x, y, c) if x >= 0 and y >= 0 and x < img.width and y < img.height then img:drawPixel(x, y, c) end end
local function rect(img, x, y, w, h, c) for j = y, y + h - 1 do for i = x, x + w - 1 do px(img, i, j, c) end end end

-- Fonte pixel 3x5
local FONT = {
  A={".#.","#.#","###","#.#","#.#"}, B={"##.","#.#","##.","#.#","##."}, C={".##","#..","#..","#..",".##"},
  D={"##.","#.#","#.#","#.#","##."}, E={"###","#..","##.","#..","###"}, F={"###","#..","##.","#..","#.."},
  G={".##","#..","#.#","#.#",".##"}, H={"#.#","#.#","###","#.#","#.#"}, I={"###",".#.",".#.",".#.","###"},
  J={"..#","..#","..#","#.#",".#."}, K={"#.#","#.#","##.","#.#","#.#"}, L={"#..","#..","#..","#..","###"},
  M={"#.#","###","###","#.#","#.#"}, N={"##.","#.#","#.#","#.#","#.#"}, O={".#.","#.#","#.#","#.#",".#."},
  P={"##.","#.#","##.","#..","#.."}, Q={".#.","#.#","#.#","##.",".##"}, R={"##.","#.#","##.","#.#","#.#"},
  S={".##","#..",".#.","..#","##."}, T={"###",".#.",".#.",".#.",".#."}, U={"#.#","#.#","#.#","#.#","###"},
  V={"#.#","#.#","#.#","#.#",".#."}, W={"#.#","#.#","###","###","#.#"}, X={"#.#","#.#",".#.","#.#","#.#"},
  Y={"#.#","#.#",".#.",".#.",".#."}, Z={"###","..#",".#.","#..","###"},
  ["0"]={"###","#.#","#.#","#.#","###"}, ["1"]={".#.","##.",".#.",".#.","###"}, ["2"]={"##.","..#",".#.","#..","###"},
  ["3"]={"##.","..#",".#.","..#","##."}, ["4"]={"#.#","#.#","###","..#","..#"}, ["5"]={"###","#..","##.","..#","##."},
  ["6"]={".##","#..","###","#.#","###"}, ["7"]={"###","..#",".#.",".#.",".#."}, ["8"]={"###","#.#","###","#.#","###"},
  ["9"]={"###","#.#","###","..#","##."}, [":"]={"...",".#.","...",".#.","..."}, ["."]={"...","...","...","...",".#."},
  [","]={"...","...","...",".#.","#.."}, ["-"]={"...","...","###","...","..."}, ["x"]={"...","#.#",".#.","#.#","..."},
}
local function textWidth(s, k) return (#s * 4 - 1) * k end
local function text(img, x, y, s, c, k, align)
  k = k or 1
  if align == "right" then x = x - textWidth(s, k) elseif align == "center" then x = x - textWidth(s, k) // 2 end
  for n = 1, #s do
    local g = FONT[s:sub(n, n)]
    if g then
      for r = 1, 5 do for q = 1, 3 do
        if g[r]:sub(q, q) == "#" then rect(img, x + (n-1)*4*k + (q-1)*k, y + (r-1)*k, k, k, c) end
      end end
    end
  end
end

-- Bloco "gema"
local function block(img, x, y, size, t, cb)
  local base, light, shadow = P[t][1], P[t][2], P[t][3]
  rect(img, x, y, size, size, C.ink)
  rect(img, x+1, y+1, size-2, size-2, base)
  rect(img, x+1, y+1, size-2, 1, light); rect(img, x+1, y+1, 1, size-2, light)
  rect(img, x+1, y+size-2, size-2, 1, shadow); rect(img, x+size-2, y+1, 1, size-2, shadow)
  if size >= 16 then
    rect(img, x+2, y+size-3, size-4, 1, shadow); rect(img, x+size-3, y+2, 1, size-4, shadow)
    px(img, x+3, y+3, C.white); px(img, x+4, y+3, C.white); px(img, x+3, y+4, C.white)
    if cb and SYM[t] then
      for r = 1, 6 do for q = 1, 6 do
        if SYM[t][r]:sub(q, q) == "#" then px(img, x+4+q, y+4+r, shadow) end
      end end
    end
  else
    px(img, x+2, y+2, C.white)
  end
end

local function piece(img, x, y, size, t, cb)
  for _, c in ipairs(SHAPE[t]) do block(img, x + c[1]*size, y + c[2]*size, size, t, cb) end
end
local function pieceBox(t) local w, h = 0, 0 for _, c in ipairs(SHAPE[t]) do w = math.max(w, c[1]+1); h = math.max(h, c[2]+1) end return w, h end
local function pieceCentered(img, cx, cy, size, t)
  local w, h = pieceBox(t)
  piece(img, cx - (w*size)//2, cy - (h*size)//2, size, t)
end

-- Moldura de cristal: anel de blocos de 8 px ao redor de uma área interna (múltiplos de 8)
local function crystalFrame(img, x, y, w, h)
  for i = x - 8, x + w, 8 do block(img, i, y - 8, 8, "F"); block(img, i, y + h, 8, "F") end
  for j = y, y + h - 8, 8 do block(img, x - 8, j, 8, "F"); block(img, x + w, j, 8, "F") end
end

-- Fundo: Região "Berçário Estelar" (nebulosa azul e lilás, estrelas)
local seed = 12345
local function rnd(n) seed = (seed * 1103515245 + 12345) % 2147483648; return seed % n end
local function background()
  local img = Image(W, H, ColorMode.RGB)
  for y = 0, H - 1 do
    local c = (y < 120) and C.ink or ((y < 260) and C.ink or C.ink)
    rect(img, 0, y, W, 1, c)
  end
  local function nebula(cx, cy, r, c1, c2)
    for y = cy - r, cy + r do for x = cx - r, cx + r do
      local d = ((x-cx)^2 + (y-cy)^2) / (r*r)
      if d < 0.35 then px(img, x, y, c2)
      elseif d < 0.7 then if (x + y) % 2 == 0 then px(img, x, y, c2) else px(img, x, y, c1) end
      elseif d < 1.0 then if (x % 2 == 0 and y % 2 == 0) then px(img, x, y, c1) end end
    end end
  end
  nebula(110, 90, 90, C.night, C.slate)
  nebula(150, 110, 45, C.slate, C.plum)
  nebula(540, 270, 110, C.night, C.deepblue)
  nebula(500, 250, 50, C.deepblue, C.plum)
  nebula(560, 60, 50, C.night, C.night)
  for _ = 1, 220 do px(img, rnd(W), rnd(H), (rnd(5) == 0) and C.pale or C.steel) end
  for _ = 1, 14 do
    local x, y = rnd(W), rnd(H)
    px(img, x, y, C.white); px(img, x-1, y, C.mist); px(img, x+1, y, C.mist); px(img, x, y-1, C.mist); px(img, x, y+1, C.mist)
  end
  return img
end

-- Estado de exemplo do Tabuleiro (linha 0 no topo, 20 visíveis)
local STACK = {
  [15] = "......I...",
  [16] = "S.....I...",
  [17] = "SS.OO.IZ..",
  [18] = "LS.OOJIZZ.",
  [19] = "LLLTTTJJZ.",
}
local FALL = { t = "T", col = 3, row = 8 }
local GHOST_ROW = 15

local function drawBoard(panel, pieces, bx, by)
  -- painel escuro semitransparente + grade sutil
  rect(panel, bx, by - 3, 160, 323, hex("#181425", 215))
  for r = 0, 20 do for c = 0, 10 do px(panel, bx + c*16, by + r*16, hex("#3a4466", 160)) end end
  -- pilha
  for r, line in pairs(STACK) do
    for c = 1, 10 do
      local t = line:sub(c, c)
      if t ~= "." then block(pieces, bx + (c-1)*16, by + r*16, 16, t) end
    end
  end
  -- ghost: contorno de 1 px na cor da Peça, interior quase transparente
  local set = {}
  for _, s in ipairs(SHAPE[FALL.t]) do set[(s[1]) .. "," .. (s[2])] = true end
  local base = P[FALL.t][1]
  for _, s in ipairs(SHAPE[FALL.t]) do
    local x, y = bx + (FALL.col + s[1]) * 16, by + (GHOST_ROW + s[2]) * 16
    rect(pieces, x, y, 16, 16, hex("#b55088", 40))
    if not set[s[1] .. "," .. (s[2]-1)] then rect(pieces, x, y, 16, 1, base) end
    if not set[s[1] .. "," .. (s[2]+1)] then rect(pieces, x, y+15, 16, 1, base) end
    if not set[(s[1]-1) .. "," .. s[2]] then rect(pieces, x, y, 1, 16, base) end
    if not set[(s[1]+1) .. "," .. s[2]] then rect(pieces, x+15, y, 1, 16, base) end
  end
  -- Peça caindo
  piece(pieces, bx + FALL.col*16, by + FALL.row*16, 16, FALL.t)
  -- faixa da 21ª linha (3 px): um pedaço de Peça aparecendo
  rect(pieces, bx + 4*16 + 1, by - 3, 14, 2, P.Z[1])
end

local function makeSprite(name, draw)
  local spr = Sprite(W, H, ColorMode.RGB)
  local bg = background()
  local panel = Image(W, H, ColorMode.RGB)
  local frames = Image(W, H, ColorMode.RGB)
  local pieces = Image(W, H, ColorMode.RGB)
  local hud = Image(W, H, ColorMode.RGB)
  draw(panel, frames, pieces, hud)
  local l1 = spr.layers[1]; l1.name = "fundo"
  spr:newCel(l1, 1, bg, Point(0, 0))
  for _, pair in ipairs({{"paineis", panel}, {"molduras", frames}, {"pecas", pieces}, {"hud", hud}}) do
    local l = spr:newLayer(); l.name = pair[1]
    spr:newCel(l, 1, pair[2], Point(0, 0))
  end
  spr:saveAs(OUT .. "/" .. name .. ".aseprite")
  spr:saveCopyAs(OUT .. "/" .. name .. ".png")
  local flat = Image(spr)
  local big = Image(W*2, H*2, ColorMode.RGB)
  for y = 0, H-1 do for x = 0, W-1 do local c = flat:getPixel(x, y)
    big:drawPixel(x*2, y*2, c); big:drawPixel(x*2+1, y*2, c); big:drawPixel(x*2, y*2+1, c); big:drawPixel(x*2+1, y*2+1, c) end end
  big:saveAs(OUT .. "/" .. name .. "@2x.png")
  spr:close()
end

local LABEL, VALUE, ACCENT = C.mist, C.cream, hex("#feae34")
local NEXT = {"I", "L", "S", "J", "O"}

local function stat(hud, x, y, label, value, align, k)
  text(hud, x, y, label, LABEL, 1, align)
  text(hud, x, y + 8, value, VALUE, k or 2, align)
end

local function panelFill(panel, x, y, w, h) rect(panel, x, y, w, h, hex("#181425", 200)) end

-- Variante A: clássico centrado (hold à esquerda, next à direita, estatísticas sob o hold)
makeSprite("variante-a-classico-centrado", function(panel, frames, pieces, hud)
  local bx, by = 240, 24
  drawBoard(panel, pieces, bx, by)
  crystalFrame(frames, bx, by - 8, 160, 328)
  -- hold
  panelFill(panel, 160, 16, 56, 48); crystalFrame(frames, 160, 16, 56, 48)
  text(hud, 188, 20, "HOLD", LABEL, 1, "center"); pieceCentered(pieces, 188, 44, 8, "Z")
  -- next
  panelFill(panel, 424, 16, 56, 160); crystalFrame(frames, 424, 16, 56, 160)
  text(hud, 452, 20, "NEXT", LABEL, 1, "center")
  for i, t in ipairs(NEXT) do pieceCentered(pieces, 452, 44 + (i-1)*28, 8, t) end
  -- estatísticas
  local sx = 216
  stat(hud, sx, 96, "SCORE", "12,450", "right")
  stat(hud, sx, 132, "LEVEL", "4", "right")
  stat(hud, sx, 168, "LINES", "37", "right")
  stat(hud, sx, 204, "TIME", "3:41.27", "right")
  -- texto de ação efêmero
  text(hud, sx, 270, "T-SPIN", ACCENT, 2, "right")
  text(hud, sx, 284, "DOUBLE", ACCENT, 2, "right")
  text(hud, sx, 302, "B2B x2", VALUE, 1, "right")
  text(hud, 452, 200, "MARATONA", LABEL, 1, "center")
end)

-- Variante B: coluna única à direita (Tabuleiro deslocado à esquerda; hold, next e números juntos)
makeSprite("variante-b-coluna-lateral", function(panel, frames, pieces, hud)
  local bx, by = 168, 24
  drawBoard(panel, pieces, bx, by)
  crystalFrame(frames, bx, by - 8, 160, 328)
  -- coluna direita: hold e next lado a lado, números embaixo
  panelFill(panel, 352, 16, 48, 40); crystalFrame(frames, 352, 16, 48, 40)
  text(hud, 376, 20, "HOLD", LABEL, 1, "center"); pieceCentered(pieces, 376, 40, 8, "Z")
  panelFill(panel, 416, 16, 168, 40); crystalFrame(frames, 416, 16, 168, 40)
  text(hud, 422, 20, "NEXT", LABEL, 1)
  for i, t in ipairs(NEXT) do pieceCentered(pieces, 434 + (i-1)*32, 40, 8, t) end
  panelFill(panel, 352, 80, 232, 112); crystalFrame(frames, 352, 80, 232, 112)
  stat(hud, 362, 88, "SCORE", "12,450", nil, 3)
  stat(hud, 362, 128, "LEVEL", "4"); stat(hud, 432, 128, "LINES", "37"); stat(hud, 502, 128, "TIME", "3:41.27")
  stat(hud, 362, 162, "PIECES", "96"); stat(hud, 432, 162, "PPS", "1.84")
  -- lateral esquerda: nome da Região e do modo, texto de ação
  text(hud, 80, 40, "MARATONA", LABEL, 1, "center")
  text(hud, 80, 52, "BERCARIO", VALUE, 2, "center")
  text(hud, 80, 66, "ESTELAR", VALUE, 2, "center")
  text(hud, 80, 250, "T-SPIN", ACCENT, 2, "center")
  text(hud, 80, 264, "DOUBLE", ACCENT, 2, "center")
  text(hud, 80, 282, "B2B x2", VALUE, 1, "center")
end)

-- Variante C: centrado com destaque (próxima Peça grande, pontuação gigante à direita, hold e números à esquerda)
makeSprite("variante-c-destaque", function(panel, frames, pieces, hud)
  local bx, by = 240, 24
  drawBoard(panel, pieces, bx, by)
  crystalFrame(frames, bx, by - 8, 160, 328)
  -- next: a 1ª em 16 px, as outras em 8 px
  panelFill(panel, 424, 16, 80, 56); crystalFrame(frames, 424, 16, 80, 56)
  text(hud, 430, 20, "NEXT", LABEL, 1); pieceCentered(pieces, 464, 48, 16, NEXT[1])
  panelFill(panel, 424, 88, 80, 104); crystalFrame(frames, 424, 88, 80, 104)
  for i = 2, 5 do pieceCentered(pieces, 464, 100 + (i-2)*24, 8, NEXT[i]) end
  text(hud, 424, 220, "SCORE", LABEL, 1)
  text(hud, 424, 230, "12,450", VALUE, 3)
  -- hold e números à esquerda
  panelFill(panel, 152, 16, 64, 48); crystalFrame(frames, 152, 16, 64, 48)
  text(hud, 158, 20, "HOLD", LABEL, 1); pieceCentered(pieces, 184, 44, 8, "Z")
  stat(hud, 216, 96, "LEVEL", "4", "right", 3)
  stat(hud, 216, 136, "LINES", "37", "right", 3)
  stat(hud, 216, 176, "TIME", "3:41.27", "right", 2)
  text(hud, 216, 270, "T-SPIN DOUBLE", ACCENT, 1, "right")
  text(hud, 216, 280, "B2B x2", VALUE, 1, "right")
end)

-- Folha de Peças: linha 1 normal 16 px, linha 2 daltônico, linha 3 em 8 px, linha 4 ghost
do
  local order = {"I", "O", "T", "S", "Z", "J", "L", "G"}
  local SW, SH = 8 * 24 + 8, 4 * 24 + 8
  local spr = Sprite(SW, SH, ColorMode.RGB)
  local img = Image(SW, SH, ColorMode.RGB)
  rect(img, 0, 0, SW, SH, C.ink)
  for i, t in ipairs(order) do
    local x = 8 + (i-1)*24
    block(img, x, 8, 16, t)
    block(img, x, 32, 16, t, true)
    block(img, x + 4, 60, 8, t)
    if t ~= "G" then
      local base = P[t][1]
      rect(img, x, 80, 16, 16, hex("#221c33"))
      rect(img, x, 80, 16, 1, base); rect(img, x, 95, 16, 1, base); rect(img, x, 80, 1, 16, base); rect(img, x+15, 80, 1, 16, base)
    end
  end
  local l = spr.layers[1]; l.name = "pecas"
  spr:newCel(l, 1, img, Point(0, 0))
  spr:saveAs(OUT .. "/pecas.aseprite")
  local big = Image(SW*4, SH*4, ColorMode.RGB)
  for y = 0, SH-1 do for x = 0, SW-1 do local c = img:getPixel(x, y)
    for dy = 0, 3 do for dx = 0, 3 do big:drawPixel(x*4+dx, y*4+dy, c) end end end end
  big:saveAs(OUT .. "/pecas@4x.png")
  spr:close()
end
