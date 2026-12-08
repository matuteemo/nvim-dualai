-- Claude and agy share the right panel as tabs: one at a time, using the full panel.
local M = {}

local ORDER = { "claude", "agy" }
local LABEL = {
  claude = "󰚩 Claude",
  agy = "  agy",
}
M.active = "claude"

local resize_timers = {}

local function load_sidekick()
  pcall(function()
    require("lazy").load({ plugins = { "sidekick.nvim" } })
  end)
end

local function other(name)
  return name == "claude" and "agy" or "claude"
end

local function find_running_term(name, cwd)
  local Terminal = require("sidekick.cli.terminal")
  for _, t in pairs(Terminal.terminals) do
    if t.tool and t.tool.name == name and t.cwd == cwd and t:is_running() then
      return t
    end
  end
end

-- sidekick's t:is_open() only checks that the window exists, not that it still shows t.buf.
-- If a file was opened in that window (e.g. after :q), clear the stale reference.
local function is_actually_open(t)
  if not (t and t:is_open()) then
    return false
  end
  if not t:buf_valid() or vim.api.nvim_win_get_buf(t.win) ~= t.buf then
    t.win = nil
    return false
  end
  return true
end

local function open_in_tab(t)
  return is_actually_open(t) and vim.api.nvim_win_get_tabpage(t.win) == vim.api.nvim_get_current_tabpage()
end

local function current_visible(cwd)
  local cur_tool = vim.w.sidekick_cli
  if cur_tool and LABEL[cur_tool.name] and vim.bo.buftype == "terminal" then
    return cur_tool.name
  end
  for _, name in ipairs(ORDER) do
    if open_in_tab(find_running_term(name, cwd)) then
      return name
    end
  end
end

-- Counts non-blank lines to detect agy collapsed down to just its bottom bar.
local function looks_collapsed(t)
  if not (t and t:buf_valid()) then
    return false
  end
  local lines = vim.api.nvim_buf_get_lines(t.buf, 0, -1, false)
  local non_empty = 0
  for _, line in ipairs(lines) do
    if line:match("%S") then
      non_empty = non_empty + 1
      if non_empty > 2 then
        return false
      end
    end
  end
  return true
end

-- Forces a TUI (like agy) to redraw its screen, keeping its text and conversation.
function M.refresh(t)
  if not t then
    load_sidekick()
    local cwd = require("sidekick.cli.session").cwd()
    local cur = current_visible(cwd)
    t = cur and find_running_term(cur, cwd) or nil
  end
  if not (t and t:is_running() and is_actually_open(t)) then
    return
  end
  if t.pids and t.pids[1] then
    pcall(vim.uv.kill, t.pids[1], "sigwinch")
  end
  vim.api.nvim_win_call(t.win, function()
    local total = vim.api.nvim_buf_line_count(t.buf)
    local height = vim.api.nvim_win_get_height(t.win)
    if total <= height then
      vim.fn.winrestview({ topline = 1, leftcol = 0 })
    end
  end)
end

local function schedule_refresh(t, delay_ms, only_if_collapsed)
  if not (t and t.id) then
    return
  end
  if resize_timers[t.id] then
    resize_timers[t.id]:stop()
    resize_timers[t.id]:close()
    resize_timers[t.id] = nil
  end
  local timer = assert(vim.uv.new_timer())
  resize_timers[t.id] = timer
  timer:start(
    delay_ms or 150,
    0,
    vim.schedule_wrap(function()
      if resize_timers[t.id] == timer then
        resize_timers[t.id] = nil
      end
      if not timer:is_closing() then
        timer:stop()
        timer:close()
      end
      if not (t:is_running() and is_actually_open(t)) then
        return
      end
      if not only_if_collapsed or looks_collapsed(t) then
        M.refresh(t)
      end
    end)
  )
end

