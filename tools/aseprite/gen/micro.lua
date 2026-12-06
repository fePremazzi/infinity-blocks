-- Gera art/fonts/micro.aseprite: a fonte Micro (ticket 18), só maiúsculas, números e símbolos.
-- Célula 4x8: glifo 3x7 (2 linhas de acento + 5 de corpo) + 1 px de espaço; a cedilha usa a 8ª linha.
-- Grade de 16 colunas na ordem de CHARS; a importação no Godot (Image Font) usa a mesma ordem,
-- gravada em assets/fonts/micro_chars.txt.
-- Uso: Aseprite.exe -b --script-param out=<arquivo> --script micro.lua

local CHARS = " ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.,:;-+×/%#!?()'←→↑↓◄►ÁÂÃÀÉÊÍÓÔÕÚÇ"

local BODY = {
  [" "] = { "...", "...", "...", "...", "..." },
  A = { ".#.", "#.#", "###", "#.#", "#.#" }, B = { "##.", "#.#", "##.", "#.#", "##." },
  C = { ".##", "#..", "#..", "#..", ".##" }, D = { "##.", "#.#", "#.#", "#.#", "##." },
  E = { "###", "#..", "##.", "#..", "###" }, F = { "###", "#..", "##.", "#..", "#.." },
  G = { ".##", "#..", "#.#", "#.#", ".##" }, H = { "#.#", "#.#", "###", "#.#", "#.#" },
  I = { "###", ".#.", ".#.", ".#.", "###" }, J = { "..#", "..#", "..#", "#.#", ".#." },
  K = { "#.#", "#.#", "##.", "#.#", "#.#" }, L = { "#..", "#..", "#..", "#..", "###" },
  M = { "#.#", "###", "###", "#.#", "#.#" }, N = { "##.", "#.#", "#.#", "#.#", "#.#" },
  O = { ".#.", "#.#", "#.#", "#.#", ".#." }, P = { "##.", "#.#", "##.", "#..", "#.." },
  Q = { ".#.", "#.#", "#.#", "##.", ".##" }, R = { "##.", "#.#", "##.", "#.#", "#.#" },
  S = { ".##", "#..", ".#.", "..#", "##." }, T = { "###", ".#.", ".#.", ".#.", ".#." },
  U = { "#.#", "#.#", "#.#", "#.#", "###" }, V = { "#.#", "#.#", "#.#", "#.#", ".#." },
  W = { "#.#", "#.#", "###", "###", "#.#" }, X = { "#.#", "#.#", ".#.", "#.#", "#.#" },
  Y = { "#.#", "#.#", ".#.", ".#.", ".#." }, Z = { "###", "..#", ".#.", "#..", "###" },
  ["0"] = { "###", "#.#", "#.#", "#.#", "###" }, ["1"] = { ".#.", "##.", ".#.", ".#.", "###" },
  ["2"] = { "##.", "..#", ".#.", "#..", "###" }, ["3"] = { "##.", "..#", ".#.", "..#", "##." },
  ["4"] = { "#.#", "#.#", "###", "..#", "..#" }, ["5"] = { "###", "#..", "##.", "..#", "##." },
  ["6"] = { ".##", "#..", "###", "#.#", "###" }, ["7"] = { "###", "..#", ".#.", ".#.", ".#." },
  ["8"] = { "###", "#.#", "###", "#.#", "###" }, ["9"] = { "###", "#.#", "###", "..#", "##." },
  ["."] = { "...", "...", "...", "...", ".#." }, [","] = { "...", "...", "...", ".#.", "#.." },
  [":"] = { "...", ".#.", "...", ".#.", "..." }, [";"] = { "...", ".#.", "...", ".#.", "#.." },
  ["-"] = { "...", "...", "###", "...", "..." }, ["+"] = { "...", ".#.", "###", ".#.", "..." },
  ["×"] = { "...", "#.#", ".#.", "#.#", "..." }, ["/"] = { "..#", "..#", ".#.", "#..", "#.." },
  ["%"] = { "#.#", "..#", ".#.", "#..", "#.#" }, ["#"] = { "#.#", "###", "#.#", "###", "#.#" },
  ["!"] = { ".#.", ".#.", ".#.", "...", ".#." }, ["?"] = { "##.", "..#", ".#.", "...", ".#." },
  ["("] = { ".#.", "#..", "#..", "#..", ".#." }, [")"] = { ".#.", "..#", "..#", "..#", ".#." },
  ["'"] = { ".#.", ".#.", "...", "...", "..." },
  ["←"] = { "...", ".#.", "#..", ".#.", "..." }, ["→"] = { "...", ".#.", "..#", ".#.", "..." },
  ["↑"] = { ".#.", "###", ".#.", ".#.", ".#." }, ["↓"] = { ".#.", ".#.", ".#.", "###", ".#." },
  ["◄"] = { "..#", ".##", "###", ".##", "..#" }, ["►"] = { "#..", "##.", "###", "##.", "#.." },
}

-- Acentos nas 2 linhas de cima: base + acento.
local ACUTE, GRAVE, CIRC, TILDE = { "..#", ".#." }, { "#..", ".#." }, { ".#.", "#.#" }, { ".##", "##." }
local ACCENTED = {
  ["Á"] = { "A", ACUTE }, ["Â"] = { "A", CIRC }, ["Ã"] = { "A", TILDE }, ["À"] = { "A", GRAVE },
  ["É"] = { "E", ACUTE }, ["Ê"] = { "E", CIRC }, ["Í"] = { "I", ACUTE }, ["Ó"] = { "O", ACUTE },
  ["Ô"] = { "O", CIRC }, ["Õ"] = { "O", TILDE }, ["Ú"] = { "U", ACUTE }, ["Ç"] = { "C", nil },
}

local list = {}
for _, code in utf8.codes(CHARS) do list[#list + 1] = utf8.char(code) end
local COLS = 16
local rows = math.ceil(#list / COLS)
local sprite = Sprite(COLS * 4, rows * 8, ColorMode.RGB)
local img = sprite.cels[1].image
local WHITE = Color{ r=255, g=255, b=255, a=255 }

local function stamp(ox, oy, pattern, first_row)
  for y, line in ipairs(pattern) do
    for x = 1, 3 do
      if line:sub(x, x) == "#" then img:drawPixel(ox + x - 1, oy + first_row + y - 1, WHITE) end
    end
  end
end

for i, ch in ipairs(list) do
  local ox, oy = ((i - 1) % COLS) * 4, math.floor((i - 1) / COLS) * 8
  local base, accent = ch, nil
  if ACCENTED[ch] then base, accent = ACCENTED[ch][1], ACCENTED[ch][2] end
  stamp(ox, oy, BODY[base], 2)
  if accent then stamp(ox, oy, accent, 0) end
  if ch == "Ç" then stamp(ox, oy, { ".#." }, 7) end
end

sprite:saveAs(app.params.out)

-- Lista de caracteres para a importação (um codepoint por linha).
local chars_path = app.fs.joinPath(app.fs.filePath(app.params.out), "..", "..", "assets", "fonts", "micro_chars.txt")
local f = io.open(chars_path, "w")
for _, code in utf8.codes(CHARS) do f:write(code, "\n") end
f:close()
