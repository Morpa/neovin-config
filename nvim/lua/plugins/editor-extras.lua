-- Extras de edição: TODO/FIXME destacados e nome do arquivo flutuante.
return {
  -- Destaca TODO, FIXME, HACK, NOTE nos comentários; ]t / [t pulam entre eles
  -- e <leader>xt lista todos no Trouble.
  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
    keys = {
      { "]t", function() require("todo-comments").jump_next() end, desc = "Próximo TODO" },
      { "[t", function() require("todo-comments").jump_prev() end, desc = "TODO anterior" },
      { "<leader>xt", "<cmd>Trouble todo toggle<CR>", desc = "Lista de TODOs" },
    },
  },

  -- Nome do arquivo flutuando no canto de cada janela (útil com splits), com
  -- ícone e marca [+] quando há alterações não salvas.
  {
    "b0o/incline.nvim",
    event = "VeryLazy",
    config = function()
      require("incline").setup({
        window = { margin = { vertical = 0, horizontal = 1 }, zindex = 10 },
        hide = { cursorline = "smart" },
        render = function(props)
          local filename = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ":t")
          if filename == "" then filename = "[sem nome]" end
          if vim.bo[props.buf].modified then filename = "[+] " .. filename end
          local icon, hl = require("mini.icons").get("file", filename)
          return { { icon, group = hl }, { " " }, { filename } }
        end,
      })
    end,
  },

  -- Link do GitHub para a linha/seleção atual (<leader>gy copia, <leader>gY abre no navegador).
  {
    "linrongbin16/gitlinker.nvim",
    cmd = "GitLink",
    opts = {},
    keys = {
      { "<leader>gy", "<cmd>GitLink<CR>", mode = { "n", "v" }, desc = "Copiar link do GitHub" },
      { "<leader>gY", "<cmd>GitLink!<CR>", mode = { "n", "v" }, desc = "Abrir no GitHub" },
    },
  },
}
