-- ~/.config/nvim/lua/plugins/lsp.lua

return {
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {},
  },

  {
    "j-hui/fidget.nvim",
    opts = {},
  },

  {
    "neovim/nvim-lspconfig",

    dependencies = {
      {
        "mason-org/mason.nvim",
        opts = {},
      },

      "mason-org/mason-lspconfig.nvim",

      -- Only supplies LSP completion capabilities.
      -- Your actual nvim-cmp setup remains in its own file.
      "hrsh7th/cmp-nvim-lsp",

      -- Required by the LSP mappings below.
      {
        "nvim-telescope/telescope.nvim",
        dependencies = {
          "nvim-lua/plenary.nvim",
        },
      },
    },

    config = function()
      local attach_group = vim.api.nvim_create_augroup(
        "user-lsp-attach",
        { clear = true }
      )

      local highlight_group = vim.api.nvim_create_augroup(
        "user-lsp-highlight",
        { clear = true }
      )

      -----------------------------------------------------------------------
      -- Configure each buffer when an LSP attaches
      -----------------------------------------------------------------------

      vim.api.nvim_create_autocmd("LspAttach", {
        group = attach_group,

        callback = function(event)
          local client = vim.lsp.get_client_by_id(event.data.client_id)

          if not client then
            return
          end

          local function map(keys, action, description)
            vim.keymap.set("n", keys, action, {
              buffer = event.buf,
              desc = "LSP: " .. description,
            })
          end

          local telescope = require("telescope.builtin")

          -- Your original Telescope mappings.
          map("gd", telescope.lsp_definitions, "Go to definition")
          map("gr", telescope.lsp_references, "Go to references")
          map("gI", telescope.lsp_implementations, "Go to implementation")

          map(
            "<leader>D",
            telescope.lsp_type_definitions,
            "Type definition"
          )

          map(
            "<leader>ds",
            telescope.lsp_document_symbols,
            "Document symbols"
          )

          map(
            "<leader>ws",
            telescope.lsp_dynamic_workspace_symbols,
            "Workspace symbols"
          )

          -- Native LSP operations.
          map("<leader>rn", vim.lsp.buf.rename, "Rename")
          map("<leader>ca", vim.lsp.buf.code_action, "Code action")
          map("K", vim.lsp.buf.hover, "Hover documentation")
          map("gD", vim.lsp.buf.declaration, "Go to declaration")

          -------------------------------------------------------------------
          -- Highlight references under the cursor
          -------------------------------------------------------------------

          if client:supports_method(
            "textDocument/documentHighlight",
            event.buf
          ) then
            vim.api.nvim_clear_autocmds({
              group = highlight_group,
              buffer = event.buf,
            })

            vim.api.nvim_create_autocmd({
              "CursorHold",
              "CursorHoldI",
            }, {
              group = highlight_group,
              buffer = event.buf,
              callback = vim.lsp.buf.document_highlight,
            })

            vim.api.nvim_create_autocmd({
              "CursorMoved",
              "CursorMovedI",
            }, {
              group = highlight_group,
              buffer = event.buf,
              callback = vim.lsp.buf.clear_references,
            })
          end

          -------------------------------------------------------------------
          -- Toggle inlay hints
          -------------------------------------------------------------------

          if client:supports_method(
            "textDocument/inlayHint",
            event.buf
          ) then
            map("<leader>th", function()
              local filter = {
                bufnr = event.buf,
              }

              vim.lsp.inlay_hint.enable(
                not vim.lsp.inlay_hint.is_enabled(filter),
                filter
              )
            end, "Toggle inlay hints")
          end
        end,
      })

      vim.api.nvim_create_autocmd("LspDetach", {
        group = attach_group,

        callback = function(event)
          vim.lsp.buf.clear_references()

          vim.api.nvim_clear_autocmds({
            group = highlight_group,
            buffer = event.buf,
          })
        end,
      })

      -----------------------------------------------------------------------
      -- nvim-cmp capabilities
      -----------------------------------------------------------------------

      vim.lsp.config("*", {
        capabilities =
          require("cmp_nvim_lsp").default_capabilities(),
      })

      -----------------------------------------------------------------------
      -- Language-server configuration
      -----------------------------------------------------------------------

      local servers = {
        pyright = {},

        rust_analyzer = {},

        wgsl_analyzer = {},

        lua_ls = {
          settings = {
            Lua = {
              completion = {
                callSnippet = "Replace",
              },
            },
          },
        },

        emmet_language_server = {
          filetypes = {
            "css",
            "eruby",
            "html",
            "javascript",
            "javascriptreact",
            "less",
            "pug",
            "sass",
            "scss",
            "typescriptreact",
          },
        },
      }

      for server_name, server_config in pairs(servers) do
        vim.lsp.config(server_name, server_config)
      end

      -----------------------------------------------------------------------
      -- Install and enable the configured servers
      -----------------------------------------------------------------------

      local server_names = vim.tbl_keys(servers)

      require("mason-lspconfig").setup({
        ensure_installed = server_names,
        automatic_enable = server_names,
      })
    end,
  },
}

