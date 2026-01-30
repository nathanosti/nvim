
return {
  {
    "sainnhe/sonokai",
    priority = 1000,
    lazy = false,
    config = function()
      -- Deixe o terminal ditar a paleta (especialmente com Alacritty/Wayland)
      vim.opt.termguicolors = true

      -- Respeitar fundo do terminal
      vim.g.sonokai_transparent_background = 1

      -- Apenas estilo, não paleta forçada
      vim.g.sonokai_enable_italic = 1
      vim.g.sonokai_disable_italic_comment = 0

      -- "default" tende a herdar melhor a sensação do terminal que "andromeda"
      vim.g.sonokai_style = "default"

      -- Opcional: melhora performance em setups mais pesados
      vim.g.sonokai_better_performance = 1

      vim.cmd.colorscheme("sonokai")
    end,
  },
}

