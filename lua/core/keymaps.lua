local nnoremap = require("core.utils").keymap_nnoremap
local _nnoremap = require("core.utils").keymap_nmap

local M = {}

-- Disable Space bar since it'll be used as the leader key
nnoremap("<space>", "<nop>")

-- Reset to the current buffer alone: close the other tabs and splits, delete the
-- other buffers (asks first if they have unsaved changes) and reload this one.
-- (not `<leader>db`: as a longer mapping it made `<leader>d` wait for `timeoutlen`)
nnoremap("<leader>bo", function()
  -- In a float (e.g. the explorer) the current buffer is not the file, so every
  -- file would be deleted.
  if vim.api.nvim_win_get_config(0).relative ~= "" then
    return
  end

  -- `Snacks.bufdelete` keeps the window layout, so tabs and splits go first
  vim.cmd("silent tabonly | silent only")
  Snacks.bufdelete.other()

  if not vim.bo.modified and vim.fn.filereadable(vim.api.nvim_buf_get_name(0)) == 1 then
    vim.cmd("silent edit")
  end
end, { desc = "Reset to the current buffer alone" })

-- Restart LSP
nnoremap("<leader>lr", "<cmd>lsp restart<cr>", { desc = "Restart LSP" })

-- Save with leader key
nnoremap("<leader>w", "<cmd>w<cr>", { silent = false, desc = "Save file" })

-- Quit with leader key (asks first if there are unsaved changes)
nnoremap("<leader>q", "<cmd>confirm q<cr>", { silent = false, desc = "Quit window" })

-- File explorer (snacks)
nnoremap("<leader>e", function()
  Snacks.explorer()
end, { desc = "File explorer" })

-- Picker (snacks)
nnoremap("<leader>sf", function()
  Snacks.picker.files()
end, { desc = "[S]earch [F]iles" })
nnoremap("<leader>sg", function()
  Snacks.picker.grep()
end, { desc = "[S]earch by [G]rep" })
nnoremap("<leader>/", function()
  Snacks.picker.lines()
end, { desc = "[/] Fuzzily search in current buffer]" })
nnoremap("<leader>sk", function()
  Snacks.picker.keymaps()
end, { desc = "[S]earch [K]eymaps" })

-- LSP
M.map_lsp_keybinds = function(buffer_number)
  nnoremap("<leader>rn", vim.lsp.buf.rename, { desc = "LSP: [R]e[n]ame", buffer = buffer_number })
  nnoremap("<leader>ca", vim.lsp.buf.code_action, { desc = "LSP: [C]ode [A]ction", buffer = buffer_number })

  nnoremap("gd", vim.lsp.buf.definition, { desc = "LSP: [G]oto [D]efinition", buffer = buffer_number })

  -- Picker (snacks) LSP keybinds --
  -- `nowait`: Neovim ships global grn/gra/grr/gri/grt/grx maps, so a plain `gr`
  -- would sit out `timeoutlen` (1 s) before opening.
  nnoremap("gr", function()
    Snacks.picker.lsp_references()
  end, { desc = "LSP: [G]oto [R]eferences", buffer = buffer_number, nowait = true })

  -- `textDocument/implementation` only has a real answer for interfaces /
  -- abstract members. On a concrete symbol, servers (ts_ls, lua_ls, ...) answer
  -- with the symbol itself, which the picker drops because `lsp_implementations`
  -- defaults to `include_current = false` -- hence "No results found for
  -- `lsp_implementations`". Fall back to the definition so `gi` always lands
  -- somewhere. `picker:empty()` is the finder count, so filtering the list down
  -- to nothing and pressing <Esc> does not trigger the fallback.
  nnoremap("gi", function()
    Snacks.picker.lsp_implementations({
      on_close = function(picker)
        if picker:empty() then
          vim.schedule(vim.lsp.buf.definition)
        end
      end,
    })
  end, { desc = "LSP: [G]oto [I]mplementation (falls back to definition)", buffer = buffer_number })

  nnoremap("<leader>bs", function()
    Snacks.picker.lsp_symbols()
  end, { desc = "LSP: [B]uffer [S]ymbols", buffer = buffer_number })

  nnoremap("<leader>ps", function()
    Snacks.picker.lsp_workspace_symbols()
  end, { desc = "LSP: [P]roject [S]ymbols", buffer = buffer_number })

  -- See `:help K` for why this keymap
  nnoremap("K", function()
    vim.lsp.buf.hover({ border = "rounded" })
  end, { desc = "LSP: Hover Documentation", buffer = buffer_number })
  nnoremap("<leader>k", function()
    vim.lsp.buf.signature_help({ border = "rounded" })
  end, { desc = "LSP: Signature Documentation", buffer = buffer_number })

  -- Lesser used LSP functionality
  nnoremap("gD", vim.lsp.buf.declaration, { desc = "LSP: [G]oto [D]eclaration", buffer = buffer_number })
  nnoremap("td", vim.lsp.buf.type_definition, { desc = "LSP: [T]ype [D]efinition", buffer = buffer_number })
