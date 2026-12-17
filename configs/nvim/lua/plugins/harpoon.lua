-- Telescope is the searchable UI; Harpoon supplies the bookmarked files.
local function open_harpoon_picker()
  local list = require("harpoon"):list()
  local file_paths = {}
  -- Harpoon can leave empty slots when a bookmark is removed.
  for index = 1, list:length() do
    local item = list:get(index)
    if item and item.value ~= "" then
      table.insert(file_paths, item.value)
    end
  end

  if #file_paths == 0 then
    vim.notify("Harpoon is empty. Open a file and press Space a to bookmark it.", vim.log.levels.INFO)
    return
  end

  local conf = require("telescope.config").values
  local cwd = list.config.get_root_dir()
  require("telescope.pickers").new({}, {
    prompt_title = "Harpoon",
    cwd = cwd,
    finder = require("telescope.finders").new_table({
      results = file_paths,
      entry_maker = require("telescope.make_entry").gen_from_file({ cwd = cwd }),
    }),
    previewer = conf.file_previewer({}),
    sorter = conf.generic_sorter({}),
  }):find()
end

return {
  "ThePrimeagen/harpoon",
  branch = "harpoon2",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-telescope/telescope.nvim",
  },
  config = function()
    require("harpoon"):setup()
  end,
  keys = {
    {
      vim.g.harpoon_picker_key or "<C-e>",
      open_harpoon_picker,
      desc = "Harpoon Telescope picker",
    },
    {
      "<leader>a",
      function()
        require("harpoon"):list():add()
      end,
      desc = "Harpoon add file",
    },
    {
      "<leader>h",
      function()
        local harpoon = require("harpoon")
        harpoon.ui:toggle_quick_menu(harpoon:list())
      end,
      desc = "Harpoon quick menu",
    },
    {
      "<leader>1",
      function()
        require("harpoon"):list():select(1)
      end,
      desc = "Harpoon to file 1",
    },
    {
      "<leader>2",
      function()
        require("harpoon"):list():select(2)
      end,
      desc = "Harpoon to file 2",
    },
  },
}
