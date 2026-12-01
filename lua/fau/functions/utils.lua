local M = {}


-- ┌──────────────────────────────────────────────────────────┐
-- │                         Feedkeys                         │
-- └──────────────────────────────────────────────────────────┘

---Simulate pressing `keys` in noremap mode (asynchronously by default).
---@param keys string
---@param mode? string The flags for `nvim_feedkeys`. Default is "n" (noremap). Add "x" to run immediately.
function M.feedkeys(keys, mode) vim.api.nvim_feedkeys(vim.keycode(keys), mode or "n", false) end


-- ┌──────────────────────────────────────────────────────────┐
-- │                      Buffer Remove                       │
-- └──────────────────────────────────────────────────────────┘

---@type fun(bufnr?: number)
M._buf_remove = nil

---Dismiss a transient diff view (window + buffer), returning true if one was closed.
---Registered by the diff provider — see `lua/fau/plugins/editor/gitsigns.lua`.
---@type fun(): boolean? If a transient diff was dismissed.
M._diff_dismiss = nil


---Delete the specified buffer.
---@param bufnr integer Default is the current buffer.
function M.buf_remove(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  if not vim.api.nvim_buf_is_valid(bufnr) then fvim.notify("Buffer " .. bufnr .. " is not valid.", vim.log.levels.ERROR) return end

  -- CASE1: `checkhealth` opens in a new tab; bypass the custom handler and wipe directly.
  if vim.bo[bufnr].filetype == "checkhealth" then vim.api.nvim_buf_delete(bufnr, { force = false }) return end

  -- CASE2: In a diff view (e.g. gitsigns diffthis), dismiss the transient diff instead of closing the real file.
  if vim.wo.diff and M._diff_dismiss and M._diff_dismiss() then return end

  -- Try to use the provided function to delete buffer.
  if M._buf_remove == nil or not pcall(M._buf_remove, bufnr) then vim.api.nvim_buf_delete(bufnr, { force = false }) end
end


-- ┌──────────────────────────────────────────────────────────┐
-- │                       Comment Line                       │
-- └──────────────────────────────────────────────────────────┘

---Get the comment leader and pattern for splitting a comment line into indent and body.
---@param bufnr? integer Default is the current buffer.
---@return string? leader The comment leader of a buffer (`--` for lua, `#` for python, …)
---@return string? pattern Pattern for a comment line: `^(indent)<leader> (body)$`. (NOTE: Space after the leader is required)
function M.comment_parts(bufnr)
  local leader = (vim.bo[bufnr or 0].commentstring or ""):match("^%s*(.-)%s*%%s")
  leader = leader ~= "" and leader or nil
  return leader, leader and ("^(%%s*)%s (.*)$"):format(vim.pesc(leader))
end


-- ┌──────────────────────────────────────────────────────────┐
-- │                   Large File Detection                   │
-- └──────────────────────────────────────────────────────────┘

---Check whether a buffer holds a large file.
---@param bufnr? integer Default is the current buffer.
---@return boolean large True if snacks.bigfile flagged it, or the file is at least `fvim.file.large_file_size` bytes on disk.
function M.is_large_file(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()

  -- CASE1: Not a file buffer. (vscode-neovim uses `acwrite` for its files, so keep it.)
  local buftype = vim.bo[bufnr].buftype
  if buftype ~= "" and buftype ~= "acwrite" then return false end
  -- CASE2: snacks.bigfile already flagged it as a big file.
  if vim.bo[bufnr].filetype == "bigfile" then return true end
  -- CASE3: Use the cached result. `snacks/bigfile.lua` sets it too, so it is kept even if the filetype changes.
  if vim.b[bufnr].is_large_file ~= nil then return vim.b[bufnr].is_large_file end

  -- CASE4: Fall back to the size on disk. (E.g., in VSCode, or before snacks.bigfile runs)
  local stat = vim.uv.fs_stat(vim.api.nvim_buf_get_name(bufnr))
  if not stat then return false end  -- e.g. a new buffer; not cached, since it may be written later
  vim.b[bufnr].is_large_file = stat.size >= fvim.file.large_file_size
  return vim.b[bufnr].is_large_file
end


-- ┌──────────────────────────────────────────────────────────┐
-- │                     Reveal in System                     │
-- └──────────────────────────────────────────────────────────┘

---Reveal a file in the system's file manager.
---@param path? string The file path to reveal. If nil, the current buffer's path is used.
function M.reveal_in_system(path)
  local file = path or vim.fn.expand("%:p")
  if vim.fn.has("mac") == 1 then vim.fn.system({ "open", "-R", file })
  elseif vim.fn.has("win32") == 1 then vim.fn.system({"explorer", "/select,", file})
  else vim.ui.open(vim.fn.expand("%:p:h"))
  end
end


-- ┌──────────────────────────────────────────────────────────┐
-- │                    Smart Visual Mode                     │
-- └──────────────────────────────────────────────────────────┘

---If there is no line crossing when selecting in Visual-Block mode, switch to Visual mode.
---This is useful to trim line break when yanking in Visual-Block mode.
---E.g., when you are in normal mode and press `vg_`, although you didn't copy the line break, the macOS clipboard will
---still add a line break at the end. This function can help avoid this issue.
function M.smart_visual_mode()
  local mode = vim.fn.mode()
  if mode == "\22" then
    local start_row, end_row = vim.fn.getpos("v")[2], vim.fn.getpos(".")[2]
    if start_row == end_row then vim.api.nvim_command("normal! v") end
  end
end


-- ┌──────────────────────────────────────────────────────────┐
-- │                     Fallback Mapping                     │
-- └──────────────────────────────────────────────────────────┘

---Capture the current mapping for `mode`+`key` and return a closure that invokes it.
---If no mapping exists, the closure feeds the original key with the no-remap flag, falling through to vim's built-in behavior.
---@param mode string
---@param key string
---@return fun()
function M.keymap_fallback_wrapper(mode, key)
  local mapping = vim.fn.maparg(key, mode, false, true)

  return function()
    -- CASE1: No prior mapping → feed original key with no-remap, fall through to vim's built-in.
    if vim.tbl_isempty(mapping) then M.feedkeys(key); return end

    local is_expr = mapping.expr == 1

    -- CASE2: Non-expr callback → call it
    if mapping.callback and not is_expr then vim.schedule(mapping.callback); return end

    -- CASE3: Resolve to a key string -> then feed it.
    --   expr callback -> call it (returns the string)
    --   expr rhs      -> eval the expression
    --   plain rhs     -> use as-is
    local key
    if mapping.callback then key = mapping.callback()
    elseif is_expr then key = vim.api.nvim_eval(mapping.rhs)
    else key = mapping.rhs
    end

    if type(key) == "string" then M.feedkeys(key) end
  end
end


-- ┌──────────────────────────────────────────────────────────┐
-- │                        Highlight                         │
-- └──────────────────────────────────────────────────────────┘

---Define highlight groups this config names itself, as defaults (`default = true`) a colorscheme can override: now, and
---again after every colorscheme change, which clears them.
---@param owner string Names the augroup, so reloading the caller replaces its autocmd instead of adding one.
---@param groups table<string, vim.api.keyset.highlight>|fun(): table<string, vim.api.keyset.highlight> A function is called each time, for groups derived from the colorscheme's.
function M.default_hl(owner, groups)
  local function define()
    local hls = type(groups) == "function" and groups() or groups  --[[@as table<string, vim.api.keyset.highlight>]]
    for name, hl in pairs(hls) do
      vim.api.nvim_set_hl(0, name, vim.tbl_extend("force", hl, { default = true }))
    end
  end

  define()
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("fau_default_hl_" .. owner, { clear = true }),
    desc = "Define the default highlights again.",
    callback = define,
  })
