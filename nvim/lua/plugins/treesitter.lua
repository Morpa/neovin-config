-- Treesitter: faz o Neovim entender a estrutura real do código (não só regex),
-- o que dá highlight muito mais preciso — perto do que o Zed entrega por padrão.
--
-- Usamos a branch "main" (a mantida ativamente) em vez da "master" (arquivada)
-- porque a "master" não acompanha o Neovim recente e causava erro de highlight
-- ("attempt to call method 'range'").
return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    lazy = false,
    config = function()
      require("nvim-treesitter").setup()
    end,
  },
  -- Instala sozinho o parser da linguagem de qualquer arquivo que você abrir
  -- e liga o highlight (a branch "main" não faz nenhum dos dois). Substitui a
  -- lista fixa de linguagens + o autocmd de FileType que existiam aqui.
  {
    "mks-h/treesitter-autoinstall.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    lazy = false,
    opts = {},
  },
}
