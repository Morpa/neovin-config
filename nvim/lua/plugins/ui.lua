-- Fecha o painel do explorer se já estiver aberto (procurando a janela pelo
-- filetype que o snacks.nvim usa pros seus buffers de picker/explorer);
-- senão, abre. Dá o comportamento de "toggle" que Cmd+B e <leader>e esperam.
local function toggle_explorer()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[buf].filetype == "snacks_picker_list" then
      vim.api.nvim_win_close(win, true)
      return
    end
  end
  Snacks.explorer()
end

return {
  -- Statusline (barra inferior com nome do arquivo, posição do cursor, git branch etc.)
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-mini/mini.icons" },
    event = "VeryLazy",
    config = function()
      -- Breadcrumbs do nvim-navic (caminho type > method > linha) na statusline.
      -- Antes isso era um segundo lualine.setup() dentro de modern-features.lua,
      -- que era sobrescrito por este e nunca aparecia.
      local function breadcrumbs()
        local ok, navic = pcall(require, "nvim-navic")
        if not ok or not navic.is_available() then return "" end
        return navic.get_location()
      end

      require("lualine").setup({
        options = {
          theme = "auto", -- segue o colorscheme ativo (solarized-osaka)
          globalstatus = true,
        },
        sections = {
          lualine_c = {
            { breadcrumbs, cond = function() return breadcrumbs() ~= "" end },
          },
          lualine_y = {
            "progress", -- mantém o que já vinha por padrão (% do arquivo)
          },
        },
      })
    end,
  },

  -- Barra de abas no topo, mostrando cada buffer aberto como uma "tab" — igual ao Zed
  {
    "akinsho/bufferline.nvim",
    version = "*",
    dependencies = { "nvim-mini/mini.icons" },
    event = "VeryLazy",
    config = function()
      require("bufferline").setup({
        options = {
          diagnostics = "nvim_lsp", -- mostra contagem de erros/avisos na aba
          -- "slant" desenhava triângulos brancos por causa do fundo transparente;
          -- "thin" é só uma linha fina e combina com qualquer fundo.
          separator_style = "thin",
          indicator = { style = "underline" }, -- sublinha a aba ativa
          show_buffer_close_icons = false,
          show_close_icon = false,
          max_name_length = 24,
          always_show_bufferline = true,
          -- reserva o espaço da árvore de arquivos, senão as abas começam
          -- desenhando por cima dela em vez de começar depois
          offsets = {
            -- O painel do explorer do snacks não é uma janela "normal": é um
            -- container com filetype `snacks_layout_box` que segura os floats
            -- da lista e do input. O bufferline só olha o filetype da janela
            -- de topo do layout, por isso o valor antigo ("snacks_picker_list")
            -- nunca casava e a aba era desenhada por cima do painel.
            {
              filetype = "snacks_layout_box",
              highlight = "Directory",
              separator = true,
            },
          },
        },
      })
    end,
  },

  -- Painel de arquivos lateral (explorer do snacks.nvim), igual ao painel
  -- esquerdo do Zed. Abre sozinho ao iniciar com `nvim <pasta>`
  -- (replace_netrw); Cmd+B / <leader>e alternam mostrar/esconder.
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    config = function(_, opts)
      require("snacks").setup(opts)
      -- O snacks tem `picker.ui_select = true` (usa o próprio picker no lugar
      -- do vim.ui.select), mas nem sempre aplica sozinho — depende de quando o
      -- módulo do picker é carregado. Garantimos aqui, já que o
      -- telescope-ui-select saiu de cena: sem isso, Mason e code actions
      -- voltariam pro inputlist feio do Neovim.
      vim.ui.select = Snacks.picker.select
      -- Registra o atalho de liga/desliga do dim (usa o helper de toggle do
      -- próprio snacks, que também mostra a descrição no which-key).
      Snacks.toggle.dim():map("<leader>ud")

      -- Se a última janela de arquivo foi fechada e só sobrou o explorer, sai do
      -- Neovim (senão o :q precisa de 2x). Não usamos o `auto_close` do picker
      -- porque ele fecha o explorer ao perder o foco.
      vim.api.nvim_create_autocmd("WinClosed", {
        callback = function()
          vim.schedule(function()
            local normal, explorer = 0, false
            for _, win in ipairs(vim.api.nvim_list_wins()) do
              local ft = vim.bo[vim.api.nvim_win_get_buf(win)].filetype
              if vim.api.nvim_win_get_config(win).relative == "" then
                if ft:match("^snacks_") then explorer = true else normal = normal + 1 end
              end
            end
            if explorer and normal == 0 then vim.cmd("silent! quitall") end
          end)
        end,
      })

      -- Explorer sempre aberto na direita ao iniciar (com ou sem arquivo/pasta
      -- no comando). Depois de abrir, devolve o foco pro editor.
      vim.api.nvim_create_autocmd("VimEnter", {
        once = true,
        callback = function()
          -- Espera o replace_netrw (nvim <pasta>) terminar pra não abrir dois explorers.
          vim.defer_fn(function()
            local open = false
            for _, win in ipairs(vim.api.nvim_list_wins()) do
              local ft = vim.bo[vim.api.nvim_win_get_buf(win)].filetype
              if ft == "snacks_picker_list" or ft == "snacks_layout_box" then open = true end
            end
            if not open then
              local main = vim.api.nvim_get_current_win()
              Snacks.explorer()
              -- O picker abre com o foco (e o modo insert) no campo de busca do
              -- explorer; sem devolver o foco ao editor, o primeiro comando
              -- digitado cairia ali e precisaria ser repetido.
              vim.defer_fn(function()
                if vim.api.nvim_win_is_valid(main) then
                  vim.cmd("stopinsert")
                  vim.api.nvim_set_current_win(main)
                end
              end, 200)
            end
          end, 100)
        end,
      })
    end,
    opts = {
      explorer = {
        replace_netrw = true, -- abre sozinho no lugar do netrw ao iniciar numa pasta
      },
      -- Configuração do picker do explorer (o bloco `explorer` acima só aceita
      -- replace_netrw/trash). hidden/ignored ficam na fonte do picker.
      picker = {
        sources = {
          explorer = {
            hidden = true,  -- mostra arquivos ocultos (dotfiles) por padrão
            ignored = true, -- mostra arquivos ignorados pelo git por padrão
            layout = { layout = { position = "right" } }, -- explorer na direita
          },
        },
        -- Pickers (arquivos, grep, buffers...) abrem ocupando quase toda a
        -- tela, como no dotfiles do craftzdog (padrão é bem menor).
        layouts = {
          default = { layout = { width = 0.9, height = 0.9 } },
        },
      },
      -- Lazygit num float do próprio snacks (substitui o lazygit.nvim, que
      -- precisava de autocmds pra entrar em modo insert e pro <C-q> fechar).
      -- Requer o binário `lazygit` (instalado pelo install.sh).
      lazygit = {
        enabled = true,
        configure = true, -- aplica o preset nvim-remote e sincroniza o tema
      },
      -- Guias de indentação (substitui o indent-blankline.nvim), com a guia
      -- do escopo/bloco atual destacada.
      indent = {},
      -- Escurece o código fora do escopo atual quando ligado; começa
      -- desligado, liga/desliga com <leader>ud (ver keymap abaixo).
      dim = {},
      -- Destaca automaticamente outras ocorrências do símbolo sob o cursor
      -- (via LSP document highlight), sem precisar apertar nada.
      words = {},
      -- Notificações no canto da tela (substitui o nvim-notify); só avisos e erros.
      notifier = { enabled = true, level = vim.log.levels.WARN },
      -- Desliga treesitter/LSP em arquivos enormes e acelera a abertura do primeiro arquivo.
      bigfile = {},
      quickfile = {},
    },
    keys = {
      { "<D-b>", toggle_explorer, desc = "Alternar painel de arquivos (Cmd+B)" },
      { "<leader>e", toggle_explorer, desc = "Alternar painel de arquivos" },
    },
  },

  -- Which-key: ao apertar <leader> e esperar, mostra um menu com todos os atalhos disponíveis.
  -- Ótimo enquanto você ainda está decorando os comandos. <leader>? (e Cmd+?)
  -- abrem a cheat sheet completa (cheatsheet.nvim), que cobre mais do que atalhos.
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      spec = {
        { "<leader>f", group = "Buscar" },
        { "<leader>g", group = "Git" },
        { "<leader>c", group = "Código" },
        { "<leader>d", group = "Debug" },
        { "<leader>h", group = "Hover/Help" },
        { "<leader>l", group = "LSP" },
        { "<leader>s", group = "Símbolos/Snippets" },
        { "<leader>t", group = "Testes" },
        { "<leader>x", group = "Diagnósticos" },
        { "<leader>b", group = "Buffers" },
        { "<leader>u", group = "Interface" },
        { "<leader>w", group = "Workspace" },
      },
    },
  },

  -- Ícones de arquivo usados por vários plugins acima (snacks, bufferline, lualine,
  -- alpha). O Solarized Osaka (colorscheme.lua) colore os ícones no tom do tema.
  {
    "nvim-mini/mini.icons",
    lazy = true,
    opts = {},
    init = function()
      -- Plugins que ainda pedem "nvim-web-devicons" (alpha, bufferline...)
      -- recebem a versão "fake" do mini.icons, sem instalar o devicons.
      package.preload["nvim-web-devicons"] = function()
        require("mini.icons").mock_nvim_web_devicons()
        return package.loaded["nvim-web-devicons"]
      end
    end,
  },

  -- Harpoon: marca/favorita arquivos pra acesso rápido (como bookmarks do VSCode)
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require("harpoon"):setup({})
    end,
    keys = {
      { "<leader>ha", function() require("harpoon"):list():add() end, desc = "Harpoon add" },
      { "<leader>hr", function() require("harpoon"):list():remove() end, desc = "Harpoon remove" },
      -- Menu do harpoon num picker do snacks (antes usava um picker do
      -- Telescope montado à mão aqui dentro).
      {
        "<leader>hm",
        function()
          local list = require("harpoon"):list()
          local items = {}
          for i, item in ipairs(list.items) do
            items[#items + 1] = { text = string.format("%d: %s", i, item.value), file = item.value, idx = i }
          end
          Snacks.picker({
            title = "Harpoon",
            items = items,
            format = "text",
            confirm = function(picker, item)
              picker:close()
              require("harpoon"):list():select(item.idx)
            end,
          })
        end,
        desc = "Harpoon menu",
      },
      { "<leader>h1", function() require("harpoon"):list():select(1) end, desc = "Harpoon 1" },
      { "<leader>h2", function() require("harpoon"):list():select(2) end, desc = "Harpoon 2" },
      { "<leader>h3", function() require("harpoon"):list():select(3) end, desc = "Harpoon 3" },
      { "<leader>h4", function() require("harpoon"):list():select(4) end, desc = "Harpoon 4" },
    },
  },

  -- Smart-open: busca ultra-rápida com histórico e favoritosNui: componentes UI moderno (usado por vários plugins)
  {
    "MunifTanjim/nui.nvim",
    lazy = true,
  },

  -- Noice: melhor renderização de comandos, search e mensagens
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = { "MunifTanjim/nui.nvim" },
    config = function()
      require("noice").setup({
        lsp = {
          override = {
            ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
            ["vim.lsp.util.stylize_markdown"] = true,
          },
        },
        routes = {
          {
            filter = {
              event = "msg_show",
              kind = "",
              find = "written",
            },
            opts = { skip = true },
          },
        },
        presets = {
          bottom_search = true,
          command_palette = true,
          long_message_to_split = true,
        },
      })
    end,
    keys = {
      { "<leader>nd", function() require("noice").dismiss() end, desc = "Descartar notificações" },
      { "<leader>nh", function() require("noice").history() end, desc = "Histórico de mensagens" },
    },
  },
}
