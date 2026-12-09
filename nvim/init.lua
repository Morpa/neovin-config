-- Ponto de entrada do Neovim. Carrega, em ordem:
-- 1. cache de módulos do próprio Neovim (acelera a inicialização)
-- 2. opções gerais (lua/config/options.lua)
-- 3. atalhos de teclado (lua/config/keymaps.lua)
-- 4. bootstrap do lazy.nvim + carregamento de todos os plugins em lua/plugins/*.lua
-- 5. helpers customizados (hover-helper, samurai-dojo, etc)

-- Cache de módulos Lua: compila e guarda os módulos carregados, o que reduz
-- bastante o tempo de startup. Precisa estar antes de require() de qualquer coisa.
if vim.loader then
  vim.loader.enable()
end

require("config.options")
require("config.keymaps")
require("config.lazy")
require("config.autocmds")
require("config.mouse-hover").setup()          -- Hover com o mouse (documentação ao passar por cima)
require("config.hover-helper").setup()       -- Setup do helper de hover/documentação
require("config.samurai-dojo").setup()       -- Setup da filosofia Samurai Code
