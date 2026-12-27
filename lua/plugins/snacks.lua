-- The explorer lives in a split of its own. Returns that split if it is the only
-- normal window in the tab (`closing` is a window about to go away).
---@param closing? integer
---@return integer?
local function lone_sidebar(closing)
	local sidebar
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if win ~= closing and vim.api.nvim_win_get_config(win).relative == "" then
			if not vim.w[win].snacks_layout then
				return nil
			end
			sidebar = win
		end
	end
	return sidebar
end

return {
	{
		"folke/snacks.nvim",
		priority = 1000,
		lazy = false,
		init = function()
			-- Closing the file while the explorer is open leaves the explorer as the
			-- only window. The next file then opens in that split, or in a copy of it,
			-- and takes its options: no line numbers, no sign column, opaque
			-- background. Neovim remembers them per buffer, so the file stays broken
			-- when reopened. Put an empty window next to the explorer instead.
			vim.api.nvim_create_autocmd("WinClosed", {
				group = vim.api.nvim_create_augroup("explorer_never_alone", { clear = true }),
				callback = function(ev)
					local sidebar = lone_sidebar(tonumber(ev.match))
					if not sidebar then
						return
					end
					local width = vim.api.nvim_win_get_width(sidebar)
					vim.schedule(function()
						-- Check again: the explorer may have closed too (`:only`, `:tabclose`)
						if lone_sidebar() ~= sidebar then
							return
						end
						local buf = vim.api.nvim_create_buf(true, false)
						vim.api.nvim_open_win(buf, false, { split = "left", win = sidebar })
						vim.api.nvim_win_set_width(sidebar, width)
					end)
				end,
			})
		end,
		opts = {
			-- Performance for very large files
			bigfile = { enabled = true },
			-- File explorer (replaces oil); also hijacks netrw for opening directories
			explorer = { enabled = true, replace_netrw = true },
			-- Inline image rendering (needs ImageMagick + a kitty-graphics terminal, e.g. Ghostty)
			image = { enabled = true },
			-- Indent guides + current scope (replaces indent-blankline + mini.indentscope)
			indent = {
				enabled = true,
				indent = { char = "│" },
				scope = { char = "│" },
			},
			-- Better vim.ui.input (replaces dressing.nvim)
			input = { enabled = true },
			-- Notifications + LSP progress (replaces fidget.nvim)
			notifier = { enabled = true },
			-- Fuzzy picker (replaces telescope.nvim)
			picker = {
				enabled = true,
				ui_select = true, -- route vim.ui.select through the picker
				sources = {
					-- Include dotfiles (.claude/, .agents/, .github/, ...) in the
					-- file finder and live grep. `.git/` is still excluded by the
					-- finder itself, and gitignored files stay hidden (node_modules
					-- & friends) — toggle either per-picker with `<A-i>` / `<A-h>`.
					files = { hidden = true },
					grep = { hidden = true },
					explorer = {
						-- show the file explorer on the right
						layout = { layout = { position = "right", width = 65 } },
						-- close the explorer when opening a file (confirm/`l`/`<CR>`
						-- on a file calls `picker.actions.jump`, which closes the
						-- picker when `jump.close` is set). Directories still just
						-- expand/collapse, so the tree stays open while browsing.
						jump = { close = true },
						-- show dotfiles and gitignored files by default (toggle with `H` / `I`)
						hidden = true,
						ignored = true,
						-- Transparent background. The explorer is a float, so its
						-- background comes from `NormalFloat` (opaque in gruvbox) via
						-- SnacksPickerList / SnacksPickerInput. Point those at
						-- `Normal` instead, which color_scheme.lua sets to bg=NONE.
						--
						-- This has to run in `on_show` rather than `win.list.wo`:
						-- `Snacks.win.resolve` merges the picker's own hardcoded
						-- `wo.winhighlight` *over* the source config, so setting it
						-- here in opts is silently discarded. Doing it per-window
						-- also keeps it scoped to the explorer — the other pickers
						-- keep their readable opaque float background.
						--
						-- The layout rebuilds each window's options from its own
						-- `win_opts` copy on every resize, so patch that copy as
						-- well or the opaque background comes back.
						on_show = function(picker)
							for name, win in pairs({ input = picker.input.win, list = picker.list.win }) do
								if win:win_valid() then
									local winhl = Snacks.util.winhl(vim.wo[win.win].winhighlight, {
										NormalFloat = "Normal",
										FloatBorder = "Normal",
										FloatTitle = "Normal",
									})
									picker.layout.win_opts[name].wo.winhighlight = winhl
									Snacks.util.wo(win.win, { winhighlight = winhl })
								end
							end
						end,
					},
				},
			},
			-- Highlight references of the word under the cursor (replaces vim-illuminate)
			words = { enabled = true },
		},
	},
}
