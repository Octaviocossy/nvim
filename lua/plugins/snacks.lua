return {
	{
		"folke/snacks.nvim",
		priority = 1000,
		lazy = false,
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
