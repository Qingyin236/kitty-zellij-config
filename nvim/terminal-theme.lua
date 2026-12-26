-- lazy.nvim spec. Follow the same palette even when started outside Kitty.
local path = vim.fn.expand('~/.config/starship.toml')
local palette = vim.fn.filereadable(path) == 1
  and (vim.fn.readfile(path, '', 1)[1] or ''):match('^palette = "(%w+)"') or 'dragon'

return {
  {
    'rebelot/kanagawa.nvim',
    lazy = palette ~= 'dragon',
    priority = 1000,
    config = function()
      require('kanagawa').setup({
        theme = 'dragon',
        background = { dark = 'dragon', light = 'dragon' },
        transparent = true,
        colors = { theme = { dragon = {
          ui = {
            bg_gutter = 'none', bg_visual = '#41463d', bg_search = '#564c39',
            pmenu = { fg = '#c5c9c5', bg = '#282727', fg_sel = '#181616', bg_sel = '#8a9a7b' },
            float = { fg = '#c5c9c5', bg = '#282727', fg_border = '#8a9a7b', bg_border = '#282727' },
          },
          syn = { comment = '#868b83' },
          diff = { add = '#252f24', delete = '#362524', change = '#303532', text = '#514837' },
          diag = { error = '#c4746e', ok = '#8a9a7b', warning = '#c4b28a', info = '#8ba4b0' },
        } } },
        overrides = function()
          return {
            WinSeparator = { fg = '#625e5a' },
            NormalNC = { bg = 'none' },
            NvimTreeNormal = { bg = 'none' },
            NvimTreeNormalNC = { bg = 'none' },
            RainbowDelimiterRed = { fg = '#c4746e' },
            RainbowDelimiterYellow = { fg = '#c4b28a' },
            RainbowDelimiterBlue = { fg = '#8ba4b0' },
            RainbowDelimiterOrange = { fg = '#b6927b' },
            RainbowDelimiterGreen = { fg = '#8a9a7b' },
            RainbowDelimiterViolet = { fg = '#a292a3' },
            RainbowDelimiterCyan = { fg = '#8ea4a2' },
          }
        end,
      })
      vim.cmd.colorscheme('kanagawa-dragon')
    end,
  },
  {
    'folke/tokyonight.nvim',
    lazy = palette ~= 'night',
    priority = 1000,
    config = function()
      require('tokyonight').setup({
        style = 'night',
        transparent = true,
        styles = { sidebars = 'transparent', floats = 'dark' },
        on_colors = function(c)
          c.comment = '#929dc7'
        end,
        on_highlights = function(hl, c)
          hl.WinSeparator = { fg = '#414868' }
          hl.NormalFloat = { fg = c.fg, bg = '#24283b' }
          hl.FloatBorder = { fg = c.blue, bg = '#24283b' }
          hl.Pmenu = { fg = c.fg, bg = '#24283b' }
          hl.PmenuSel = { fg = c.bg, bg = c.blue }
        end,
      })
      vim.cmd.colorscheme('tokyonight-night')
    end,
  },
  {
    'catppuccin/nvim',
    name = 'catppuccin',
    lazy = palette ~= 'mocha',
    priority = 1000,
    config = function()
      require('catppuccin').setup({ flavour = 'mocha' })
      vim.cmd.colorscheme('catppuccin-mocha')
    end,
  },
}
