-- Kitty graphics via Unicode placeholders. The image is sent once; the buffer
-- then holds ordinary placeholder text whose fg color is the image id, so it
-- scrolls, clips and survives tmux like any other text.
local M = {}

-- Row/column index diacritics, from kitty's rowcolumn-diacritics.txt.
local DIACRITICS = {
  0x0305, 0x030D, 0x030E, 0x0310, 0x0312, 0x033D, 0x033E, 0x033F, 0x0346, 0x034A, 0x034B, 0x034C,
  0x0350, 0x0351, 0x0352, 0x0357, 0x035B, 0x0363, 0x0364, 0x0365, 0x0366, 0x0367, 0x0368, 0x0369,
  0x036A, 0x036B, 0x036C, 0x036D, 0x036E, 0x036F, 0x0483, 0x0484, 0x0485, 0x0486, 0x0487, 0x0592,
  0x0593, 0x0594, 0x0595, 0x0597, 0x0598, 0x0599, 0x059C, 0x059D, 0x059E, 0x059F, 0x05A0, 0x05A1,
  0x05A8, 0x05A9, 0x05AB, 0x05AC, 0x05AF, 0x05C4, 0x0610, 0x0611, 0x0612, 0x0613, 0x0614, 0x0615,
  0x0616, 0x0617, 0x0657, 0x0658, 0x0659, 0x065A, 0x065B, 0x065D, 0x065E, 0x06D6, 0x06D7, 0x06D8,
  0x06D9, 0x06DA, 0x06DB, 0x06DC, 0x06DF, 0x06E0, 0x06E1, 0x06E2, 0x06E4, 0x06E7, 0x06E8, 0x06EB,
  0x06EC, 0x0730, 0x0732, 0x0733, 0x0735, 0x0736, 0x073A, 0x073D, 0x073F, 0x0740, 0x0741, 0x0743,
  0x0745, 0x0747, 0x0749, 0x074A, 0x07EB, 0x07EC, 0x07ED, 0x07EE, 0x07EF, 0x07F0, 0x07F1, 0x07F3,
  0x0816, 0x0817, 0x0818, 0x0819, 0x081B, 0x081C, 0x081D, 0x081E, 0x081F, 0x0820, 0x0821, 0x0822,
  0x0823, 0x0825, 0x0826, 0x0827, 0x0829, 0x082A, 0x082B, 0x082C, 0x082D, 0x0951, 0x0953, 0x0954,
  0x0F82, 0x0F83, 0x0F86, 0x0F87, 0x135D, 0x135E, 0x135F, 0x17DD, 0x193A, 0x1A17, 0x1A75, 0x1A76,
  0x1A77, 0x1A78, 0x1A79, 0x1A7A, 0x1A7B, 0x1A7C, 0x1B6B, 0x1B6D, 0x1B6E, 0x1B6F, 0x1B70, 0x1B71,
  0x1B72, 0x1B73, 0x1CD0, 0x1CD1, 0x1CD2, 0x1CDA, 0x1CDB, 0x1CE0, 0x1DC0, 0x1DC1, 0x1DC3, 0x1DC4,
  0x1DC5, 0x1DC6, 0x1DC7, 0x1DC8, 0x1DC9, 0x1DCB, 0x1DCC, 0x1DD1, 0x1DD2, 0x1DD3, 0x1DD4, 0x1DD5,
  0x1DD6, 0x1DD7, 0x1DD8, 0x1DD9, 0x1DDA, 0x1DDB, 0x1DDC, 0x1DDD, 0x1DDE, 0x1DDF, 0x1DE0, 0x1DE1,
  0x1DE2, 0x1DE3, 0x1DE4, 0x1DE5, 0x1DE6, 0x1DFE, 0x20D0, 0x20D1, 0x20D4, 0x20D5, 0x20D6, 0x20D7,
  0x20DB, 0x20DC, 0x20E1, 0x20E7, 0x20E9, 0x20F0, 0x2CEF, 0x2CF0, 0x2CF1, 0x2DE0, 0x2DE1, 0x2DE2,
  0x2DE3, 0x2DE4, 0x2DE5, 0x2DE6, 0x2DE7, 0x2DE8, 0x2DE9, 0x2DEA, 0x2DEB, 0x2DEC, 0x2DED, 0x2DEE,
  0x2DEF, 0x2DF0, 0x2DF1, 0x2DF2, 0x2DF3, 0x2DF4, 0x2DF5, 0x2DF6, 0x2DF7, 0x2DF8, 0x2DF9, 0x2DFA,
  0x2DFB, 0x2DFC, 0x2DFD, 0x2DFE, 0x2DFF, 0xA66F, 0xA67C, 0xA67D, 0xA6F0, 0xA6F1, 0xA8E0, 0xA8E1,
  0xA8E2, 0xA8E3, 0xA8E4, 0xA8E5, 0xA8E6, 0xA8E7, 0xA8E8, 0xA8E9, 0xA8EA, 0xA8EB, 0xA8EC, 0xA8ED,
  0xA8EE, 0xA8EF, 0xA8F0, 0xA8F1, 0xAAB0, 0xAAB2, 0xAAB3, 0xAAB7, 0xAAB8, 0xAABE, 0xAABF, 0xAAC1,
  0xFE20, 0xFE21, 0xFE22, 0xFE23, 0xFE24, 0xFE25, 0xFE26, 0x10A0F, 0x10A38, 0x1D185, 0x1D186,
  0x1D187, 0x1D188, 0x1D189, 0x1D1AA, 0x1D1AB, 0x1D1AC, 0x1D1AD, 0x1D242, 0x1D243, 0x1D244,
}

