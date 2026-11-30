---@type LazyPluginSpec
return {
  -- DESC: A snazzy colorscheme that can be customized.
  ---@module "tokyonight"
  "folke/tokyonight.nvim",
  priority = 1000,

  ---@type tokyonight.Config
  opts = {
    style           = "moon",  ---@type "moon" | "storm" | "night"
    light_style     = "day",
    transparent     = false,
    terminal_colors = true,

    styles = {
      comments  = fvim.kitty.in_kitty and { italic = true, bold = true } or { italic = true },
      keywords  = { italic = true },
      functions = {},
      variables = {},
      sidebars  = "transparent",  ---@type "dark" | "transparent" | "normal"
      floats    = "transparent",  ---@type "dark" | "transparent" | "normal"
    },

    day_brightness = 0.3,  -- Adjusts the brightness of the colors of the **Day** style. Number between 0 and 1, from dull to vibrant colors
    dim_inactive = true,   -- dims inactive windows
    lualine_bold = false,  -- When `true`, section headers in the lualine theme will be bold

    use_background = true,
    cache = true,
    plugin = nil,  -- Use default.

    ---You can override specific color groups to use other groups or a hex color
    ---function will be called with a ColorScheme table
    ---@param colors ColorScheme
    on_colors = function(colors)
      colors.comment   = fvim.colors.comment
      colors.bg_visual = fvim.colors.visual

      colors.diff.add    = fvim.colors.diff.add
      colors.diff.change = fvim.colors.diff.change
      colors.diff.delete = fvim.colors.diff.delete

      colors.terminal.black = fvim.colors.gray
      colors.terminal_black = fvim.colors.gray

      colors.bg      = fvim.colors.bg
      colors.bg_dark = fvim.colors.bg
    end,

    ---You can override specific highlights to use other groups or a hex color
    ---function will be called with a Highlights and ColorScheme table
    ---@param highlights tokyonight.Highlights
    ---@param colors ColorScheme
    on_highlights = function(highlights, colors)
      -- ══════════════════════ General ═══════════════════════

      -- ─── Basic ────────────────────────────────────────────
      highlights["Bold"]       = { bold = true }
      highlights["Italic"]     = { italic = true }
      highlights["MatchParen"] = { fg = fvim.colors.yellow, bold = true }
      highlights["Todo"]       = { bg = colors.bg_highlight, nocombine = true }


      -- ─── Type ─────────────────────────────────────────────
      highlights["Statement"] = { fg = colors.magenta, italic = true }
      highlights["Boolean"]   = { fg = colors.orange, italic = true, force = true }
      highlights["Number"]    = { fg = fvim.colors.light_blue }


      -- ─── Editor UI ────────────────────────────────────────
      highlights["FloatTitle"]   = { bg = fvim.colors.cobalt, fg = fvim.colors.bg, bold = true }
      highlights["FloatBorder"]  = { fg = fvim.colors.cobalt }
      highlights["WinSeparator"] = { fg = fvim.colors.light_blue }

      highlights["LineNrBelow"] = { fg = fvim.colors.dark_gray }
      highlights["LineNrAbove"] = { fg = fvim.colors.dark_gray }


      -- ─── Diff ─────────────────────────────────────────────
      highlights["DiffChange"]  = { bg = fvim.colors.diff.change }
      highlights["DiffText"]    = { bg = fvim.colors.diff.changeInline }
      highlights["DiffTextAdd"] = { bg = fvim.colors.diff.addInline }

      -- `DiffDelete` also paints the `╱` filler, so a tonal `fg` keeps the hatching from reading as text.
      highlights["DiffDelete"]  = { bg = fvim.colors.diff.delete, fg = fvim.colors.diff.deleteInline }
      highlights["@diff.minus"] = { bg = fvim.colors.diff.delete }  -- Restore the fg color of `@diff.minus` since `DiffDelete` overrides it with a tonal color.


      -- ─── Statusline (make it transparent) ─────────────────
      highlights["StatusLine"]   = { fg = colors.fg_dark }
      highlights["StatusLineNC"] = { fg = colors.fg_gutter }


      -- ─── TodoTag ──────────────────────────────────────────
      highlights["TodoTag"] = { fg = fvim.colors.dark_green, bold = true, italic = true }
      highlights["InfoTag"] = { fg = colors.blue2, bold = true, italic = true }
      highlights["FixTag"]  = { fg = colors.red1, bold = true, italic = true }


      -- ═══════════════════════ Syntax ═══════════════════════

      -- ─── General ──────────────────────────────────────────
      highlights["@function.builtin"] = { fg = fvim.colors.purple_blue, italic = true }
      highlights["@keyword.function"] = { fg = colors.magenta, italic = true }
      highlights["@string.documentation"] = { fg = fvim.colors.cyan_gray }


      -- ─── Cpp ──────────────────────────────────────────────
      highlights["cBlock"]     = { fg = colors.blue5, italic = true, bold = true }
      highlights["cPreCondit"] = { fg = colors.blue5, italic = true, bold = true }

      highlights["@keyword.import.cpp"]           = { fg = colors.dark5, italic = false, bold = false }
      highlights["@keyword.directive.define.cpp"] = { fg = colors.dark5, italic = false, bold = false }
      highlights["@keyword.directive.cpp"]        = { fg = colors.dark5, italic = true, bold  = true }

      highlights["@lsp.typemod.macro.declaration.cpp"] = { fg = colors.yellow, italic = true, bold = false }
      highlights["@lsp.type.macro.cpp"]                = { fg = colors.yellow, italic = true, bold = false }


      -- ─── HTML ─────────────────────────────────────────────
      highlights["@tag.html"] = { fg = colors.magenta, italic = true, bold = true }
      highlights["@tag.css"] = { link = "@tag.html" }


      -- ─── Gitcommit ────────────────────────────────────────
      highlights["@keyword.gitcommit"] = { fg = colors.purple, italic = true, nocombine = true }
      highlights["@variable.parameter.gitcommit"] = { fg = colors.yellow, italic = true, bold = true, nocombine = true }
      highlights["@punctuation.delimiter.gitcommit"] = { fg = colors.cyan, nocombine = true }
      highlights["@markup.heading.gitcommit"] = { fg = colors.blue, bold = false, italic = false, nocombine = true }
      -- highlights["gitcommitSummary"] = { fg = fvim.colors.tokyonight.blue, bold = false, italic = false, nocombine = true }


      -- ─── Markdown ─────────────────────────────────────────
      highlights["@markup.raw.markdown_inline"] = { fg = colors.blue, bg = colors.bg_highlight }


      -- ─── Python ───────────────────────────────────────────
      highlights["@module.python"] = { fg = colors.fg }


      -- ════════════════════ Diagnostics ═════════════════════

      highlights["ErrorLine"] = { bg = fvim.colors.diagnostic.error }
      -- highlights["WarnLine"]  = { bg = fvim.colors.diagnostic.warn }
      -- highlights["InfoLine"]  = { bg = fvim.colors.diagnostic.info }
      -- highlights["HintLine"]  = { bg = fvim.colors.diagnostic.hint }
      highlights["DiagnosticUnderlineHint"] = {}


      -- ══════════════════════ Plugins ═══════════════════════

      -- ─── Aerial ───────────────────────────────────────────
      highlights["AerialLine"] = {}


      -- ─── Blink Cmp ────────────────────────────────────────
      highlights["BlinkCmpLabelMatch"] = { bold = true, nocombine = true }
      highlights["BlinkCmpGhostText"] = { fg = colors.comment }
      highlights["LspKindVariable"] = { fg = fvim.colors.cobalt }


      -- ─── Bufferline ───────────────────────────────────────
      highlights["BufferLineIndicatorSelected"] = { bg = fvim.colors.bufferline.selected_bg, fg = fvim.colors.bufferline.selected_bg, bold = true }


      -- ─── ChatGPT ──────────────────────────────────────────
      -- highlights["ChatGPTQuestion"] = { fg = "#b4befe", bold = true }


      -- ─── Copilot ──────────────────────────────────────────
      highlights["CopilotSuggestion"] = { fg = colors.comment }
      highlights["CopilotAnnotation"] = { link = "CopilotSuggestion" }


      -- ─── Gitsigns ─────────────────────────────────────────
      -- NOTE: inline word-diff; gitsigns falls back to TermCursor (reverse video) when these are undefined.

      highlights["GitSignsAddInline"]    = { bg = fvim.colors.diff.addInline }
      highlights["GitSignsDeleteInline"] = { bg = fvim.colors.diff.deleteInline }
      highlights["GitSignsChangeInline"] = { bg = fvim.colors.diff.changeInline }
      highlights["GitSignsDeleteVirtLn"]  = { bg = fvim.colors.diff.delete }
      highlights["GitSignsDeletePreview"] = { bg = fvim.colors.diff.delete }
      highlights["GitSignsCurrentLineBlame"] = { fg = colors.dark5, italic = true, bold = true }


      -- ─── Lazy ─────────────────────────────────────────────
      highlights["LazyReasonKeys"] = { fg = colors.magenta }
      highlights["LazyReasonCmd"]  = { fg = colors.blue5, nocombine = true }


      -- ─── Lspconfig ────────────────────────────────────────
      highlights["LspInfoBorder"] = { fg = fvim.colors.cobalt }
      highlights["LspInlayHint"]  = { fg = colors.dark3 }


      -- ─── Mini Library ─────────────────────────────────────
      highlights["MiniTrailspace"]        = { link = "DiagnosticUnderlineWarn" }
      highlights["MiniIndentscopeSymbol"] = { fg = fvim.colors.cobalt }


      -- ─── Mini Snippets ────────────────────────────────────
      -- highlights["MiniSnippetsCurrent"]        = { bg = fvim.colors.snippet.current, bold = true }
      -- highlights["MiniSnippetsCurrentReplace"] = { bg = fvim.colors.snippet.replace, bold = true }
      -- highlights["MiniSnippetsUnvisited"]      = { bg = fvim.colors.snippet.unvisited }
      -- highlights["MiniSnippetsVisited"]        = { bg = fvim.colors.snippet.visited }
      -- highlights["MiniSnippetsFinal"]          = { bg = fvim.colors.snippet.final }

      highlights["MiniSnippetsCurrent"]        = { sp = fvim.colors.yellow_orange, underline = true }
      highlights["MiniSnippetsCurrentReplace"] = { sp = fvim.colors.dark_green, underline = true }
      highlights["MiniSnippetsUnvisited"]      = { sp = fvim.colors.pink, underline = true }
      highlights["MiniSnippetsVisited"]        = { sp = fvim.colors.dark_blue, underline = true }
      highlights["MiniSnippetsFinal"]          = { sp = fvim.colors.cobalt, underline = true }


      -- ─── Mini Statuscolumn ────────────────────────────────
      highlights["MiniStatuscolumnDim"] = { link = "LineNr" }


      -- ─── Nvim-tree ────────────────────────────────────────
      highlights["NvimTreeWinSeparator"] = { link = "WinSeparator" }
      highlights["NvimTreeSpecialFile"] = { fg = colors.purple, italic = true, bold = true }
      highlights["NvimTreeSpecialFolderName"] = { link = "NvimTreeSpecialFile" }
      highlights["NvimTreeDiagnosticErrorFileHL"] = { link = "DiagnosticError" }
      highlights["NvimTreeDiagnosticWarnFileHL"]  = { link = "DiagnosticWarn" }


      -- ─── Sidekick ─────────────────────────────────────────
      highlights["SidekickDiffContext"] = { bg = fvim.colors.bg }
      highlights["SidekickDiffAdd"]     = { bg = fvim.colors.diff.add }
      highlights["SidekickDiffDelete"]  = { bg = fvim.colors.diff.delete, strikethrough = true }
      highlights["SidekickSign"]        = { fg = fvim.colors.cobalt, bold = true }


      -- ─── Snacks ───────────────────────────────────────────
      highlights["SnacksIndentScope"] = { fg = fvim.colors.cobalt }

      -- highlights["SnacksPickerListCursorLine"] = { bg = fvim.colors.visual, bold = true }
      highlights["SnacksPickerInputBorder"] = { fg = fvim.colors.gold }

      highlights["SnacksTitle"]              = { link = "FloatTitle" }
      highlights["SnacksPickerTitle"]        = { link = "FloatTitle" }
      highlights["SnacksPickerInputTitle"]   = { link = "FloatTitle" }
      highlights["SnacksPickerListTitle"]    = { link = "FloatTitle" }
      highlights["SnacksPickerPreviewTitle"] = { link = "FloatTitle" }
      highlights["SnacksPickerBoxTitle"]     = { link = "FloatTitle" }

      highlights["SnacksPickerToggle"] = { fg = fvim.colors.bg, bg = fvim.colors.lemon, bold = true }


      -- ─── Telescope ────────────────────────────────────────
      highlights["TelescopeBorder"]         = { fg = fvim.colors.cobalt }
      highlights["TelescopePromptTitle"]    = { fg = fvim.colors.cobalt }
      highlights["TelescopePromptPrefix"]   = { fg = fvim.colors.purple_blue }
      highlights["TelescopePromptBorder"]   = { fg = fvim.colors.cobalt }
      highlights["TelescopeSelectionCaret"] = { fg = fvim.colors.cobalt, bg = fvim.colors.visual }
    end,
  },

  config = function(_, opts)
    require("tokyonight").setup(opts)
    vim.api.nvim_command([[colorscheme tokyonight]])
    fvim.colors.tokyonight = require("tokyonight.colors.moon")
  end,
}
