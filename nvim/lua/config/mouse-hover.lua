-- Hover com o mouse: passe o mouse sobre uma função/variável, espere ~0,5s e
-- aparece a documentação/tipo (o mesmo que o K), sem mover o cursor.
-- Liga/desliga com <leader>um. Depende do terminal enviar eventos de movimento
-- do mouse (Ghostty, kitty e iTerm2 enviam).
local M = {}

local enabled = true
local timer = assert(vim.uv.new_timer())
local last = { win = nil, line = nil, col = nil }
local float_win = nil

local function close_float()
  local win = float_win
  float_win = nil
  if win and vim.api.nvim_win_is_valid(win) then
    -- schedule + pcall: o mapeamento <expr> roda com a UI travada (textlock),
    -- onde fechar janelas dá erro (E565/E5108).
    vim.schedule(function() pcall(vim.api.nvim_win_close, win, true) end)
  end
end

local function show_hover(pos)
  local buf = vim.api.nvim_win_get_buf(pos.winid)
  if #vim.lsp.get_clients({ bufnr = buf }) == 0 then return end
  local params = {
    textDocument = vim.lsp.util.make_text_document_params(buf),
    position = { line = pos.line - 1, character = pos.column - 1 },
  }
  vim.lsp.buf_request(buf, "textDocument/hover", params, function(err, result)
    if err or not result or not result.contents then return end
    -- Só mostra se o mouse ainda estiver no mesmo lugar
    local now = vim.fn.getmousepos()
    if now.winid ~= pos.winid or now.line ~= pos.line then return end
    local lines = vim.lsp.util.convert_input_to_markdown_lines(result.contents)
    lines = vim.split(table.concat(lines, "\n"), "\n", { trimempty = true })
    if vim.tbl_isempty(lines) then return end
    close_float()
    local _, win = vim.lsp.util.open_floating_preview(lines, "markdown", {
      border = "rounded",
      max_width = 80,
      max_height = 20,
      focusable = false,
      focus = false,
      close_events = {}, -- fechamos nós mesmos ao mover o mouse
    })
    float_win = win
  end)
end

local function on_move()
  if not enabled then return end
  local pos = vim.fn.getmousepos()
  if pos.winid == float_win then return end -- mouse sobre o próprio popup
  if pos.winid == 0 or pos.line == 0 or pos.column == 0 then return end
  if last.win == pos.winid and last.line == pos.line and last.col == pos.column then return end
  last = { win = pos.winid, line = pos.line, col = pos.column }
  close_float()
  timer:stop()
  timer:start(500, 0, vim.schedule_wrap(function()
    local now = vim.fn.getmousepos()
    if now.winid == pos.winid and now.line == pos.line and now.column == pos.column
        and vim.api.nvim_win_is_valid(pos.winid) and vim.fn.mode() == "n" then
      show_hover(now)
    end
  end))
end

function M.setup()
  vim.o.mousemoveevent = true
  vim.keymap.set({ "n", "i", "v" }, "<MouseMove>", function()
    vim.schedule(on_move)
    return "<Ignore>"
  end, { expr = true, silent = true, desc = "Hover com o mouse" })

  vim.keymap.set("n", "<leader>um", function()
    enabled = not enabled
    if not enabled then close_float() end
    vim.notify("Hover com o mouse: " .. (enabled and "ligado" or "desligado"), vim.log.levels.WARN)
  end, { desc = "Alternar hover com o mouse" })
end

return M
