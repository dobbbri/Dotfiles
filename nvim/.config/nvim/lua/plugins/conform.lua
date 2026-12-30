-- lua/plugins/conform.lua
require("conform").setup({
  formatters_by_ft = {
    sh = { "shfmt" },
    lua = { "stylua" },
    toml = { "taplo" },
    yaml = { "yamlfmt" },
    astro = { "biome" },
    javascript = { "biome" },
    javascriptreact = { "biome" },
    typescript = { "biome" },
    typescriptreact = { "biome" },
    css = { "biome" },
    html = { "biome" },
    json = { "biome" },
    jsonc = { "biome" },
    markdown = { "biome" },
  },
  default_format_opts = {
    lsp_format = "fallback",
    async = false,
    timeout_ms = 500,
  },
  format_on_save = {
    lsp_format = "fallback",
    timeout_ms = 500,
  },
})

-- Use o Conform no atalho <leader>f em vez de vim.lsp.buf.format
vim.keymap.set(
  { "n", "v" },
  "<leader>f",
  function() require("conform").format({ async = true, lsp_format = "fallback" }) end,
  { desc = "Format buffer" }
)
