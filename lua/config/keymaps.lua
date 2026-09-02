-- Keymaps are automatically loaded on the VeryLazy event
-- Default LazyVim keymaps: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua

local keymap = vim.keymap
local function opts(desc)
  return { noremap = true, silent = true, desc = desc }
end

-- Delete char sem sujar o registrador
keymap.set("n", "x", '"_x', opts("Delete char (blackhole)"))

-- Increment/decrement (<C-a> foi reaproveitado para "select all")
keymap.set("n", "+", "<C-a>", opts("Increment"))
keymap.set("n", "-", "<C-x>", opts("Decrement"))

-- Select all
keymap.set("n", "<C-a>", "gg<S-v>G", opts("Select all"))

-- Save / quit
keymap.set("n", "<Leader>w", ":update<Return>", opts("Save file"))
keymap.set("n", "<Leader>q", ":quit<Return>", opts("Quit window"))
keymap.set("n", "<Leader>Q", ":qa<Return>", opts("Quit all"))

-- File explorer (NvimTree)
-- Antes estava em <leader>f / <leader>t, o que apagava os grupos "find" e
-- "terminal" do LazyVim inteiros. Movido para <leader>e (padrao de explorer).
keymap.set("n", "<Leader>e", ":NvimTreeToggle<Return>", opts("Explorer (toggle)"))
keymap.set("n", "<Leader>E", ":NvimTreeFindFile<Return>", opts("Explorer (revelar arquivo atual)"))

-- Tabs (o ciclo <Tab>/<S-Tab> e do bufferline, ver lua/plugins/ui.lua)
keymap.set("n", "te", ":tabedit ", { noremap = true, desc = "Tab: abrir arquivo em nova aba" })
keymap.set("n", "tw", ":tabclose<Return>", opts("Tab: fechar"))

-- Split window
keymap.set("n", "ss", ":split<Return>", opts("Split horizontal"))
keymap.set("n", "sv", ":vsplit<Return>", opts("Split vertical"))
keymap.set("n", "sq", "<C-w>c", opts("Fechar split atual"))
keymap.set("n", "so", "<C-w>o", opts("Fechar os outros splits"))
keymap.set("n", "s=", "<C-w>=", opts("Equalizar splits"))

-- Move window
keymap.set("n", "sh", "<C-w>h", opts("Ir para split a esquerda"))
keymap.set("n", "sk", "<C-w>k", opts("Ir para split acima"))
keymap.set("n", "sj", "<C-w>j", opts("Ir para split abaixo"))
keymap.set("n", "sl", "<C-w>l", opts("Ir para split a direita"))

-- Resize window
keymap.set("n", "<C-S-h>", "<C-w><", opts("Diminuir largura"))
keymap.set("n", "<C-S-l>", "<C-w>>", opts("Aumentar largura"))
keymap.set("n", "<C-S-k>", "<C-w>+", opts("Aumentar altura"))
keymap.set("n", "<C-S-j>", "<C-w>-", opts("Diminuir altura"))

-- Terminal
-- <leader>th: terminal horizontal fixo no rodape (o que voce pediu)
keymap.set("n", "<Leader>th", function()
  vim.cmd("botright 15split | terminal")
  vim.cmd("startinsert")
end, opts("Terminal horizontal (rodape)"))

keymap.set("n", "<Leader>tv", function()
  vim.cmd("botright vsplit | terminal")
  vim.cmd("startinsert")
end, opts("Terminal vertical (direita)"))

keymap.set("n", "<Leader>tf", function()
  Snacks.terminal(nil, { cwd = LazyVim.root() })
end, opts("Terminal flutuante (root do projeto)"))

-- Sair do modo terminal com <Esc><Esc>
keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", opts("Terminal: modo normal"))

-- Diagnostics (LazyVim tambem oferece ]d / [d e ]e / [e)
keymap.set("n", "<C-j>", function()
  vim.diagnostic.jump({ count = 1, float = true })
end, opts("Proximo diagnostico"))
