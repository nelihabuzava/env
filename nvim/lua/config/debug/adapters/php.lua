local dap = require('dap')

local debug_path = vim.fn.stdpath("data") .. "/lazy/vscode-php-debug/out/phpDebug.js"
local adapter = {
	type = "executable",
	command = "node",
	args = { debug_path }
}
dap.adapters.php = adapter

dap.configurations.php = {
  {
    type = 'php',
    request = 'launch',
    name = 'Listen for Xdebug',
    port = 9003,
    -- Map /app inside Docker container to your local project root
    pathMappings = {
      ["/app"] = vim.fn.getcwd()
    }
  }
}
