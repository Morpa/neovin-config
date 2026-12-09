-- Fonte ÚNICA dos language servers e formatters: o Mason baixa tudo sozinho
-- na inicialização. Antes essa lista vivia duplicada entre este arquivo e o
-- `MasonInstall ...` do install.sh — um Mac novo rodando só o Lazy sync ficava
-- sem LSP. Agora o install.sh não instala mais nada via Mason.
return {
  "WhoIsSethDaniel/mason-tool-installer.nvim",
  dependencies = { "mason.nvim" },
  opts = {
    ensure_installed = {
      -- Language servers
      "typescript-language-server",
      "rust-analyzer",
      "gopls",
      "lua-language-server",
      "tailwindcss-language-server",
      -- Formatters / linters (usados pelo conform, ver formatting.lua)
      "biome",
      "prettier",
      "stylua",
      "goimports",
    },
    run_on_start = true,   -- garante os tools toda vez que o Neovim abre
    auto_update = false,   -- não atualiza sozinho (evita quebrar versões de repente)
  },
}
