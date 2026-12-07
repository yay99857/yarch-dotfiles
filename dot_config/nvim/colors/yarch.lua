-- ============================================================================
-- colors/yarch.lua — Dynamic Neovim colorscheme synced with Yarch themes
-- Reads ~/.local/state/yarch/theme.json on load and reloads live on SIGUSR1.
-- ============================================================================

local function hex_to_rgb(hex)
  hex = hex:gsub("#", "")
  return tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
end

local function rgb_to_hex(r, g, b)
  local clamp = function(v)
    return math.max(0, math.min(255, math.floor(v + 0.5)))
  end
  return string.format("#%02x%02x%02x", clamp(r), clamp(g), clamp(b))
end

local function blend(c1, c2, t)
  local r1, g1, b1 = hex_to_rgb(c1)
  local r2, g2, b2 = hex_to_rgb(c2)
  return rgb_to_hex(r1 + (r2 - r1) * t, g1 + (g2 - g1) * t, b1 + (b2 - b1) * t)
end

local function read_yarch_theme()
  local state_dir = vim.env.YARCH_STATE_DIR or (vim.fn.expand("~/.local/state") .. "/yarch")
  local path = state_dir .. "/theme.json"
  local f = io.open(path, "r")
  if not f then
    return nil
  end
  local raw = f:read("*a")
  f:close()
  local ok, data = pcall(vim.json.decode, raw)
  if ok and type(data) == "table" and type(data.colors) == "table" then
    return data
  end
  return nil
end

-- Fallback palette (Yarch minimal dark) if theme.json is unavailable
local fallback = {
  name = "minimal",
  scheme = "dark",
  colors = {
    bg = "#141417",
    bg_alt = "#1d1d22",
    view = "#18181c",
    border = "#2e2e36",
    text = "#d4d4dc",
    text_dim = "#8c8c99",
    text_faint = "#555560",
    text_bright = "#f4f4f8",
    accent = "#e5a04d",
    on_accent = "#141417",
    warn = "#e5b567",
    error = "#e06c75",
    ok = "#8fbf7f",
    track = "#282830",
  },
  terminal = {
    background = "#141417",
    foreground = "#d4d4dc",
    cursor = "#e5a04d",
    selection_background = "#2e2e36",
    palette = {
      "#18181c", "#e06c75", "#8fbf7f", "#e5b567", "#7aa2d4", "#b58dae", "#76b2b0", "#c8c8d2",
      "#555560", "#ee848c", "#a6d496", "#f2c882", "#94b8e6", "#cca6c5", "#8fc8c6", "#f4f4f8",
    },
  },
}

local theme = read_yarch_theme() or fallback
local c = theme.colors
local term = theme.terminal or {}
local pal = term.palette or fallback.terminal.palette
local is_light = theme.scheme == "light"

vim.cmd("hi clear")
if vim.fn.exists("syntax_on") == 1 then
  vim.cmd("syntax reset")
end

vim.o.termguicolors = true
vim.o.background = is_light and "light" or "dark"
vim.g.colors_name = "yarch"

-- Terminal 16-color palette
for i = 0, 15 do
  if pal[i + 1] then
    vim.g["terminal_color_" .. i] = pal[i + 1]
  end
end

-- Core semantic colors derived from Yarch palette + terminal ANSI slots
local bg = term.background or c.bg
local fg = term.foreground or c.text
local bg_alt = c.bg_alt
local bg_float = c.view or bg_alt
local border = c.border
local dim = c.text_dim
local faint = c.text_faint
local bright = c.text_bright
local accent = c.accent
local on_accent = c.on_accent
local ok_col = c.ok
local warn_col = c.warn
local err_col = c.error

local red = pal[2] or err_col
local green = pal[3] or ok_col
local yellow = pal[4] or warn_col
local blue = pal[5] or accent
local magenta = pal[6] or accent
local cyan = pal[7] or ok_col

local cursor_line = blend(bg, fg, is_light and 0.05 or 0.06)
local visual_bg = term.selection_background or blend(bg, accent, 0.22)
if visual_bg:lower() == bg:lower() then
  visual_bg = blend(bg, accent, 0.22)
end
local search_bg = blend(bg, accent, is_light and 0.28 or 0.30)
local diff_add = blend(bg, ok_col, is_light and 0.18 or 0.15)
local diff_del = blend(bg, err_col, is_light and 0.18 or 0.15)
local diff_chg = blend(bg, blue, is_light and 0.16 or 0.14)
local diff_txt = blend(bg, blue, is_light and 0.30 or 0.28)
local diag_err_bg = blend(bg, err_col, 0.12)
local diag_warn_bg = blend(bg, warn_col, 0.12)
local diag_info_bg = blend(bg, blue, 0.12)
local diag_hint_bg = blend(bg, cyan, 0.12)

