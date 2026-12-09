---@type LazyPluginSpec
return {
  -- DESC: A snazzy jump plugin.
  ---@module "flash"
  -- BUG: See https://github.com/folke/flash.nvim/pull/419
  "Fau818/flash.nvim",
  vscode = true,

  keys = {
    { "f", mode = { "n", "x", "o" } }, { "F", mode = { "n", "x", "o" } },
    { "t", mode = { "n", "x", "o" } }, { "T", mode = { "n", "x", "o" } },

    { "<LEADER>s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash: Jump" },
    { "<LEADER>S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash: Treesitter" },
    -- BUG: See https://github.com/folke/flash.nvim/pull/419
    { "r", mode = "o", function() require("flash").remote() end, desc = "Flash: Remote" },
    -- NOTE: `R` in operator-pending mode, means to do a remote operation on a treesitter node.
    -- \     `R` in visual mode, means to select a treesitter node.
    { "R", mode = { "x", "o" }, function()
      -- BUG: When `R` is pressed in visual-block or visual-line mode, flash will select text from cursor position to the end of a treesitter node. (Unexpected)
      -- WORKAROUND: Force to use visual-char mode, so that flash will select a treesitter node.
      local mode = vim.fn.mode()
      if mode == "V" or mode == "\22" then vim.api.nvim_command("normal! v") end
      require("flash").treesitter_search()
    end, desc = "Flash: Treesitter Search" },
    -- NOTE: Neovim 0.12 supports `in` and `an` in operator-pending and visual mode to do the incremental selection with treesitter.
    { "<C-=>", mode = { "n", "x", "o" }, function() require("flash").treesitter({ actions = { ["<C-=>"] = "next", ["<C-->"] = "prev" } }) end, desc = "Treesitter incremental selection" },
  },

  ---@type Flash.Config
  opts = {
    labels = "sadfjklweruioghcvmxtybnqpz",
    search = {
      -- Excluded filetypes and custom window filters
      ---@type (string|fun(win:Flash.State.Window))[]
      exclude = vim.list_extend({ function(win) return not vim.api.nvim_win_get_config(win).focusable end, }, fvim.file.excluded_filetypes),
    },

    jump = { autojump = false },
    label = { uppercase = false },
    highlight = nil,  -- Use default.

    -- action to perform when picking a label.
    -- defaults to the jumping logic depending on the mode.
    ---@type fun(match:Flash.Match, state:Flash.State)|nil
    action = nil,

    -- initial pattern to use when opening flash
    pattern = "",

    -- When `true`, flash will try to continue the last search
    continue = false,

    -- Set config to a function to dynamically change the config
    config = nil,  ---@type fun(opts:Flash.Config)|nil

    -- You can override the default options for a specific mode.
    -- Use it with `require("flash").jump({mode = "forward"})`
    ---@type table<string, Flash.Config>
    modes = {
      -- options used when flash is activated through
      -- a regular search with `/` or `?`
      search = { enabled = false },

      -- options used when flash is activated through
      -- `f`, `F`, `t`, `T`, `;` and `,` motions
      char = {
        enabled = true,
        -- dynamic configuration for ftFT motions
        jump_labels = true,  -- show jump labels
        multi_line = true,   -- set to `false` to use the current line only
        label = { exclude = "hjkliardcsyxv" },  -- exclude labels that conflict with default motions
        -- keys = { "f", "F", "t", "T", ";", "," },
        keys = { "f", "F", "t", "T" },  -- Conflict with dashboard.
        remote_op = { restore = true, motion = nil },
      },

      -- options used for treesitter selections
      -- `require("flash").treesitter()`
      treesitter = {
        labels = "abefghijklmnopqrstuvwyz",
        jump = { pos = "range", autojump = true },
        search = { incremental = false },
        label = { before = true, after = true, style = "inline" },
        highlight = { backdrop = false, matches = false },
        remote_op = { restore = true, motion = nil },
      },
      treesitter_search = {
        remote_op = { restore = true, motion = true },  -- BUG: Keep `motion = true`; otherwise `restore = true` will not work.
      },

      -- options used for remote flash
      remote = { remote_op = { restore = true, motion = nil } },
    },

    -- options for the floating window that shows the prompt, for regular jumps
    prompt = nil,  -- Use default.

    -- options for remote operator pending mode
    remote_op = { restore = true, motion = nil },
  },
}
