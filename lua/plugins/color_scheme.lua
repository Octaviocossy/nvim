return {
  {
    "projekt0n/github-nvim-theme",
    name = "github-theme",
    lazy = false,
    priority = 1000,
    config = function()
      require("github-theme").setup({
        options = {
          -- Floats (completion, pickers, hover) keep a darkened background so
          -- they stay readable against the transparent editor background below.
          darken = { floats = true },
          -- `module_default = true` (the default) turns on the highlight groups
          -- for every plugin the theme supports — blink.cmp, gitsigns, navic,
          -- trouble, lualine, bufferline — so there is no list to keep here.
        },
        -- Transparent editor background. Done by hand rather than with
        -- `options.transparent = true`, which would also strip the floats.
        -- `all` applies to every github_* variant.
        groups = {
          all = {
            Normal = { bg = "NONE" },
            NormalNC = { bg = "NONE" },
            SignColumn = { bg = "NONE" },
            EndOfBuffer = { bg = "NONE" },
            Folded = { bg = "NONE" },
          },
        },
      })

      -- Follow the macOS system appearance. Unlike catppuccin, github-theme
      -- does not resolve a variant from `vim.o.background`, so the background
      -- is baked into the colorscheme name and we pick it explicitly.
      -- lualine (`theme = "auto"`) follows via ColorScheme.
      local themes = {
        dark = "github_dark_high_contrast",
        light = "github_light_high_contrast",
      }

      local current

      local function apply(bg)
        if bg == current then
          return
        end
        current = bg
        vim.o.background = bg
        vim.cmd.colorscheme(themes[bg])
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