local hl = function(group, opts)
  vim.api.nvim_set_hl(0, group, opts)
end

-- Editor UI
hl("Normal", { fg = fg, bg = bg })
hl("NormalNC", { fg = fg, bg = bg })
hl("NormalFloat", { fg = fg, bg = bg_float })
hl("FloatBorder", { fg = border, bg = bg_float })
hl("FloatTitle", { fg = accent, bg = bg_float, bold = true })
hl("Cursor", { fg = on_accent, bg = term.cursor or accent })
hl("CursorLine", { bg = cursor_line })
hl("CursorColumn", { bg = cursor_line })
hl("ColorColumn", { bg = bg_alt })
hl("CursorLineNr", { fg = accent, bold = true })
hl("LineNr", { fg = faint })
hl("SignColumn", { fg = faint, bg = bg })
hl("FoldColumn", { fg = faint, bg = bg })
hl("Folded", { fg = dim, bg = bg_alt })
hl("EndOfBuffer", { fg = bg })
hl("NonText", { fg = faint })
hl("SpecialKey", { fg = faint })
hl("Whitespace", { fg = blend(bg, faint, 0.5) })
hl("VertSplit", { fg = border })
hl("WinSeparator", { fg = border })

-- Statusline, Tabline, Winbar
hl("StatusLine", { fg = fg, bg = bg_alt })
hl("StatusLineNC", { fg = dim, bg = bg })
hl("TabLine", { fg = dim, bg = bg_alt })
hl("TabLineFill", { bg = bg })
hl("TabLineSel", { fg = on_accent, bg = accent, bold = true })
hl("WinBar", { fg = dim, bg = bg })
hl("WinBarNC", { fg = faint, bg = bg })

-- Selection, Search, Menus
hl("Visual", { bg = visual_bg })
hl("VisualNOS", { bg = visual_bg })
hl("Search", { fg = bright, bg = search_bg })
hl("CurSearch", { fg = on_accent, bg = accent, bold = true })
hl("IncSearch", { fg = on_accent, bg = accent, bold = true })
hl("Substitute", { fg = on_accent, bg = warn_col, bold = true })
hl("MatchParen", { fg = accent, bg = bg_alt, bold = true, underline = true })

hl("Pmenu", { fg = fg, bg = bg_float })
hl("PmenuSel", { fg = on_accent, bg = accent, bold = true })
hl("PmenuSbar", { bg = bg_alt })
hl("PmenuThumb", { bg = border })
hl("WildMenu", { fg = on_accent, bg = accent, bold = true })

-- Messages
hl("Title", { fg = accent, bold = true })
hl("Directory", { fg = blue, bold = true })
hl("Question", { fg = ok_col, bold = true })
hl("MoreMsg", { fg = ok_col })
hl("ModeMsg", { fg = accent, bold = true })
hl("WarningMsg", { fg = warn_col, bold = true })
hl("ErrorMsg", { fg = err_col, bold = true })
hl("Conceal", { fg = faint })

-- Diff
hl("DiffAdd", { bg = diff_add })
hl("DiffDelete", { fg = err_col, bg = diff_del })
hl("DiffChange", { bg = diff_chg })
hl("DiffText", { bg = diff_txt, bold = true })
hl("Added", { fg = ok_col })
hl("Removed", { fg = err_col })
hl("Changed", { fg = blue })

-- Standard Syntax
hl("Comment", { fg = dim, italic = true })
hl("Constant", { fg = yellow })
hl("String", { fg = green })
hl("Character", { fg = green })
hl("Number", { fg = yellow })
hl("Boolean", { fg = yellow, bold = true })
hl("Float", { fg = yellow })
hl("Identifier", { fg = fg })
hl("Function", { fg = blue })
hl("Statement", { fg = magenta })
hl("Conditional", { fg = magenta })
hl("Repeat", { fg = magenta })
hl("Label", { fg = magenta })
hl("Operator", { fg = cyan })
hl("Keyword", { fg = magenta })
hl("Exception", { fg = red })
hl("PreProc", { fg = cyan })
hl("Include", { fg = magenta })
hl("Define", { fg = magenta })
hl("Macro", { fg = cyan })
hl("Type", { fg = yellow })
hl("StorageClass", { fg = magenta })
hl("Structure", { fg = yellow })
hl("Typedef", { fg = yellow })
hl("Special", { fg = accent })
hl("SpecialChar", { fg = accent })
hl("Tag", { fg = accent })
hl("Delimiter", { fg = dim })
hl("SpecialComment", { fg = dim, italic = true, bold = true })
hl("Underlined", { fg = blue, underline = true })
hl("Error", { fg = err_col, bold = true })
hl("Todo", { fg = on_accent, bg = warn_col, bold = true })

