require('config.options')
require('config.keybinds')
-- Keep overrides next to the symlink, not inside the tracked config directory.
local overrides = vim.fn.stdpath('config') .. '.local.lua'
if vim.fn.filereadable(overrides) == 1 then dofile(overrides) end
require('config.lazy')
