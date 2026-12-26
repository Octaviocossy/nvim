return {
  {
    "ellisonleao/gruvbox.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("gruvbox").setup({
        -- "hard" | "" (medium) | "soft". Sets the editor background, so it
        -- barely shows while `Normal` is transparent below.
        contrast = "hard",
        -- Transparent editor background. Done by hand rather than with
        -- `transparent_mode = true`, which would also strip the floats
        -- (completion, pickers, hover) and hurt their readability.
        overrides = {
          Normal = { bg = "NONE" }, -- NormalNC links here
          SignColumn = { bg = "NONE" },
          FoldColumn = { bg = "NONE" },
          Folded = { bg = "NONE" },
          WinSeparator = { bg = "NONE" },
          -- These default to the Gruvbox*Sign groups, which paint a solid
          -- block meant to match the opaque SignColumn.
          DiagnosticSignError = { link = "GruvboxRed" },
          DiagnosticSignWarn = { link = "GruvboxYellow" },
          DiagnosticSignInfo = { link = "GruvboxBlue" },
          DiagnosticSignHint = { link = "GruvboxAqua" },
          DiagnosticSignOk = { link = "GruvboxGreen" },
          -- Opaque pickers, like the other floats (the theme only sets a
          -- foreground). The explorer opts back out in snacks.lua.
          SnacksPicker = { link = "NormalFloat" },
          -- Secondary text that is too faint by default, above all in light
          -- mode: hidden / gitignored names, result count, keymap targets...
          SnacksPickerPathHidden = { link = "GruvboxFg4" },
          SnacksPickerPathIgnored = { link = "GruvboxGray" },
          SnacksPickerGitStatusIgnored = { link = "GruvboxGray" },
          SnacksPickerTotals = { link = "GruvboxGray" },
          SnacksPickerBufFlags = { link = "GruvboxGray" },
          SnacksPickerKeymapRhs = { link = "GruvboxGray" },
          GitSignsCurrentLineBlame = { link = "GruvboxGray" },
        },
      })

      -- Follow the macOS system appearance. gruvbox picks its dark or light
      -- palette from `vim.o.background`, and lualine (`theme = "auto"`)
      -- follows via ColorScheme.
      local current

      local function apply(bg)
        if bg == current then
          return
        end
        current = bg
        vim.o.background = bg
        vim.cmd.colorscheme("gruvbox")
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
