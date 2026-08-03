---@diagnostic disable: undefined-field

local dropbar = require('dropbar')
local source_path = require('dropbar.sources.path')

describe('[source][path]', function()
  it('dims external file icon highlights in inactive windows', function()
    local external_hl = 'TestExternalIcon'
    vim.api.nvim_set_hl(0, external_hl, { fg = '#ffffff' })
    vim.api.nvim_set_hl(0, 'WinBar', { fg = '#ffffff' })
    vim.api.nvim_set_hl(0, 'WinBarNC', { fg = '#666666' })

    dropbar.setup({
      icons = {
        kinds = {
          file_icon = function()
            return 'F ', external_hl
          end,
        },
      },
    })

    vim.cmd.edit('tests/assets/blank.txt')
    vim.cmd.vsplit()

    local active_win = vim.api.nvim_get_current_win()
    local inactive_win = vim.iter(vim.api.nvim_list_wins()):find(function(win)
      return win ~= active_win
    end)
    vim.wo[active_win].winbar = 'active'
    vim.wo[inactive_win].winbar = 'inactive'

    local symbols = source_path.get_symbols(
      vim.api.nvim_get_current_buf(),
      active_win,
      vim.api.nvim_win_get_cursor(active_win)
    )
    local file_symbol = symbols[#symbols]
    local wrapped_hl = file_symbol.icon_hl

    assert.are_not.equal(external_hl, wrapped_hl)
    assert.are.equal(
      external_hl,
      vim.api.nvim_get_hl(0, { name = wrapped_hl }).link
    )
    assert.are.equal(
      'DropBarIconKindDefaultNC',
      vim.api.nvim_get_hl(0, { name = wrapped_hl .. 'NC' }).link
    )
    assert.is_not_nil(
      vim.wo[inactive_win].winhl:find(
        wrapped_hl .. ':' .. wrapped_hl .. 'NC',
        1,
        true
      )
    )
  end)
end)
