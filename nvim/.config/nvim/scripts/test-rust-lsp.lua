local config_root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")
vim.opt.runtimepath:prepend(config_root)
vim.opt.runtimepath:append(vim.fn.stdpath("data") .. "/lazy/nvim-lspconfig")
vim.env.PATH = vim.fn.stdpath("data") .. "/mason/bin:" .. vim.env.PATH

local enabled = {}
local original_enable = vim.lsp.enable
vim.lsp.enable = function(name) enabled[name] = true end
package.preload["blink.cmp"] = function()
  return { get_lsp_capabilities = function() return {} end }
end
local ensured
package.preload["mason-lspconfig"] = function()
  return { setup = function(opts) ensured = opts.ensure_installed end }
end
for _, spec in ipairs(dofile(config_root .. "/lua/plugins/lsp.lua")) do
  if spec[1] == "mason-org/mason-lspconfig.nvim" then
    spec.config(nil, spec.opts)
  elseif spec[1] == "neovim/nvim-lspconfig" then
    spec.config()
  end
end
vim.lsp.enable = original_enable

local root = vim.fn.tempname()
vim.fn.mkdir(root .. "/src", "p")
local ok, err = pcall(function()
  assert(enabled.rust_analyzer, "Rust server is not enabled")
  assert(vim.tbl_contains(ensured, "rust_analyzer"), "Rust server is not managed by Mason")
  vim.fn.writefile({ '[package]', 'name = "rust_lsp_check"', 'version = "0.1.0"', 'edition = "2021"' }, root .. "/Cargo.toml")
  local file = root .. "/src/main.rs"
  vim.fn.writefile({
    "fn answer() -> i32 { 42 }",
    "fn main() {",
    "    let value = answer();",
    '    let broken: i32 = "wrong";',
    "}",
  }, file)
  vim.cmd("filetype on")
  vim.lsp.enable("rust_analyzer")
  vim.cmd.edit(vim.fn.fnameescape(file))
  local client
  assert(vim.wait(15000, function()
    client = vim.lsp.get_clients({ bufnr = 0, name = "rust_analyzer" })[1]
    return client and client.initialized
  end, 50), "Rust server did not attach")
  assert(vim.fn.maparg("K", "n", false, true).desc == "LSP hover", "K hover mapping missing")
  assert(vim.fn.maparg("gd", "n", false, true).desc == "Go to definition", "gd mapping missing")
  local params = {
    textDocument = { uri = vim.uri_from_fname(file) },
    position = { line = 2, character = 18 },
  }
  assert(vim.wait(30000, function()
    local response = client:request_sync("textDocument/hover", params, 1000, 0)
    return response and response.result and vim.inspect(response.result):find("i32", 1, true)
  end, 200), "Rust hover returned no type information")
  local definition = client:request_sync("textDocument/definition", params, 5000, 0)
  assert(definition and definition.result and #definition.result > 0, "Rust definition missing")
  local target = definition.result[1]
  local range = target.targetSelectionRange or target.range
  assert((target.targetUri or target.uri) == vim.uri_from_fname(file)
    and range.start.line == 0, "Rust definition did not target answer()")
  assert(vim.wait(30000, function()
    return vim.iter(vim.diagnostic.get(0)):any(function(diagnostic)
      return diagnostic.severity == vim.diagnostic.severity.ERROR
        and diagnostic.lnum == 3
    end)
  end, 100), "Rust type error diagnostic missing")
end)
vim.lsp.enable("rust_analyzer", false)
vim.fn.delete(root, "rf")
if not ok then
  vim.api.nvim_err_writeln(tostring(err))
  vim.cmd.cquit()
end
print("Rust LSP hover, definition, diagnostics, and mappings passed")
vim.cmd.qa()