end

-- Search & replace (grug-far)
-- Open for global find/replace
nnoremap("<leader>S", function()
  require("grug-far").toggle_instance({ instanceName = "far" })
end, { desc = "Search & replace" })

-- Open for global find/replace for the word under the cursor in normal mode
nnoremap("<leader>sw", function()
  require("grug-far").open({ prefills = { search = vim.fn.expand("<cword>") } })
end, { desc = "Search current word" })

-- Split windows
nnoremap("<leader>h", "<cmd>split<cr><C-w>w", { desc = "Split window horizontally" })
nnoremap("<leader>v", "<cmd>vsplit<cr><C-w>w", { desc = "Split window vertically" })

-- Move through the windows
nnoremap("<C-h>", function()
  require("nvim-tmux-navigation").NvimTmuxNavigateLeft()
end, { desc = "Move to left panel" })

nnoremap("<C-j>", function()
  require("nvim-tmux-navigation").NvimTmuxNavigateDown()
end, { desc = "Move to down panel" })

nnoremap("<C-k>", function()
  require("nvim-tmux-navigation").NvimTmuxNavigateUp()
end, { desc = "Move to up panel" })

nnoremap("<C-l>", function()
  require("nvim-tmux-navigation").NvimTmuxNavigateRight()
end, { desc = "Move to right panel" })

-- Press leader f to format
nnoremap("<leader>f", function()
  require("conform").format({
    lsp_format = "fallback",
    async = false,
    timeout_ms = 3000,
  })
end, { desc = "Format file or range (in visual mode)" })

-- Diagnostic jumps. `vim.diagnostic.goto_next()` / `goto_prev()` are deprecated
-- (slated for removal in 0.13) in favour of `vim.diagnostic.jump()`, which takes
-- a signed `count` instead of a direction. The old helpers defaulted to
-- `float = true`; `jump()` does not, so `on_jump` restores the popup. `on_jump`
-- only fires when a diagnostic was actually found, so `zz` no longer recenters
-- on a jump that went nowhere.
---@param count integer positive jumps forward, negative backward
---@param severity? vim.diagnostic.Severity
local function diagnostic_jump(count, severity)
  return function()
    vim.diagnostic.jump({
      count = count,
      severity = severity,
      on_jump = function(_, bufnr)
        vim.cmd("normal! zz")
        vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
      end,
    })
  end
end

nnoremap("]d", diagnostic_jump(1), { desc = "Next diagnostic" })
nnoremap("[d", diagnostic_jump(-1), { desc = "Previous diagnostic" })

nnoremap("]e", diagnostic_jump(1, vim.diagnostic.severity.ERROR), { desc = "Next error diagnostic" })
nnoremap("[e", diagnostic_jump(-1, vim.diagnostic.severity.ERROR), { desc = "Previous error diagnostic" })

nnoremap("]w", diagnostic_jump(1, vim.diagnostic.severity.WARN), { desc = "Next warning diagnostic" })
nnoremap("[w", diagnostic_jump(-1, vim.diagnostic.severity.WARN), { desc = "Previous warning diagnostic" })

-- Open the diagnostic under the cursor in a float window
nnoremap("<leader>d", function()
  vim.diagnostic.open_float({
    border = "rounded",
  })
end, { desc = "Show diagnostic under cursor" })

-- Trouble diagnostics / lists
nnoremap("<leader>td", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", { desc = "Toggle document diagnostics" })

nnoremap("<leader>tw", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Toggle workspace diagnostics" })

nnoremap("<leader>tq", "<cmd>Trouble qflist toggle<cr>", { desc = "Toggle quickfix list" })

nnoremap("<leader>tl", "<cmd>Trouble loclist toggle<cr>", { desc = "Toggle location list" })

-- Folding (native treesitter foldexpr)
nnoremap("zr", "zR", { desc = "Open all folds" })
nnoremap("zm", "zM", { desc = "Close all folds" })

-- Git keymaps --
nnoremap("<leader>gs", function()
  Snacks.picker.git_status()
end, { desc = "Git status" })

-- Tabs
nnoremap("te", ":tabnew<cr>", { desc = "New tab" })
nnoremap("tc", ":tabclose<cr>", { desc = "Close tab" })
nnoremap("tn", ":tabnext<cr>", { desc = "Next tab" })
nnoremap("tp", ":tabprevious<cr>", { desc = "Previous tab" })

-- Mapping `<Tab>` also captures `<C-i>` (jumplist forward) unless `<C-i>` is
-- mapped first. See `:help CTRL-I`.
nnoremap("<C-i>", "<C-i>")
_nnoremap("<Tab>", "<cmd>tabnext<cr>", { desc = "Next tab" })
_nnoremap("<S-Tab>", "<cmd>tabprevious<cr>", { desc = "Previous tab" })

-- Turn off highlighted results
nnoremap("<leader>no", "<cmd>noh<cr>", { desc = "Clear search highlight" })

return M
