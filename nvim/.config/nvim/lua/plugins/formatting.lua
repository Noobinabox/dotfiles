return {
  {
    "stevearc/conform.nvim",
    cmd = "ConformInfo",
    dependencies = {
      "mason-org/mason.nvim",
    },
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        desc = "Format",
      },
    },
    opts = {
      formatters_by_ft = {
        c = { "clang_format" },
        cs = { "csharpier" },
        cmake = { "cmake_format" },
        cpp = { "clang_format" },
        javascript = { "prettier" },
        javascriptreact = { "prettier" },
        json = { "prettier" },
        markdown = { "prettier" },
        mdx = { "prettier" },
        ["markdown.mdx"] = { "prettier" },
        typescript = { "prettier" },
        typescriptreact = { "prettier" },
      },
      formatters = {
        cmake_format = {
          command = vim.fn.stdpath("data") .. "/mason/bin/cmake-format",
        },
        csharpier = {
          append_args = {
            "--config-path",
            vim.fn.stdpath("config") .. "/.csharpierrc.json",
          },
        },
        prettier = {
          command = vim.fn.stdpath("data") .. "/mason/bin/prettier",
          stdin = true,
          prepend_args = {
            "--config",
            vim.fn.stdpath("config") .. "/.prettierrc.json",
          },
        },
      },
    },
  },
}
