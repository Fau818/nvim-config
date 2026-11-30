---A rule of `MiniStatuscolumn.gen_content.main()`. The "where" fields pick the lines it applies to (none: every line),
---the "what" fields set what those lines show; rules apply in order, a later one overriding an earlier one.
---@class fvim.StatuscolumnRule
---@field win? "active"|"inactive" Where: the current window, or another one.
---@field pos? "cursor"|"above"|"below" Where: the cursor's line, or a line above or below it.
---@field ltype? "text"|"virt"|"wrap" Where: a buffer line, a virtual line, or the rest of a wrapped line.
---@field format? string What: the order of `s` sign, `l` number and `f` fold; `=` right-aligns what follows. Default `"fs=l"`.
---@field sign? string What: the sign section, in `'statusline'` syntax; `""` hides it. Default `"%s"`.
---@field lnum? string What: the number section. Default `"%l"`.
---@field fold? string What: the fold section. Default `"%C"`.
---@field sep? string What: the cell between the column and the text. Default `" "`.

---@type fvim.StatuscolumnRule[]
local rules = {
  { format = "s=lf", sign = "%s", lnum = "%l ", fold = "%C", sep = " " },  -- Every line: sign, number, fold.
  { ltype = "virt", lnum = "• " },  -- A virtual line: `•` for its number.
  { ltype = "wrap", lnum = "↳ " },  -- A wrapped line: `↳`.
}


---@type LazyPluginSpec
return {
  -- DESC: Statuscolumn: sign, number and fold, dimmed in inactive windows.
  ---@module "mini.statuscolumn"
  "nvim-mini/mini.statuscolumn",
  event = { "BufReadPre", "BufNewFile" },

  opts = function()
    return {
      content = require("mini.statuscolumn").gen_content.main(rules),
      dim_inactive = true,
    }
  end,
}