local PLACEHOLDER = vim.fn.nr2char(0x10EEEE)
M.placeholder = PLACEHOLDER
M.max_cells = #DIACRITICS -- per row and per column

-- Which terminal draws the images, and whether it can. Inside tmux (often
-- over ssh, where env vars lie) tmux reports the attached terminal. A
-- placeholder's color *is* its image id, so without 24-bit color (tmux's RGB
-- feature, 'termguicolors') images silently vanish; tmux also drops the
-- image data unless allow-passthrough is on.
local function tmux(args)
  local ok, r = pcall(function() return vim.system(vim.list_extend({ 'tmux' }, args), { text = true }):wait() end)
  return ok and r.code == 0 and vim.trim(r.stdout) or ''
end

local tmux_problem

local function detect()
  local env = (vim.env.TERM or '') .. (vim.env.TERM_PROGRAM or '')
  local local_term = vim.env.KITTY_WINDOW_ID or vim.env.GHOSTTY_RESOURCES_DIR or env:find('kitty') or env:find('ghostty')
    or (vim.env.TERM_PROGRAM == 'rex' and true or nil)
  local client = vim.env.TMUX and tmux({ 'display', '-p', '#{client_termtype}\t#{client_termfeatures}\t#{client_termname}' }) or ''
  local kind, features, name = unpack(vim.split(client, '\t'))
  local attached = (kind or ''):lower()
  M.supported = vim.api.nvim_ui_send ~= nil
    and (local_term or attached:find('kitty') or attached:find('ghostty') or attached:find('rex')) ~= nil
  tmux_problem = nil
  if not M.supported or not vim.env.TMUX then return end
  if features and not features:find('RGB') then
    tmux_problem = ("tmux isn't passing 24-bit color, so images can't show. Add to tmux.conf:\nset -as terminal-features ',%s:RGB'\nthen detach and re-attach."):format(name or 'xterm-256color')
  elseif tmux({ 'show', '-Apv', '-t', vim.env.TMUX_PANE or '', 'allow-passthrough' }) == 'off' then
    tmux_problem = "tmux blocks the image data. Add to tmux.conf:\nset -g allow-passthrough on\nthen run: tmux source-file ~/.tmux.conf"
  end
end
detect()

-- Why a supported terminal still cannot show images, or nil. 'termguicolors'
-- is read each time: Neovim may switch it on after startup.
function M.problem()
  if not vim.o.termguicolors then return "images need 'termguicolors'. Add to your config:\nvim.o.termguicolors = true" end
  return tmux_problem
