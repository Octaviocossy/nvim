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

      -- Follows the system appearance on its own: Neovim sets `background` from
      -- the terminal and reloads the theme when it changes. Setting `background`
      -- anywhere in this config turns that off.
      vim.cmd.colorscheme("gruvbox")
    end,
  },
}