-- Treesitter
hl("@comment", { link = "Comment" })
hl("@keyword", { fg = magenta })
hl("@keyword.function", { fg = magenta })
hl("@keyword.return", { fg = magenta })
hl("@keyword.operator", { fg = magenta })
hl("@keyword.import", { fg = magenta })
hl("@function", { fg = blue })
hl("@function.call", { fg = blue })
hl("@function.builtin", { fg = cyan })
hl("@function.method", { fg = blue })
hl("@constructor", { fg = yellow })
hl("@variable", { fg = fg })
hl("@variable.builtin", { fg = red })
hl("@variable.parameter", { fg = fg, italic = true })
hl("@variable.member", { fg = cyan })
hl("@property", { fg = cyan })
hl("@constant", { fg = yellow })
hl("@constant.builtin", { fg = yellow, bold = true })
hl("@string", { fg = green })
hl("@string.escape", { fg = accent })
hl("@string.special", { fg = accent })
hl("@number", { fg = yellow })
hl("@boolean", { fg = yellow, bold = true })
hl("@type", { fg = yellow })
hl("@type.builtin", { fg = yellow })
hl("@operator", { fg = cyan })
hl("@punctuation.bracket", { fg = dim })
hl("@punctuation.delimiter", { fg = dim })
hl("@punctuation.special", { fg = accent })
hl("@tag", { fg = red })
hl("@tag.attribute", { fg = yellow })
hl("@tag.delimiter", { fg = dim })
hl("@markup.heading", { fg = accent, bold = true })
hl("@markup.strong", { fg = bright, bold = true })
hl("@markup.italic", { italic = true })
hl("@markup.raw", { fg = green })
hl("@markup.link", { fg = blue, underline = true })
hl("@markup.list", { fg = accent })

-- LSP Diagnostics
hl("DiagnosticError", { fg = err_col })
hl("DiagnosticWarn", { fg = warn_col })
hl("DiagnosticInfo", { fg = blue })
hl("DiagnosticHint", { fg = cyan })
hl("DiagnosticOk", { fg = ok_col })
hl("DiagnosticVirtualTextError", { fg = err_col, bg = diag_err_bg })
hl("DiagnosticVirtualTextWarn", { fg = warn_col, bg = diag_warn_bg })
hl("DiagnosticVirtualTextInfo", { fg = blue, bg = diag_info_bg })
hl("DiagnosticVirtualTextHint", { fg = cyan, bg = diag_hint_bg })
hl("DiagnosticUnderlineError", { sp = err_col, undercurl = true })
hl("DiagnosticUnderlineWarn", { sp = warn_col, undercurl = true })
hl("DiagnosticUnderlineInfo", { sp = blue, undercurl = true })
hl("DiagnosticUnderlineHint", { sp = cyan, undercurl = true })
hl("LspReferenceText", { bg = bg_alt })
hl("LspReferenceRead", { bg = bg_alt })
hl("LspReferenceWrite", { bg = bg_alt, underline = true })

-- GitSigns
hl("GitSignsAdd", { fg = ok_col })
hl("GitSignsChange", { fg = blue })
hl("GitSignsDelete", { fg = err_col })

-- WhichKey
hl("WhichKey", { fg = accent, bold = true })
hl("WhichKeyGroup", { fg = blue })
hl("WhichKeyDesc", { fg = fg })
hl("WhichKeySeparator", { fg = faint })
hl("WhichKeyBorder", { fg = border, bg = bg_float })
hl("WhichKeyNormal", { bg = bg_float })

-- fzf-lua
hl("FzfLuaNormal", { fg = fg, bg = bg_float })
hl("FzfLuaBorder", { fg = border, bg = bg_float })
hl("FzfLuaTitle", { fg = accent, bg = bg_float, bold = true })
hl("FzfLuaPreviewBorder", { fg = border, bg = bg_float })
hl("FzfLuaCursorLine", { bg = cursor_line })

-- Mini.statusline
hl("MiniStatuslineModeNormal", { fg = on_accent, bg = accent, bold = true })
hl("MiniStatuslineModeInsert", { fg = on_accent, bg = ok_col, bold = true })
hl("MiniStatuslineModeVisual", { fg = on_accent, bg = magenta, bold = true })
hl("MiniStatuslineModeReplace", { fg = on_accent, bg = err_col, bold = true })
hl("MiniStatuslineModeCommand", { fg = on_accent, bg = warn_col, bold = true })
hl("MiniStatuslineModeOther", { fg = on_accent, bg = cyan, bold = true })
hl("MiniStatuslineDevinfo", { fg = fg, bg = bg_alt })
hl("MiniStatuslineFilename", { fg = dim, bg = bg })
hl("MiniStatuslineFileinfo", { fg = dim, bg = bg_alt })
hl("MiniStatuslineInactive", { fg = faint, bg = bg })
