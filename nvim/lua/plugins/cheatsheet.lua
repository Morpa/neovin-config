-- Cheat sheet pesquisável dentro do Neovim (nvim/cheatsheet.txt, formato
-- "Descrição | comando-ou-tecla"). Abre com :Cheatsheet ou <leader>? num
-- picker do snacks.nvim. Substitui o cheatsheet.nvim, que exigia o Telescope.
local function open_cheatsheet()
  local path = vim.fn.stdpath("config") .. "/cheatsheet.txt"
  local ok, lines = pcall(vim.fn.readfile, path)
  if not ok then
    vim.notify("cheatsheet.txt não encontrado em " .. path, vim.log.levels.WARN)
    return
  end
  local items = {}
  for _, line in ipairs(lines) do
    if line ~= "" and not line:match("^#") then
      items[#items + 1] = { text = line }
    end
  end
  Snacks.picker({
    title = "Cheat sheet",
    items = items,
    format = "text",
    confirm = function(picker, item)
      picker:close()
      if item then vim.fn.setreg("+", (item.text:match("|%s*(.-)%s*$") or item.text)) end
    end,
  })
end

vim.api.nvim_create_user_command("Cheatsheet", open_cheatsheet, { desc = "Abrir cheat sheet" })

return {}
