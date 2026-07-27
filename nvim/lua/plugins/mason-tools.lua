-- Garante que os formatters usados em formatting.lua (prettier, stylua, goimports)
-- sejam baixados automaticamente pelo Mason. rustfmt já vem com o toolchain do
-- Rust que você já tem instalado, então não precisa entrar nessa lista.
return {
  "WhoIsSethDaniel/mason-tool-installer.nvim",
  dependencies = { "mason.nvim" },
  opts = {
    ensure_installed = { "prettier", "stylua", "goimports" },
  },
}
