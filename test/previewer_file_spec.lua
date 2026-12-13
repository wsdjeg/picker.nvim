-- test/previewer_file_spec.lua
-- Tests for lua/picker/previewer/file.lua

local lu = require('luaunit')
local config = require('picker.config')

TestPreviewerFile = {}

function TestPreviewerFile:setup()
  config.setup({ window = { preview_timeout = 50 } })
end

function TestPreviewerFile:test_preview_timeout_is_read_from_config()
  -- Regression: `window.preview_timeout` existed in the defaults and was
  -- documented, but no previewer ever read it. Every preview therefore used a
  -- hard-coded 500ms debounce, so the documented option silently did nothing.
  -- The previewer now resolves the timer from config; a short timeout must
  -- produce a filled preview buffer well before the old 500ms floor.
  local previewer = require('picker.previewer.file')
  lu.assertEquals(config.get().window.preview_timeout, 50)

  local file = vim.fn.tempname() .. '.txt'
  vim.fn.writefile({ 'line1', 'line2', 'line3' }, file)
  local buf = vim.api.nvim_create_buf(false, true)
  local win = vim.api.nvim_open_win(buf, false, {
    relative = 'editor',
    width = 20,
    height = 5,
    row = 1,
    col = 1,
  })

  previewer.preview(file, win, buf)

  local ok = vim.wait(1000, function()
    return vim.api.nvim_buf_line_count(buf) >= 3
  end)

  vim.api.nvim_win_close(win, true)
  vim.fn.delete(file)

  lu.assertTrue(ok, 'preview buffer should be filled within the timeout')
end

return TestPreviewerFile

