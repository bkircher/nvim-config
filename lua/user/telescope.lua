local builtin = require("telescope.builtin")

local function live_grep(default_text)
  builtin.live_grep({
    default_text = default_text,
    hidden = true,
    glob_pattern = "!.git",
  })
end

vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Find files" })
vim.keymap.set("n", "<leader>fg", live_grep, { desc = "Live grep" })
vim.keymap.set("n", "<leader>fG", function()
  live_grep(vim.fn.expand("<cword>"))
end, { desc = "Live grep word under cursor" })
vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Buffers" })
vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Help tags" })
