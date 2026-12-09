vim.api.nvim_create_autocmd("BufWritePre", {
    pattern = "*",
    callback = function()
        local last_line = vim.api.nvim_buf_line_count(0)
        local last_content = vim.api.nvim_buf_get_lines(0, last_line - 1, last_line, false)[1]
        -- só insere se a última linha não estiver já vazia (evita acumular linhas em branco a cada save)
        if last_content ~= "" then
            vim.api.nvim_buf_set_lines(0, last_line, last_line, false, { "" })
        end
    end,
})


vim.o.updatetime = 300 -- ms até disparar CursorHold

vim.api.nvim_create_autocmd("CursorHold", {
    callback = function()
        local clients = vim.lsp.get_clients({ bufnr = 0, method = "textDocument/hover" })
        if #clients > 0 then
            -- Para mostrar sempre a documentacao
            -- vim.lsp.buf.hover()
        end
    end,
})

-- Rolagem horizontal: o Neovim limita o deslocamento ao fim da linha mais
-- LONGA do buffer e ignora a largura da janela. Resultado: dá pra rolar pra
-- direita e ver tudo em branco — na lista do painel lateral (conteúdo de 32
-- colunas numa janela de 40) e em arquivos curtos. Aqui prendemos o leftcol
-- ao que realmente cabe na janela.
vim.api.nvim_create_autocmd("WinScrolled", {
    callback = function()
        for win_id, change in pairs(vim.v.event or {}) do
            -- "all" é o acumulado de todas as janelas; só nos interessa o
            -- deslocamento horizontal (leftcol ≠ 0) de cada janela.
            if win_id ~= "all" and type(change) == "table" and change.leftcol and change.leftcol ~= 0 then
                local win = tonumber(win_id)
                if win and vim.api.nvim_win_is_valid(win) then
                    local buf = vim.api.nvim_win_get_buf(win)
                    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
                    -- Buffers enormes: deixa o comportamento nativo (varrer
                    -- tudo a cada rolagem custaria caro).
                    if #lines <= 5000 then
                        local width = vim.api.nvim_win_get_width(win)
                        local max_len = 0
                        for i = 1, #lines do
                            local len = #lines[i] -- bytes >= colunas exibidas: limite conservador
                            if len > max_len then max_len = len end
                        end
                        local view = vim.api.nvim_win_call(win, function()
                            return vim.fn.winsaveview()
                        end)
                        local max_col = math.max(0, max_len - width)
                        if view.leftcol > max_col then
                            vim.api.nvim_win_call(win, function()
                                vim.fn.winrestview({ leftcol = max_col })
                            end)
                        end
                    end
                end
            end
        end
    end,
})

-- Diagnósticos: mostra o source e o código do linter junto da mensagem
-- (ex.: "tipar argumento (typescript: 7006)") e ordena por severidade.
vim.diagnostic.config({
    underline = true,
    update_in_insert = false,
    severity_sort = true,
    virtual_text = {
        spacing = 4,
        source = "if_many",
        prefix = "●",
        format = function(diagnostic)
            if diagnostic.source and diagnostic.code then
                return string.format("%s (%s: %s)", diagnostic.message, diagnostic.source, diagnostic.code)
            end
            return diagnostic.message
        end,
    },
})
