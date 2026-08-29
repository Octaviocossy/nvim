return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    config = function()
      require("catppuccin").setup({
        -- `colorscheme catppuccin` (no flavour suffix) resolves the flavour
        -- from `vim.o.background`, which is what the OS follower below drives.
        background = { light = "latte", dark = "mocha" },
        -- Transparent editor background. Floats (completion, pickers, hover)
        -- intentionally keep catppuccin's background so they stay readable,
        -- so we do this by hand instead of `transparent_background = true`.
        custom_highlights = {
          Normal = { bg = "NONE" },
          NormalNC = { bg = "NONE" },
          SignColumn = { bg = "NONE" },
          EndOfBuffer = { bg = "NONE" },
          Folded = { bg = "NONE" },
        },
        -- `auto_integrations` is on by default: it detects the installed
        -- plugins (blink.cmp, snacks, gitsigns, navic, trouble, mason) and
        -- enables their highlight groups, so there is no list to keep here.
      })

      -- Follow the macOS system appearance: keep `vim.o.background` in sync
      -- with the OS and reload. lualine (`theme = "auto"`) follows via
      -- ColorScheme.
      local current

      local function apply(bg)
        if bg == current then
          return
        end
        current = bg
        vim.o.background = bg
        vim.cmd("colorscheme catppuccin")
      end

      -- `AppleInterfaceStyle` is "Dark" in dark mode and absent in light mode.
      local function read_async(cb)
        vim.system(
          { "defaults", "read", "-g", "AppleInterfaceStyle" },
          { text = true },
          function(out)
            local bg = (out.stdout or ""):match("Dark") and "dark" or "light"
            vim.schedule(function()
              cb(bg)
            end)
          end
        )
      end

      if vim.fn.has("mac") == 1 then
        -- Initial read is synchronous so the right theme loads with no flash.
        local out = vim.fn.system({ "defaults", "read", "-g", "AppleInterfaceStyle" })
        apply(out:match("Dark") and "dark" or "light")

        -- Poll so the theme follows a live system toggle (e.g. auto at sunset).
        local timer = assert(vim.uv.new_timer())
        timer:start(3000, 3000, function()
          read_async(apply)
        end)

        -- And re-check immediately whenever Neovim regains focus.
        vim.api.nvim_create_autocmd("FocusGained", {
          callback = function()
            read_async(apply)
          end,
        })
      else
        apply("dark")
      end
    end,
  },
}
