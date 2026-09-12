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
						-- background comes from `NormalFloat` (darkened by
						-- github-theme's `darken.floats`) via SnacksPickerList /
						-- SnacksPickerInput. Point those at `Normal` instead, which
						-- the colorscheme sets to bg=NONE.
						--
						-- This has to run in `on_show` rather than `win.list.wo`:
						-- `Snacks.win.resolve` merges the picker's own hardcoded
						-- `wo.winhighlight` *over* the source config, so setting it
						-- here in opts is silently discarded. Doing it per-window
						-- also keeps it scoped to the explorer — the other pickers
						-- keep their readable darkened float background.
						on_show = function(picker)
							for _, win in ipairs({ picker.input.win, picker.list.win }) do
								local w = win and win.win
								if w and vim.api.nvim_win_is_valid(w) then
									vim.wo[w].winhighlight =
										vim.wo[w].winhighlight:gsub("NormalFloat:[%w_]+", "NormalFloat:Normal")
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
