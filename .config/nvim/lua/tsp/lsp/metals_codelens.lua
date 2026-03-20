local M = {}

local STATUS_PREFIX = {
  passed = "✓ ",
  failed = "✗ ",
  running = "⟳ ",
}

local session_state = setmetatable({}, { __mode = "k" })
local pending_runs = {}
local lens_state = {}
local handler_patched = false
local dap_patched = false
local on_win_patched = false

local function strip_status(title)
  if type(title) ~= "string" then
    return ""
  end

  for _, prefix in pairs(STATUS_PREFIX) do
    if vim.startswith(title, prefix) then
      return title:sub(#prefix + 1)
    end
  end

  return title
end

local function is_test_lens(command)
  if type(command) ~= "table" then
    return false
  end

  local title = strip_status(command.title or ""):lower()
  if title:find("test", 1, true) then
    return true
  end

  local arguments = command.arguments
  return type(arguments) == "table"
    and (arguments.requestData ~= nil or tostring(arguments.runType or ""):find("^test") ~= nil)
end

local function lens_key(row, command)
  return table.concat({
    tostring(row),
    command.command or "",
    strip_status(command.title or ""),
  }, "\31")
end

local function get_provider()
  for i = 1, 10 do
    local name, value = debug.getupvalue(vim.lsp.codelens.get, i)
    if name == "Provider" then
      return value
    end
  end
end

local function set_lens_status(bufnr, client_id, lens, status)
  if not (bufnr and client_id and lens and lens.command and status) then
    return
  end

  lens_state[bufnr] = lens_state[bufnr] or {}
  lens_state[bufnr][client_id] = lens_state[bufnr][client_id] or {}
  lens_state[bufnr][client_id][lens_key(lens.range.start.line, lens.command)] = status
end

local function clear_lens_status(bufnr, client_id, lens)
  local state = lens_state[bufnr] and lens_state[bufnr][client_id]
  if not (state and lens and lens.command) then
    return
  end

  state[lens_key(lens.range.start.line, lens.command)] = nil
end

local function apply_statuses(bufnr, client_id, row_lenses)
  local state = lens_state[bufnr] and lens_state[bufnr][client_id]
  if not state then
    return
  end

  for row, lenses in pairs(row_lenses) do
    for _, lens in ipairs(lenses) do
      if lens.command then
        lens.command.title = strip_status(lens.command.title or "")
      end
    end
  end
end

local function lens_status(bufnr, client_id, lens)
  local state = lens_state[bufnr] and lens_state[bufnr][client_id]
  if not (state and lens and lens.command) then
    return nil
  end

  return state[lens_key(lens.range.start.line, lens.command)]
end

local function status_highlight(status)
  if status == "passed" then
    return "TspMetalsCodelensPassed"
  elseif status == "failed" then
    return "TspMetalsCodelensFailed"
  elseif status == "running" then
    return "TspMetalsCodelensRunning"
  end
end

local function setup_highlights()
  vim.api.nvim_set_hl(0, "TspMetalsCodelensPassed", { link = "DiagnosticOk", default = true })
  vim.api.nvim_set_hl(0, "TspMetalsCodelensFailed", { link = "DiagnosticError", default = true })
  vim.api.nvim_set_hl(0, "TspMetalsCodelensRunning", { link = "DiagnosticWarn", default = true })
end

local function invalidate_row(bufnr, client_id, row)
  local provider = get_provider()
  local active = provider and provider.active and provider.active[bufnr]
  local state = active and active.client_state and active.client_state[client_id]
  if not (active and state) then
    return
  end

  active.row_version[row] = nil
  vim.api.nvim_buf_clear_namespace(bufnr, state.namespace, row, row + 1)
  vim.api.nvim__redraw({ buf = bufnr, valid = true, flush = false })
end

local function current_test_lens(client, bufnr, command)
  local row = vim.api.nvim_win_get_cursor(0)[1] - 1

  for _, item in ipairs(vim.lsp.codelens.get({ bufnr = bufnr, client_id = client.id })) do
    local lens = item.lens
    if lens.range.start.line == row and lens.command and lens.command.command == command.command and is_test_lens(lens.command) then
      return lens
    end
  end
end

local function finalize_session(session, status)
  local run = session_state[session]
  if not run then
    return
  end

  session_state[session] = nil
  set_lens_status(run.bufnr, run.client_id, run.lens, status)
  invalidate_row(run.bufnr, run.client_id, run.lens.range.start.line)
end

local failure_patterns = {
  "%f[%a]failures?[%f[%A]]",
  "%f[%a]failed[%f[%A]]",
  "test failed",
  "assertionerror",
  "comparisonfailure",
  "exception",
  "%*%*%* failed %*%*%*",
}

local function output_indicates_failure(output)
  if type(output) ~= "string" then
    return false
  end

  local text = output:lower()
  for _, pattern in ipairs(failure_patterns) do
    if text:find(pattern) then
      return true
    end
  end

  return false
end

local function install_dap_listeners()
  if dap_patched then
    return
  end

  local ok, dap = pcall(require, "dap")
  if not ok then
    return
  end

  local key = "tsp_metals_codelens"

  dap.listeners.after.event_initialized[key] = function(session)
    if not (session and session.config and session.config.type == "scala") then
      return
    end

    local run = table.remove(pending_runs, 1)
    if run then
      run.saw_failure = false
      session_state[session] = run
    end
  end

  dap.listeners.before.event_output[key] = function(session, body)
    local run = session_state[session]
    if not run then
      return
    end

    if output_indicates_failure(body and body.output) then
      run.saw_failure = true
    end
  end

  dap.listeners.before.event_stopped[key] = function(session, body)
    local run = session_state[session]
    if not run then
      return
    end

    local reason = body and body.reason
    if reason == "exception" then
      run.saw_failure = true
    end
  end

  dap.listeners.before.event_exited[key] = function(session, body)
    local run = session_state[session]
    if not run then
      return
    end

    local exit_code = body and body.exitCode
    if run.saw_failure then
      finalize_session(session, "failed")
    else
      finalize_session(session, exit_code == 0 and "passed" or "failed")
    end
  end

  dap.listeners.before.event_terminated[key] = function(session)
    local run = session_state[session]
    if not run then
      return
    end

    if run.saw_failure then
      finalize_session(session, "failed")
    else
      finalize_session(session, "passed")
    end
  end

  dap_patched = true
end

local function patch_codelens_handler()
  if handler_patched then
    return
  end

  local provider = get_provider()
  if not provider or not provider.handler then
    return
  end

  local original = provider.handler
  provider.handler = function(self, err, result, ctx)
    original(self, err, result, ctx)
    if not err then
      local state = self.client_state and self.client_state[ctx.client_id]
      if state then
        apply_statuses(self.bufnr, ctx.client_id, state.row_lenses)
      end
    end
  end

  handler_patched = true
end

local function patch_codelens_on_win()
  if on_win_patched then
    return
  end

  local provider = get_provider()
  if not provider or not provider.on_win then
    return
  end

  provider.on_win = function(self, toprow, botrow)
    local api = vim.api

    for row = toprow, botrow do
      if self.row_version[row] ~= self.version then
        for client_id, state in pairs(self.client_state) do
          local bufnr = self.bufnr
          local namespace = state.namespace

          api.nvim_buf_clear_namespace(bufnr, namespace, row, row + 1)

          local lenses = state.row_lenses[row]
          if lenses then
            table.sort(lenses, function(a, b)
              return a.range.start.character < b.range.start.character
            end)

            local indent = api.nvim_buf_call(bufnr, function()
              return vim.fn.indent(row + 1)
            end)

            local virt_lines = { { { string.rep(" ", indent), "LspCodeLensSeparator" } } }
            local virt_text = virt_lines[1]
            for _, lens in ipairs(lenses) do
              if not lens.command then
                local client = assert(vim.lsp.get_client_by_id(client_id))
                self:resolve(client, lens)
              else
                local status = lens_status(bufnr, client_id, lens)
                local prefix = STATUS_PREFIX[status]
                local prefix_hl = status_highlight(status)
                if prefix and prefix_hl then
                  virt_text[#virt_text + 1] = { prefix, prefix_hl }
                end
                virt_text[#virt_text + 1] = { strip_status(lens.command.title), "LspCodeLens" }
                virt_text[#virt_text + 1] = { " | ", "LspCodeLensSeparator" }
              end
            end

            if #virt_text > 1 then
              virt_text[#virt_text] = nil
            else
              virt_text[#virt_text + 1] = { "...", "LspCodeLens" }
            end

            api.nvim_buf_set_extmark(bufnr, namespace, row, 0, {
              virt_lines = virt_lines,
              virt_lines_above = true,
              virt_lines_overflow = "scroll",
              hl_mode = "combine",
            })
          end
          self.row_version[row] = self.version
        end
      end
    end

    if botrow == api.nvim_buf_line_count(self.bufnr) - 1 then
      for _, state in pairs(self.client_state) do
        api.nvim_buf_clear_namespace(self.bufnr, state.namespace, botrow, -1)
      end
    end
  end

  on_win_patched = true
end

function M.attach(client, bufnr)
  if client._tsp_metals_codelens_attached then
    return
  end

  setup_highlights()
  patch_codelens_handler()
  patch_codelens_on_win()
  install_dap_listeners()

  local run_command = client.commands["metals-run-session-start"]
  local debug_command = client.commands["metals-debug-session-start"]

  local function wrap(original)
    return function(command, context)
      if is_test_lens(command) then
        local lens = current_test_lens(client, bufnr, command)
        if lens then
          set_lens_status(bufnr, client.id, lens, "running")
          invalidate_row(bufnr, client.id, lens.range.start.line)
          for i = #pending_runs, 1, -1 do
            pending_runs[i] = nil
          end
          table.insert(pending_runs, {
            bufnr = bufnr,
            client_id = client.id,
            lens = lens,
          })
        end
      end

      return original(command, context)
    end
  end

  if run_command then
    client.commands["metals-run-session-start"] = wrap(run_command)
  end

  if debug_command then
    client.commands["metals-debug-session-start"] = wrap(debug_command)
  end

  client._tsp_metals_codelens_attached = true
end

return M