local function ensure_term(name)
  load_sidekick()
  local Session = require("sidekick.cli.session")
  Session.setup()
  local cwd = Session.cwd()
  local existing = find_running_term(name, cwd)
  if existing then
    is_actually_open(existing)
    Session.attach(existing)
    return existing, true
  end
  local tool = require("sidekick.config").get_tool(name)
  local bin = tool and tool.cmd and tool.cmd[1]
  if not bin or vim.fn.executable(bin) == 0 then
    vim.notify(("`%s` is not installed."):format(bin or name), vim.log.levels.ERROR)
    return nil, false
  end
  local term = Session.new({ tool = name, backend = "terminal", cwd = cwd })
  return Session.attach(term), false
end

local function safe_hide(t)
  if not is_actually_open(t) then
    return
  end
  t:hide()
end

-- Guard autocmds:
-- 1) If a regular file opens in the sidekick window (e.g. after :q), restore editor options and release t.win.
-- 2) If an agy window is resized and collapses to one line, redraw it with SIGWINCH.
local augroup = vim.api.nvim_create_augroup("ai_dual_guard", { clear = true })

vim.api.nvim_create_autocmd("BufWinEnter", {
  group = augroup,
  callback = function(ev)
    if vim.bo[ev.buf].buftype == "terminal" then
      return
    end
    local win = vim.api.nvim_get_current_win()
    if not vim.w[win].sidekick_cli then
      return
    end
    local sid = vim.w[win].sidekick_session_id
    vim.w[win].sidekick_cli = nil
    vim.w[win].sidekick_session_id = nil
    vim.wo[win].winbar = ""
    vim.wo[win].winfixwidth = false
    vim.wo[win].winfixheight = false
    vim.wo[win].number = vim.go.number
    vim.wo[win].relativenumber = vim.go.relativenumber
    vim.wo[win].signcolumn = vim.go.signcolumn
    vim.wo[win].statuscolumn = vim.go.statuscolumn
    vim.wo[win].scrolloff = vim.go.scrolloff
    vim.wo[win].winhighlight = ""

    if sid and package.loaded["sidekick.cli.terminal"] then
      local t = require("sidekick.cli.terminal").get(sid)
      if t and t.win == win then
        t.win = nil
      end
    end
  end,
})

vim.api.nvim_create_autocmd("WinResized", {
  group = augroup,
  callback = function()
    if not package.loaded["sidekick.cli.terminal"] then
      return
    end
    local Terminal = require("sidekick.cli.terminal")
    for _, t in pairs(Terminal.terminals) do
      if t.tool and t.tool.name == "agy" and t:is_running() and is_actually_open(t) then
        schedule_refresh(t, 200, true)
      end
    end
  end,
})

-- :q on the last file left only the AI panel, full screen: no editor to return to,
-- and the resize garbles agy. Before the window closes, open another one beside it
-- (so the panel keeps its width) and show the dashboard there.
vim.api.nvim_create_autocmd("WinClosed", {
  group = augroup,
  callback = function(ev)
    local closing = tonumber(ev.match)
    if not (closing and vim.api.nvim_win_is_valid(closing)) or vim.w[closing].sidekick_cli then
      return
    end
    if vim.api.nvim_win_get_config(closing).relative ~= "" then
      return
    end
    if vim.bo[vim.api.nvim_win_get_buf(closing)].filetype == "neo-tree" then
      return
    end
    local has_ai = false
    for _, w in ipairs(vim.api.nvim_tabpage_list_wins(vim.api.nvim_win_get_tabpage(closing))) do
      if w ~= closing and vim.api.nvim_win_get_config(w).relative == "" then
        if vim.w[w].sidekick_cli then
          has_ai = true
        elseif vim.bo[vim.api.nvim_win_get_buf(w)].filetype ~= "neo-tree" then
          return -- another editor window remains: nothing to do
        end
      end
    end
    if not has_ai then
      return
    end
    local buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].bufhidden = "wipe"
    local ok, win = pcall(vim.api.nvim_open_win, buf, false, { split = "left", win = closing })
    if not ok then
      return
    end
    vim.schedule(function()
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_set_current_win(win)
        pcall(function()
          Snacks.dashboard.open({ win = win })
        end)
      end
    end)
  end,
})