end

local sent = {} -- image id -> size of its placement, 'COLSxROWS'
local ffi = require('ffi')
pcall(ffi.cdef, 'struct vellum_ws { unsigned short row, col, xpixel, ypixel; }; int ioctl(int, unsigned long, ...);') -- pcall: survives a module reload

local function send(seq)
  -- tmux forwards only DCS-wrapped sequences, with inner ESCs doubled
  if vim.env.TMUX then seq = '\27Ptmux;' .. seq:gsub('\27', '\27\27') .. '\27\\' end
  vim.api.nvim_ui_send(seq)
end

-- Forget what was sent and look at the terminal again, e.g. after tmux
-- re-attaches from another terminal.
function M.reset()
  sent = {}
  detect()
end

-- Send the PNG bytes themselves, not a path: over ssh the terminal is on
-- another machine and cannot read our files.
local function transmit(id, cols, rows, path)
  local f = io.open(path, 'rb')
  if not f then return end
  local data = vim.base64.encode(f:read('*a'))
  f:close()
  for i = 1, #data, 4096 do
    local more = i + 4096 <= #data and 1 or 0
    local keys = i == 1 and ('a=T,f=100,U=1,q=2,i=%d,p=1,c=%d,r=%d,m=%d'):format(id, cols, rows, more) or 'm=' .. more
    send('\27_G' .. keys .. ';' .. data:sub(i, i + 4095) .. '\27\\')
  end
end

-- Re-place an image already sent at a new size. Tiny, unlike transmit():
-- tmux drops large bursts while a pane resizes, so a resize must not re-send pixels.
-- The fixed placement id makes kitty replace the placement in one step; a
-- delete-then-place pair left stale placements behind under fast zooming.
local function place(id, cols, rows)
  send(('\27_Ga=p,U=1,q=2,i=%d,p=1,c=%d,r=%d\27\\'):format(id, cols, rows))
end

-- Pixel size of one terminal cell.
function M.cell()
  local ws = ffi.new('struct vellum_ws')
  local req = jit.os == 'OSX' and 0x40087468 or 0x5413 -- TIOCGWINSZ
  if ffi.C.ioctl(1, req, ws) == 0 and ws.xpixel > 0 and ws.col > 0 then
    return ws.xpixel / ws.col, ws.ypixel / ws.row
  end
  return 8, 16
end

-- The big-endian 32-bit number at byte `i` of `s`.
local function u32(s, i)
  local a, b, c, d = s:byte(i, i + 3)
  return ((a * 256 + b) * 256 + c) * 256 + d
end

-- Width and height of a PNG file, or nil when it is missing; third, its image
-- pixels per CSS px, from a pHYs chunk right after the IHDR where the renderer
-- writes it, or nil when it has none there.
function M.png_size(path)
  local f = io.open(path, 'rb')
  if not f then return nil end
  local h = f:read(50)
  f:close()
  if not h or #h < 24 or h:sub(2, 4) ~= 'PNG' then return nil end
  local density
  if #h == 50 and h:sub(38, 41) == 'pHYs' and h:byte(50) == 1 then
    -- pixels per metre at CSS's 96 px per inch, rounded so a 2x PNG reads as 2
    density = math.floor(u32(h, 42) * 0.0254 / 96 * 1000 + 0.5) / 1000
  end
  return u32(h, 17), u32(h, 21), density
end

M.paths = {} -- image id -> PNG path, to find the file behind a placeholder

-- Terminal image id for `key`. Ids are 24-bit: the placeholder's fg color.
function M.id(key)
  local id = tonumber(vim.fn.sha256(key):sub(1, 6), 16)
  return id == 0 and 1 or id
end

-- The id of the image behind highlight group `group` (made by grid), or nil.
function M.id_of(group)
  local id = tonumber((group:match('Img(%d+)')))
  return M.paths[id] and id
end

