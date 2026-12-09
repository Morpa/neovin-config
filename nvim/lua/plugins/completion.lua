-- Autocomplete enquanto você digita (LSP, snippets, caminhos, buffer).
-- blink.cmp: mais rápido que o nvim-cmp (fuzzy em Rust), traz snippets nativos
-- e auto-brackets (fechar "()" ao aceitar uma função), então não precisa de
-- LuaSnip, cmp-* nem integração com autopairs.
return {
  "saghen/blink.cmp",
  version = "1.*", -- usa o binário pré-compilado do fuzzy matcher
  event = "InsertEnter",
  dependencies = { "rafamadriz/friendly-snippets" }, -- snippets prontos (JS, Python, etc.)
  opts = {
    -- Tab "esperto", com prioridade:
    -- 1. sugestão fantasma do Copilot visível -> aceita ela;
    -- 2. menu aberto -> próximo item;
    -- 3. dentro de um snippet -> próximo campo;
    -- 4. senão, Tab normal (indentar etc).
    keymap = {
      preset = "default", -- C-n/C-p navegam, C-y aceita, C-space abre, C-e fecha
      ["<Tab>"] = {
        function()
          local ok, suggestion = pcall(require, "copilot.suggestion")
          if ok and suggestion.is_visible() then
            suggestion.accept()
            return true
          end
        end,
        "select_next",
        "snippet_forward",
        "fallback",
      },
      ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
      ["<CR>"] = { "accept", "fallback" },
      ["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
      ["<C-e>"] = { "hide", "fallback" }, -- sem menu, cai no dismiss do Copilot
      ["<C-b>"] = { "scroll_documentation_up", "fallback" },
      ["<C-f>"] = { "scroll_documentation_down", "fallback" },
    },
    completion = {
      menu = { border = "rounded" },
      documentation = { auto_show = true, auto_show_delay_ms = 200, window = { border = "rounded" } },
    },
    -- A assinatura de função já é do lsp_signature.nvim (hover.lua).
    signature = { enabled = false },
    sources = {
      default = { "lsp", "path", "snippets", "buffer" },
      per_filetype = {
        -- API do Neovim no init.lua (substitui o antigo cmp-nvim-lua)
        lua = { inherit_defaults = true, "lazydev" },
      },
      providers = {
        lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
      },
    },
  },
}
