-- Oil: edita o sistema de arquivos como se fosse um buffer de texto normal —
-- renomear, criar, apagar ou mover arquivos é só editar linhas e salvar (:w).
-- Complementa o explorador do snacks.nvim (árvore fixa) com uma edição rápida em float.
return {
  "stevearc/oil.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  opts = {
    -- Mostra arquivos ocultos (dotfiles) por padrão. O oil não filtra
    -- arquivos ignorados pelo git, então só o show_hidden é necessário.
    view_options = { show_hidden = true },
  },
  keys = {
    {
      "-",
      function() require("oil").toggle_float() end,
      desc = "Abrir explorador de arquivos (oil)",
    },
  },
}
