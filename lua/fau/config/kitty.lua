local M = {}

M.in_kitty = vim.env.TERM == "xterm-kitty" or vim.env.KITTY_PID ~= nil

local function send(seq)
  if vim.api.nvim_ui_send then vim.api.nvim_ui_send(seq)
  else io.stdout:write(seq)
  end
end

-- ═══════════════════════ Keymappings ════════════════════════

---Set kitty's user variable `name` on this window, or clear it, for the `map --when-focus-on var:name` lines.
---@param name string
---@param on boolean
local function set_var(name, on)
  if M.in_kitty then send(("\x1b]1337;SetUserVar=%s%s\007"):format(name, on and "=MQo" or "")) end  -- MQo: 1, base64
end


---Mark this kitty window as Neovim's editor, or not, so kitty hands cmd+v to Neovim.
---@param on boolean
function M.claim_editor(on) set_var("in_editor", on) end


---Mark this kitty window as running Neovim, or not, so kitty passes ctrl+h/j/k/l on to `M.navigate`.
---@param on boolean
function M.claim_navigation(on) set_var("nvim_nav", on) end


-- ════════════════════ Window Navigation ═════════════════════

local kitty_side = { h = "left", j = "down", k = "up", l = "right" }  -- the words kitty's `neighboring_window` takes


---Focus the next window toward dir, and from Neovim's edge kitty's next pane (`map ctrl+h…` in `kitty.conf`).
---@param dir "h"|"j"|"k"|"l"
function M.navigate(dir)
  local win = vim.api.nvim_get_current_win()
  vim.cmd.wincmd(dir)
  local stayed = vim.api.nvim_get_current_win() == win
  if not (M.in_kitty and stayed and vim.api.nvim_win_get_config(win).relative == "") then return end  -- a float stays

  -- NOTE: `no_response`, or the reply arrives as keystrokes; `rc_from_nvim.py` in kitty's config lets this through.
  local request = vim.json.encode({
    cmd = "action", version = { 0, 30, 0 }, no_response = true,
    payload = { action = "neighboring_window " .. kitty_side[dir] },
  })
  send("\x1bP@kitty-cmd" .. request .. "\x1b\\")
end


-- ═══════════════════════ Remote Open ════════════════════════

-- NOTE: `SSH_CONNECTION` as well, because tmux leaves a stale `SSH_TTY` behind in the panes it opens later.
local in_ssh = (vim.env.SSH_TTY or vim.env.SSH_CONNECTION or "") ~= ""
local is_remote = M.in_kitty and in_ssh
local fallback = vim.ui.open


---Open a uri through kitty on the local machine when over ssh, otherwise with `vim.ui.open`.
---@param path string
---@param opt? table forwarded to `vim.ui.open`.
---@return vim.SystemObj? cmd nil when kitty opens it.
---@return string? err
function M.open(path, opt)
  if not (is_remote and (path:find("^%w+://") or path:find("^mailto:"))) then return fallback(path, opt) end

  -- Claim an old version: kitty rejects anything newer than itself, and this side cannot see which kitty it is.
  -- `no_response`, or the reply arrives as keystrokes. `open_url` is kitty's own opener, so it stays platform correct.
  -- IMPO: Needs `remote_control_password "" rc_from_nvim.py` in `kitty.conf`, which lets this through.
  local request = vim.json.encode({
    cmd = "action", version = { 0, 30, 0 }, no_response = true,
    payload = { action = "open_url " .. path },
  })
  send("\x1bP@kitty-cmd" .. request .. "\x1b\\")
end


if is_remote then
  vim.ui.open = M.open

  -- lazy.nvim opens uris with its own job instead of `vim.ui.open`.
  -- `LazyDone`: this module loads before `fau.lazy` puts lazy.nvim on the runtimepath.
  vim.api.nvim_create_autocmd("User", {
    pattern = "LazyDone",
    once = true,
    callback = function()
      local LazyUtil = require("lazy.util")
      local _lazy_open = LazyUtil.open
      function LazyUtil.open(uri, opts)
        if uri:find("^%w+://") then return M.open(uri) end
        return _lazy_open(uri, opts)
      end
    end,
  })
end


-- ═════════════════════ Scrollback Pager ═════════════════════

if vim.g.fvim_kitty_scrollback then
  vim.api.nvim_create_autocmd("StdinReadPost", {
    once = true,
    callback = function(ev)
      vim.bo[ev.buf].filetype = "kitty_scrollback"
      vim.api.nvim_open_term(ev.buf, {})  -- A terminal buffer turns the text's color codes back into colors.
      -- NOTE: No program reads keys here, so terminal mode (`i`, `a`, ...) would only trap them, `esc` included.
      vim.api.nvim_create_autocmd("TermEnter", { buffer = ev.buf, command = "stopinsert" })
    end,
  })

  vim.api.nvim_create_autocmd("UIEnter", {
    once = true,
    callback = function() vim.schedule(function() vim.cmd("$") end) end,
  })
end


return M
