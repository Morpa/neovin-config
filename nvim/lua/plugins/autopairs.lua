-- Fecha automaticamente parênteses, colchetes, chaves e aspas (abrir "{" já
-- insere o "}" e deixa o cursor entre os dois). mini.pairs é mais leve que o
-- nvim-autopairs; o auto-fechar de "()" ao aceitar função é do blink.cmp.
return {
  "nvim-mini/mini.pairs",
  event = "InsertEnter",
  opts = {},
}
