vim.cmd.colorscheme("vim")
vim.pack.add{
  { src = 'https://github.com/neovim/nvim-lspconfig' },
}
require("config.lazy")
vim.lsp.enable('pyright')
vim.diagnostic.config({
  virtual_text = true, -- Aktiviert den Text direkt im Code
  signs = true,        -- Zeigt die Symbole am linken Rand
  underline = true,    -- Unterstreicht den fehlerhaften Code
  update_in_insert = false, -- Aktualisiert die Fehler nicht während des Tippens
})
require('lint').linters_by_ft = {
  lua = {'luacheck'},
}
-- Zeigt das Popup-Fenster mit dem genauen Fehlertext für die aktuelle Zeile
vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Fehlerdetails anzeigen' })

-- Schnell durch Fehler springen (Nächster / Vorheriger Fehler)
vim.keymap.set('n', '[d', vim.diagnostic.goto_prev, { desc = 'Zum vorherigen Fehler' })
vim.keymap.set('n', ']d', vim.diagnostic.goto_next, { desc = 'Zum nächsten Fehler' })
