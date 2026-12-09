-- Mostra a cor real de códigos de cor no texto (#ff0000, rgb(...)) e das
-- classes do Tailwind (bg-red-500), como um quadradinho/fundo colorido.
return {
  "brenoprata10/nvim-highlight-colors",
  event = { "BufReadPre", "BufNewFile" },
  opts = {
    render = "background",
    enable_tailwind = true,
  },
}
