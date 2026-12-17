-- Filetype detection
vim.filetype.add({
  extension = {
    sb = "scheme",
  },
})

local group = vim.api.nvim_create_augroup("user_autocmds", { clear = true })

-- Pi writes its settings without a final newline.
vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
  group = group,
  desc = "Preserve the final newline state of Pi settings",
  pattern = vim.fn.expand("~/.pi/agent/settings.json"),
  callback = function(args)
    vim.bo[args.buf].fixendofline = false
  end,
})

-- Highlight on yank
vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  desc = "Highlight yanked text",
  callback = function()
    vim.hl.hl_op({ higroup = "IncSearch", timeout = 150 })
  end,
})

-- Auto-detect external file changes
vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
  group = group,
  desc = "Check for external file changes",
  command = "checktime",
})

-- Don't auto-continue comments on new lines after ftplugins are applied
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  desc = "Disable automatic comment continuation",
  callback = function(args)
    local options = vim.bo[args.buf]
    options.formatoptions = options.formatoptions:gsub("[cro]", "")
  end,
})

-- Use four-space indentation for shell scripts
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  desc = "Configure shell script indentation",
  pattern = { "bash", "sh", "zsh" },
  callback = function(args)
    local options = vim.bo[args.buf]
    options.expandtab = true
    options.shiftwidth = 4
    options.softtabstop = 4
    options.tabstop = 4
  end,
})

-- Use tabs with a width of two columns for web files
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  desc = "Configure web file indentation",
  pattern = { "astro", "css", "html" },
  callback = function(args)
    local options = vim.bo[args.buf]
    options.expandtab = false
    options.shiftwidth = 2
    options.softtabstop = 2
    options.tabstop = 2
  end,
})

-- Use two-space indentation for filetypes without suitable defaults
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  desc = "Configure two-space indentation",
  pattern = { "eelixir", "eex", "lua", "scheme", "vimdoc" },
  callback = function(args)
    local options = vim.bo[args.buf]
    options.expandtab = true
    options.shiftwidth = 2
    options.softtabstop = 2
    options.tabstop = 2
  end,
})

local function configure_indentation(buf)
  local use_tabs = false
  local min_spaces

  -- Inspect a reasonable prefix rather than potentially loading a huge file.
  local last = math.min(vim.api.nvim_buf_line_count(buf), 1000)
  for _, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, last, false)) do
    local indent = line:match("^([ \t]+)%S")
    if indent then
      if indent:find("\t", 1, true) then
        use_tabs = true
      else
        min_spaces = math.min(min_spaces or #indent, #indent)
      end
    end
  end

  -- Empty, minified, or otherwise ambiguous files default to two spaces.
  local width = not use_tabs and min_spaces == 4 and 4 or 2

  vim.bo[buf].expandtab = not use_tabs
  vim.bo[buf].shiftwidth = width
  vim.bo[buf].softtabstop = width
  vim.bo[buf].tabstop = width
end

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  desc = "Detect JSON, JavaScript, and TypeScript indentation",
  pattern = {
    "javascript",
    "javascriptreact",
    "json",
    "jsonc",
    "jsonl",
    "typescript",
    "typescriptreact",
  },
  callback = function(args)
    configure_indentation(args.buf)
  end,
})

local spell_filetypes = {
  gitcommit = true,
  markdown = true,
  text = true,
}

-- Enable spell checking only for text files.
vim.api.nvim_create_autocmd({ "BufEnter", "FileType" }, {
  group = group,
  desc = "Configure spell checking for the file type",
  callback = function()
    vim.wo.spell = spell_filetypes[vim.bo.filetype] == true
  end,
})

local function has_treesitter_query(lang, query)
  local ok, result = pcall(vim.treesitter.query.get, lang, query)
  return ok and result ~= nil
end

local treesitter_filetypes = {
  "c",
  "lua",
  "vimdoc",
  "python",
  "javascript",
  "markdown",
  "scheme",
  "elixir",
  "heex",
  "eex",
  "eelixir",
  "bash",
  "sh",
  "zsh",
  "typescript",
  "rust",
  "typescriptreact",
  "gleam",
}

local treesitter_filetype = {}
for _, filetype in ipairs(treesitter_filetypes) do
  treesitter_filetype[filetype] = true
end

local function start_treesitter(buf)
  if not treesitter_filetype[vim.bo[buf].filetype] then
    return
  end

  local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
  if not lang or not pcall(vim.treesitter.start, buf, lang) then
    return
  end

  return lang
end

-- Enable Treesitter features for selected languages when they are available.
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  desc = "Enable Tree-sitter features when available",
  pattern = treesitter_filetypes,
  callback = function(args)
    local lang = start_treesitter(args.buf)
    if not lang then
      return
    end

    -- Preserve the filetype's indentation when no Treesitter query exists.
    if has_treesitter_query(lang, "indents") then
      vim.bo[args.buf].indentexpr =
        "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

local treesitter_fold_options = {
  foldmethod = "expr",
  foldexpr = "v:lua.vim.treesitter.foldexpr()",
  foldlevel = 99,
}

-- Folding options are local to a window and buffer pair.
vim.api.nvim_create_autocmd("BufWinEnter", {
  group = group,
  desc = "Configure Tree-sitter folding",
  callback = function(args)
    local lang = start_treesitter(args.buf)
    local has_folds = lang and has_treesitter_query(lang, "folds")
    local states = vim.w.user_treesitter_fold_states or {}
    local key = tostring(args.buf)
    local state = states[key]
    local options = vim.wo[0][0]

    if state then
      if has_folds then
        return
      end

      for option, value in pairs(state.previous) do
        if options[option] == treesitter_fold_options[option] then
          options[option] = value
        end
      end
      states[key] = nil
      vim.w.user_treesitter_fold_states = states
      return
    end

    if not has_folds then
      return
    end

    -- Set foldlevel only when this buffer first uses Tree-sitter folds in this window.
    local previous = {}
    for option, value in pairs(treesitter_fold_options) do
      if options[option] ~= value then
        previous[option] = options[option]
        options[option] = value
      end
    end
    states[key] = { previous = previous }
    vim.w.user_treesitter_fold_states = states
  end,
})
