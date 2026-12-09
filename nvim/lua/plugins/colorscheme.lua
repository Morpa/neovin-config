-- Solarized Osaka: tema principal da configuração (o mesmo usado nos
-- dotfiles do craftzdog). Escolhido por ser bonito, ter bom contraste e
-- integrar com os principais plugins (snacks, cmp, which-key, gitsigns,
-- bufferline, treesitter, LSP e Mason).
--
-- transparent = true: o fundo do editor é o fundo do terminal (Ghostty),
-- então vale usar um tema Solarized lá também pra fechar o visual.
return {
  {
    "craftzdog/solarized-osaka.nvim",
    lazy = false,    -- tema ativo, carrega logo na inicialização
    priority = 1000, -- antes de qualquer outro plugin, evita "flash" sem cor
    opts = {
      style = "vivid",   -- variante mais saturada (a default é "dark")
      transparent = true -- fundo = fundo do terminal
    },
    config = function(_, opts)
      require("solarized-osaka").setup(opts)
      vim.cmd.colorscheme("solarized-osaka")
    end,
  },
}