end


-- ┌──────────────────────────────────────────────────────────┐
-- │                         Backdrop                         │
-- └──────────────────────────────────────────────────────────┘

---Creates a semi-transparent backdrop window behind the specified parent window.
---@param parent integer A valid window ID to anchor the backdrop to.
---@param opts? table Options for the backdrop. Supported keys: `blend` (number, default 60) and `bg` (string, default `fvim.colors.bg`).
function M.backdrop(parent, opts)
  local DEFAULT_OPTS = { blend = 60, bg = fvim.colors.bg }
  local BACKDROP_NAME = "FauBackdrop"
  local DEFAULT_INDEX = 50

  opts = vim.tbl_deep_extend("force", DEFAULT_OPTS, opts or {})

  if not vim.o.termguicolors or opts.blend >= 100 then return end
  if not vim.api.nvim_win_is_valid(parent) then return end

  vim.api.nvim_set_hl(0, BACKDROP_NAME, { bg = opts.bg })

  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"

  local win = vim.api.nvim_open_win(buf, false, {
    relative = "editor", row = 0, col = 0,
    width = vim.o.columns, height = vim.o.lines,
    focusable = false,
    style = "minimal",
    zindex = (vim.api.nvim_win_get_config(parent).zindex or DEFAULT_INDEX) - 1,
  })

  vim.wo[win].winhighlight = "Normal:FauBackdrop"
  vim.wo[win].winblend = opts.blend

  local function close()
    pcall(vim.api.nvim_win_close, win, true)
    pcall(vim.api.nvim_buf_delete, buf, true)
  end

  vim.api.nvim_create_autocmd({ "WinClosed", "WinEnter" }, {
    callback = function(event)
      local parent_alive = vim.api.nvim_win_is_valid(parent)
          and not vim.api.nvim_win_get_config(parent).hide
          and not (event.event == "WinClosed" and event.match == tostring(parent))

      if parent_alive then return end

      close()
      return true  -- NOTE: Remove the autocmd.
    end,
  })
end


-- ┌──────────────────────────────────────────────────────────┐
-- │                          Window                          │
-- └──────────────────────────────────────────────────────────┘

---Whether a main window could live in `win`: it is not floating, and not one of the pinned sidebars.
---@param win integer
---@return boolean
local function can_host_main(win)
  return vim.api.nvim_win_get_config(win).relative == "" and not vim.w[win].pinned_buf
end


---Whether `win` is a "main" window: one that could host a main buffer, and does.
---@param win integer
---@return boolean
function M.is_main_win(win)
  return can_host_main(win) and vim.bo[vim.api.nvim_win_get_buf(win)].buftype == ""
end


---Find the first "main" window in the current tabpage.
---Rather than give up, fall back to a window that could host one but is occupied by a panel, e.g. the dashboard.
---@return integer? win The matching window id, or nil if none qualifies.
function M.get_main_win()
  local occupied  ---@type integer?
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if M.is_main_win(w) then return w end
    if not occupied and can_host_main(w) then occupied = w end
  end
  return occupied
end


return M
