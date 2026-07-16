local php_lsp_group = vim.api.nvim_create_augroup("PhpLspConfig", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
  group = php_lsp_group,
  pattern = "php",
  callback = function()
    vim.lsp.start({
      name = "intelephense",
      cmd = { "intelephense", "--stdio" },
      root_dir = vim.fs.root(0, { "composer.json", ".git" }),
      
      init_options = {
        licenceKey = "",
        storagePath = vim.fn.stdpath("cache") .. "/intelephense",
      },
      
      settings = {
        intelephense = {
          files = {
            maxSize = 5000000,
          },
          format = {
            enable = true,
          },
        },
      },
    })
  end,
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = php_lsp_group,
  callback = function(args)
    local opts = { buffer = args.buf }
    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
    vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
  end,
})
