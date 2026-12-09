-- Recursos modernos do Neovim: breadcrumbs, symbol outline, smart highlights, etc.

return {
  -- Breadcrumbs: mostra o caminho de navegação (type > method > linha) como no VSCode
  {
    "SmiteshP/nvim-navic",
    dependencies = "neovim/nvim-lspconfig",
    config = function()
      require("nvim-navic").setup({
        icons = {
          File = "📄 ",
          Module = "📦 ",
          Namespace = "🔒 ",
          Package = "📦 ",
          Class = "🏛️  ",
          Method = "🔧 ",
          Property = "🎯 ",
          Field = "📍 ",
          Constructor = "🔨 ",
          Enum = "📋 ",
          Interface = "🔌 ",
          Function = "ƒ ",
          Variable = "📦 ",
          Constant = "🔴 ",
          String = "📄 ",
          Number = "🔢 ",
          Boolean = "✓ ",
          Array = "📊 ",
          Object = "⚙️  ",
          Operator = "➕ ",
          TypeParameter = "🔤 ",
        },
        highlight = true,
        separator = " > ",
      })

      -- Os breadcrumbs aparecem na statusline via lualine (configurado em
      -- ui.lua). Aqui havia um segundo lualine.setup() que era sobrescrito
      -- pelo do ui.lua — o navic nunca chegava a aparecer de verdade.
    end,
  },

  -- Symbol Outline: mostra a estrutura do arquivo (classes, funções, etc.) como no VSCode
  {
    "simrat39/symbols-outline.nvim",
    config = function()
      require("symbols-outline").setup({
        highlight_hovered_item = true,
        show_guides = true,
        auto_preview = true,
        position = "right",
        width = 25,
      })
    end,
    keys = {
      { "<leader>so", ":SymbolsOutline<CR>", desc = "Alternar symbol outline" },
    },
  },

  -- nvim-treesitter-context: mostra o contexto (função/classe) enquanto você scrolla
  {
    "nvim-treesitter/nvim-treesitter-context",
    dependencies = "nvim-treesitter/nvim-treesitter",
    config = function()
      require("treesitter-context").setup({
        enable = true,
        max_lines = 0,
        min_window_height = 0,
        line_numbers = true,
        multiline_threshold = 20,
        trim_scope = "outer",
        mode = "cursor",
        separator = nil,
        zindex = 20,
      })
    end,
  },

  -- Twilight: escurece o código fora do escopo atual enquanto você trabalha
  {
    "folke/twilight.nvim",
    config = function()
      require("twilight").setup({
        dimming = {
          alpha = 0.25,
          color = { "Normal", "#ffffff" },
          term_blend = 45,
        },
        context = 10,
        line_numbers = false,
      })
    end,
    keys = {
      { "<leader>uw", ":Twilight<CR>", desc = "Alternar twilight (focus mode)" },
    },
  },

  -- vim-illuminate: destaca automaticamente todas as ocorrências da palavra sob o cursor (sem Ctrl+D)
  {
    "RRethy/vim-illuminate",
    config = function()
      require("illuminate").configure({
        providers = {
          "lsp",
          "treesitter",
          "regex",
        },
        delay = 100,
        large_file_cutoff = 2000,
        large_file_overrides = {
          providers = { "lsp" },
        },
      })
    end,
  },

  -- Gitsigns está configurado uma única vez, em git.lua (com os atalhos de
  -- stage/reset/blame). Havia um segundo bloco aqui, com outro setup() — o
  -- último a rodar vencia e ninguém sabia qual config valia.

  -- Navbuddy: navegação ao estilo "Go to symbol" de forma interativa
  {
    "SmiteshP/nvim-navbuddy",
    dependencies = {
      "SmiteshP/nvim-navic",
      "MunifTanjim/nui.nvim"
    },
    config = function()
      require("nvim-navbuddy").setup({
        icons = {
          File = "📄",
          Module = "📦",
          Namespace = "🔒",
          Package = "📦",
          Class = "🏛️",
          Method = "🔧",
          Property = "🎯",
          Field = "📍",
          Constructor = "🔨",
          Enum = "📋",
          Interface = "🔌",
          Function = "ƒ",
          Variable = "📦",
          Constant = "🔴",
          String = "📄",
          Number = "🔢",
          Boolean = "✓",
          Array = "📊",
          Object = "⚙️",
          Operator = "➕",
          TypeParameter = "🔤",
          Null = "Ø",
        },
      })
    end,
    keys = {
      { "<leader>nb", ":Navbuddy<CR>", desc = "Navbuddy (go to symbol)" },
    },
  },

  -- Colorizer: colore automaticamente hex colors, rgb(), etc. no seu código.
  -- catgoose/nvim-colorizer.lua é o fork mantido do norcalli (arquivado): o
  -- antigo chamava vim.tbl_flatten, deprecado desde o Neovim 0.11, e jogava
  -- um aviso no messages toda vez que um arquivo abria.
  {
    "catgoose/nvim-colorizer.lua",
    event = "BufReadPre", -- só carrega quando um arquivo vai abrir
    opts = {
      filetypes = {
        "*", -- highlight em todos os filetypes
        css = { rgb_fn = true },
        html = { names = false },
      },
      user_default_options = { names = true },
    },
  },
}
