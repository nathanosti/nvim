return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        -- web / frontend (educt-b2c, new-web-admin, web-admin-b2c)
        "javascript",
        "typescript",
        "tsx",
        "jsdoc",
        "css",
        "scss",
        "html",
        "graphql",
        "json",
        "json5",
        "jsonc",

        -- backend-saas
        "go",
        "gomod",
        "gosum",
        "gowork",
        "sql",
        "dockerfile",
        "yaml",
        "toml",

        -- geral
        "bash",
        "gitignore",
        "gitcommit",
        "git_rebase",
        "diff",
        "http",
        "markdown",
        "markdown_inline",
        "lua",
        "luadoc",
        "vim",
        "vimdoc",
        "regex",
      },
    },
  },
}
