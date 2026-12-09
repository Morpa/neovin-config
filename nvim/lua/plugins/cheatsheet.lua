-- Cheat sheet completa e pesquisável dentro do próprio Neovim: não só
-- atalhos, também comandos e fluxos comuns (ver nvim/cheatsheet.txt). Abre
-- com :Cheatsheet, <leader>? ou Cmd+? — a busca fuzzy é feita pelo Telescope,
-- que aqui existe SÓ como dependência deste plugin (a busca de arquivos/texto
-- usa os pickers do snacks.nvim). Não adianta remover o Telescope sem trocar
-- o :Cheatsheet junto.
return {
  "sudormrfbin/cheatsheet.nvim",
  cmd = "Cheatsheet",
  dependencies = {
    "nvim-telescope/telescope.nvim",
    "nvim-lua/plenary.nvim",
  },
  config = function()
    require("cheatsheet").setup({
      -- Só a cheat sheet personalizada deste repo (nvim/cheatsheet.txt, lida
      -- automaticamente de ~/.config/nvim/cheatsheet.txt); sem os bundles
      -- genéricos de linguagens/plugins que vêm por padrão (ficaria poluído).
      bundled_cheatsheets = false,
      bundled_plugin_cheatsheets = false,
      include_only_installed_plugins = true,
    })
  end,
}
