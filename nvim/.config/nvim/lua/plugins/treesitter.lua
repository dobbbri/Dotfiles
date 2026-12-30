-- 2. Instalação dos parsers desejados (substitui o antigo ensure_installed)
require("nvim-treesitter").install({
  "lua",
  "vim",
  "vimdoc",
  "query",
  "javascript",
  "typescript",
  "tsx",
  "html",
  "css",
  "astro",
  "json",
  "yaml",
  "bash",
})

-- 3. Ativação nativa de highlight, indentação e folds por FileType
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("TreesitterSetup", { clear = true }),
  callback = function(args)
    -- Inicia o highlight nativo (pcall evita erros em buffers sem parser)
    if pcall(vim.treesitter.start, args.buf) then
      -- Ativa indentação do nvim-treesitter
      vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      -- Ativa dobra de código (folds) via Tree-sitter
      vim.wo[0][0].foldmethod = "expr"
      vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
    end
  end,
})