-- Placeholder text for rows r0..r0+nr-1 and columns c0..c0+nc-1 (from 0)
-- of image `id`, as segment lines. The terminal shows nothing until the
-- image itself is sent (ensure).
local function cells(id, path, r0, c0, nr, nc)
  local hl = 'VellumImg' .. id
  vim.api.nvim_set_hl(0, hl, { fg = id })
  M.paths[id] = path
  -- only a row's first cell names its row and column; kitty gives each
  -- bare cell after it the next column. Full marks on every cell more than
  -- doubled the bytes of every redraw, which lags over ssh.
  local rest = PLACEHOLDER:rep(nc - 1)
  local out = {}
  for r = 1, nr do
    out[r] = { { PLACEHOLDER .. vim.fn.nr2char(DIACRITICS[r0 + r]) .. vim.fn.nr2char(DIACRITICS[c0 + 1]) .. rest, hl } }
  end
  return out
end

-- Make the terminal hold image `id` placed in a cols x rows box.
local function ensure(id, path, cols, rows)
  local size = cols .. 'x' .. rows
  if sent[id] == size then return end
  if sent[id] then place(id, cols, rows) else transmit(id, cols, rows, path) end
  sent[id] = size
end

-- The zoom viewer's lines: its image is sent at once.
function M.grid(id, path, cols, rows, r0, c0, nr, nc)
  ensure(id, path, cols, rows)
  return cells(id, path, r0, c0, nr, nc)
end

-- The preview's images: sent when a row of theirs is first drawn (show),
-- and freed when the document drops them (keep) or the budget needs room.
-- Sending every image at render time filled the terminal's image memory
-- (kitty: 320 MB) with pictures far off screen, and it evicted the oldest
-- ones, so they showed as blank space.
local BUDGET = 160e6 -- decoded bytes; leaves the zoom viewer room under kitty's 320 MB
local owned = {} -- id → { path, cols, rows, bytes, frame last drawn }
local frame = 0

-- Placeholder lines showing `path` in a cols x rows box, as segment lines.
function M.lines(path, cols, rows)
  local id = M.id(path)
  local o = owned[id] or { path = path }
  if not o.bytes then
    local pw, ph = M.png_size(path)
    o.bytes = (pw or 0) * (ph or 0) * 4
  end
  o.cols, o.rows = cols, rows
  owned[id] = o
  return cells(id, path, 0, 0, rows, cols)
end

-- A new redraw of the preview starts: images drawn in it count as on screen.
function M.next_frame() frame = frame + 1 end

-- A row of image `id` is being drawn: send it if the terminal lacks it,
-- first freeing images not on screen, least recently drawn first.
function M.show(id)
  local o = owned[id]
  if not o then return end
  o.frame = frame
  if sent[id] == o.cols .. 'x' .. o.rows then return end
  if not sent[id] then
    local total = o.bytes
    for other, x in pairs(owned) do
      if sent[other] then total = total + x.bytes end
    end
    while total > BUDGET do
      local oldest
      for other, x in pairs(owned) do
        if sent[other] and x.frame ~= frame and (not oldest or x.frame < owned[oldest].frame) then oldest = other end
      end
      if not oldest then break end
      total = total - owned[oldest].bytes
      M.drop(oldest)
    end
  end
  ensure(id, o.path, o.cols, o.rows)
end

-- Free the preview's images that `shown` (id → true) no longer has: every
-- version of an edited diagram is a new image.
function M.keep(shown)
  for id in pairs(owned) do
    if not shown[id] then
      M.drop(id)
      owned[id] = nil
    end
  end
end

-- Send image `id`'s current placement again. Under a burst of redraws tmux
-- can drop one, leaving the picture at an old size over the new text.
function M.resend(id)
  local cols, rows = (sent[id] or ''):match('^(%d+)x(%d+)$')
  if cols then place(id, cols, rows) end
end

-- Free image `id`'s pixels in the terminal.
function M.drop(id)
  send(('\27_Ga=d,d=I,i=%d,q=2\27\\'):format(id))
  sent[id] = nil
end

return M