-- Shows `name` in the right panel.
-- Hides the other tool first (if running) to avoid a double split / SIGWINCH,
-- and does NOT pre-start the other one hidden: TUIs (like agy) get garbled when started without a window.
function M.show(name)
  load_sidekick()
  local Session = require("sidekick.cli.session")
  Session.setup()
  local cwd = Session.cwd()

  local target = name or M.active
  local other_name = other(target)
  local o = find_running_term(other_name, cwd)
  if o then
    safe_hide(o)
  end

  local t, was_existing = ensure_term(target)
  if not t then
    return nil, o
  end
  M.active = target

  local was_open = is_actually_open(t)
  if was_open and not open_in_tab(t) then
    safe_hide(t) -- it was on another tabpage: bring it to this one
    was_open = false
  end
  t:show()
  if open_in_tab(t) then
    t:focus()
    -- When reopening an already started agy, sync its TUI to the final size (winbar applied)
    if target == "agy" and was_existing and not was_open then
      schedule_refresh(t, 120, false)
    end
  end
  return t, o
end

-- Global click handlers for the winbar tabs: _G.ai_dual_select_claude, _G.ai_dual_select_agy
for _, name in ipairs(ORDER) do
  _G["ai_dual_select_" .. name] = function()
    M.show(name)
  end
end

-- Panel tab bar (sidekick rewrites window options, so it is set through cli.win.wo).
function M.winbar()
  local win = vim.g.statusline_winid or 0 -- nil when another plugin evaluates the bar outside a redraw
  local tool = vim.api.nvim_win_is_valid(win) and vim.w[win].sidekick_cli
  local active_name = tool and tool.name
  if not LABEL[active_name] then
    return ""
  end

  local parts = { "%#AiDualBar# " }
  for _, name in ipairs(ORDER) do
    local is_active = name == active_name
    local hl = is_active and "AiDualTabActive" or "AiDualTabInactive"
    local sep_hl = is_active and "AiDualTabActiveSep" or "AiDualTabInactiveSep"
    local click = "ai_dual_select_" .. name
    parts[#parts + 1] = ("%%@v:lua.%s@%%#%s#%%#%s# %s %%#%s#%%X "):format(click, sep_hl, hl, LABEL[name], sep_hl)
  end
  parts[#parts + 1] = "%=%#AiDualHint#Alt-t ⇄ %#AiDualBar#"
  return table.concat(parts)
end

function M.switch()
  load_sidekick()
  local cwd = require("sidekick.cli.session").cwd()
  local cur = current_visible(cwd) or M.active
  return M.show(other(cur))
end

function M.hide_both()
  load_sidekick()
  local cwd = require("sidekick.cli.session").cwd()
  for _, name in ipairs(ORDER) do
    local t = find_running_term(name, cwd)
    if t then
      safe_hide(t)
    end
  end
end

function M.toggle_both()
  load_sidekick()
  local cwd = require("sidekick.cli.session").cwd()
  if current_visible(cwd) then
    return M.hide_both()
  end
  M.show()
end

function M.send_both()
  load_sidekick()
  local cli = require("sidekick.cli")
  local Util = require("sidekick.util")
  local msg, text = cli.render({ msg = "{this}" })
  if not text or msg == "" then
    vim.notify("No context or selection to send.", vim.log.levels.WARN)
    return
  end
  Util.exit_visual_mode()
  local a, o = M.show()
  if not o then
    o = ensure_term(other(M.active))
    if o then
      safe_hide(o)
    end
  end
  if a then
    a:send(a.tool:format(vim.deepcopy(text)) .. "\n")
  end
  if o and o:is_running() and o.send_queue then
    -- not :send(), which would open its window over the active tab
    table.insert(o.send_queue, o.tool:format(vim.deepcopy(text)) .. "\n")
  end
end

return M
