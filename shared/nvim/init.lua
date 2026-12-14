--[[

=====================================================================
==================== READ THIS BEFORE CONTINUING ====================
=====================================================================
========                                    .-----.          ========
========         .----------------------.   | === |          ========
========         |.-""""""""""""""""""-.|   |-----|          ========
========         ||                    ||   | === |          ========
========         ||   KICKSTART.NVIM   ||   |-----|          ========
========         ||                    ||   | === |          ========
========         ||                    ||   |-----|          ========
========         ||:Tutor              ||   |:::::|          ========
========         |'-..................-'|   |____o|          ========
========         `"")----------------(""`   ___________      ========
========        /::::::::::|  |::::::::::\  \ no mouse \     ========
========       /:::========|  |==hjkl==:::\  \ required \    ========
========      '""""""""""""'  '""""""""""""'  '""""""""""'   ========
========                                                     ========
=====================================================================
=====================================================================

What is Kickstart?

  Kickstart.nvim is *not* a distribution.

  Kickstart.nvim is a starting point for your own configuration.
    The goal is that you can read every line of code, top-to-bottom, understand
    what your configuration is doing, and modify it to suit your needs.

    Once you've done that, you can start exploring, configuring and tinkering to
    make Neovim your own! That might mean leaving Kickstart just the way it is for a while
    or immediately breaking it into modular pieces. It's up to you!

    If you don't know anything about Lua, I recommend taking some time to read through>
    a guide. One possible example which will only take 10-15 minutes:
      - https://learnxinyminutes.com/docs/lua/

    After understanding a bit more about Lua, you can use `:help lua-guide` as a
    reference for how Neovim integrates Lua.
    - :help lua-guide
    - (or HTML version): https://neovim.io/doc/user/lua-guide.html

Kickstart Guide:

  TODO: The very first thing you should do is to run the command `:Tutor` in Neovim.

    If you don't know what this means, type the following:
      - <escape key>
      - :
      - Tutor
      - <enter key>

    (If you already know the Neovim basics, you can skip this step.)

  Once you've completed that, you can continue working through **AND READING** the rest
  of the kickstart init.lua.

  Next, run AND READ `:help`.
    This will open up a help window with some basic information
    about reading, navigating and searching the builtin help documentation.

    This should be the first place you go to look when you're stuck or confused
    with something. It's one of my favorite Neovim features.

    MOST IMPORTANTLY, we provide a keymap "<space>sh" to [s]earch the [h]elp documentation,
    which is very useful when you're not exactly sure of what you're looking for.

  I have left several `:help X` comments throughout the init.lua
    These are hints about where to find more information about the relevant settings,
    plugins or Neovim features used in Kickstart.

   NOTE: Look for lines like this

    Throughout the file. These are for you, the reader, to help you understand what is happening.
    Feel free to delete them once you know what you're doing, but they should serve as a guide
    for when you are first encountering a few different constructs in your Neovim config.

If you experience any errors while trying to install kickstart, run `:checkhealth` for more info.

I hope you enjoy your Neovim journey,
- TJ

P.S. You can delete this when you're done too. It's your config now! :)
--]]

-- ============================================================
-- SECTION 1: FOUNDATION
-- Core Neovim settings, leaders, options, basic keymaps, basic autocmds
-- ============================================================
do
  -- Enable faster startup by caching compiled Lua modules
  vim.loader.enable()

  -- Overwrite c to go to black hole register iso overwriting clipboard
  vim.keymap.set('n', 'c', '"_c', { noremap = true })
  vim.keymap.set('x', 'c', '"_c', { noremap = true })
  vim.keymap.set('n', 'C', '"_C', { noremap = true })
  vim.keymap.set('x', 'C', '"_C', { noremap = true })

  -- Keep small/whitespace-only line deletions from replacing the clipboard.
  vim.keymap.set('n', 'dd', function()
    local count = vim.v.count1
    local first = vim.fn.line('.') - 1
    local last = math.min(first + count, vim.api.nvim_buf_line_count(0))
    local lines = vim.api.nvim_buf_get_lines(0, first, last, false)
    local only_small_lines = #lines > 0
      and vim.iter(lines):all(function(line)
        return vim.fn.strchars(vim.trim(line)) <= 1
      end)

    vim.cmd.normal { bang = true, args = { count .. (only_small_lines and '"_dd' or 'dd') } }
  end, { noremap = true })


  -- Set <space> as the leader key
  -- See `:help mapleader`
  --  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
  vim.g.mapleader = ' '
  vim.g.maplocalleader = ' '

  -- Set to true if you have a Nerd Font installed and selected in the terminal
  vim.g.have_nerd_font = true

  -- [[ Setting options ]]
  --  See `:help vim.o`
  -- NOTE: You can change these options as you wish!
  --  For more options, you can see `:help option-list`

  -- Make line numbers default
  vim.o.number = true
  -- You can also add relative line numbers, to help with jumping.
  --  Experiment for yourself to see if you like it!
  vim.o.relativenumber = true

  -- Enable mouse mode, can be useful for resizing splits for example!
  vim.o.mouse = 'a'

  -- Don't show the mode, since it's already in the status line
  vim.o.showmode = false

  -- Sync clipboard between OS and Neovim.
  --  Schedule the setting after `UiEnter` because it can increase startup-time.
  --  Remove this option if you want your OS clipboard to remain independent.
  --  See `:help 'clipboard'`
  vim.schedule(function() vim.o.clipboard = 'unnamedplus' end)

  -- Read long lines as soft-wrapped prose: only break at word boundaries.
  vim.o.wrap = true
  vim.o.linebreak = true
  vim.o.breakat = ' \t' -- Wrap only at whitespace, not punctuation inside words.
  vim.o.breakindent = true

  -- Markdown prose: wrap at words and align list continuations after their marker.
  vim.api.nvim_create_autocmd('FileType', {
    pattern = 'markdown',
    callback = function()
      vim.wo.wrap = true
      vim.wo.linebreak = true
      vim.wo.breakindent = true
      vim.wo.breakindentopt = 'list:-1'
      vim.bo.formatlistpat = [[^\s*\%(\d\+[\]:.)}\t ]\s*\|[-*+]\s\+\)]]
    end,
  })

  -- Show tabs as 3 columns
  vim.o.tabstop = 3

  -- Enable undo/redo changes even after closing and reopening a file
  vim.o.undofile = true

  -- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
  vim.o.ignorecase = true
  vim.o.smartcase = true

  -- Keep signcolumn on by default
  vim.o.signcolumn = 'yes'

  -- Decrease update time
  vim.o.updatetime = 250

  -- Decrease mapped sequence wait time
  vim.o.timeoutlen = 300

  -- Configure how new splits should be opened
  vim.o.splitright = true
  vim.o.splitbelow = true

  -- Sets how neovim will display certain whitespace characters in the editor.
  --  See `:help 'list'`
  --  and `:help 'listchars'`
  --
  --  Notice listchars is set using `vim.opt` instead of `vim.o`.
  --  It is very similar to `vim.o` but offers an interface for conveniently interacting with tables.
  --   See `:help lua-options`
  --   and `:help lua-guide-options`
  vim.o.list = true
  vim.opt.listchars = { tab = '  ', trail = '·', nbsp = '␣' }

  -- Preview substitutions live, as you type!
  vim.o.inccommand = 'split'

  -- Show which line your cursor is on
  vim.o.cursorline = true

  -- Minimal number of screen lines to keep above and below the cursor.
  vim.o.scrolloff = 10

  -- Set rounded borders to popups
  vim.o.winborder = 'rounded'

  -- if performing an operation that would fail due to unsaved changes in the buffer (like `:q`),
  -- instead raise a dialog asking if you wish to save the current file(s)
  -- See `:help 'confirm'`
  vim.o.confirm = true

  -- [[ Basic Keymaps ]]
  --  See `:help vim.keymap.set()`

  -- Clear search highlights when pressing <Esc> in normal mode, or after leaving / or ? search
  --  See `:help hlsearch`
  vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')
  vim.api.nvim_create_autocmd('CmdlineLeave', {
    pattern = { '/', '?' },
    callback = function()
      vim.schedule(function() vim.cmd.nohlsearch() end)
    end,
  })

  -- Diagnostic Config & Keymaps
  --  See `:help vim.diagnostic.Opts`
  vim.diagnostic.config {
    update_in_insert = false,
    severity_sort = true,
    float = { border = 'rounded', source = 'if_many' },
    underline = { severity = { min = vim.diagnostic.severity.WARN } },

    -- Can switch between these as you prefer
    virtual_text = true, -- Text shows up at the end of the line
    virtual_lines = false, -- Text shows up underneath the line, with virtual lines

    -- Auto open the float, so you can easily read the errors when jumping with `[d` and `]d`
    jump = {
      on_jump = function(_, bufnr)
        vim.diagnostic.open_float {
          bufnr = bufnr,
          scope = 'cursor',
          focus = false,
        }
      end,
    },
  }

  -- Yank diagnostic message(s) under the cursor to the system clipboard.
  local function yank_diagnostic()
    local line = vim.api.nvim_win_get_cursor(0)[1] - 1
    local col = vim.api.nvim_win_get_cursor(0)[2]
    local diagnostics = vim.diagnostic.get(0, { lnum = line })
    local messages = {}

    for _, diagnostic in ipairs(diagnostics) do
      local start_col = diagnostic.col or 0
      local end_col = diagnostic.end_col
      local on_diagnostic = col >= start_col and (not end_col or end_col <= start_col or col < end_col)

      if on_diagnostic then
        local message = diagnostic.message
        if diagnostic.source then message = ('[%s] %s'):format(diagnostic.source, message) end
        if diagnostic.code then message = ('%s (%s)'):format(message, diagnostic.code) end
        table.insert(messages, message)
      end
    end

    if #messages == 0 then
      vim.notify('No diagnostic under cursor', vim.log.levels.WARN)
      return
    end

    local path = vim.fn.expand('%:.')
    if path == '' then path = '[No Name]' end
    local text = ('@%s:%d %s'):format(path, line + 1, table.concat(messages, '\n\n'))
    vim.fn.setreg('+', text)
    vim.notify('Copied diagnostic reference: ' .. text)
  end

  vim.keymap.set('n', '<leader>ye', yank_diagnostic, { desc = '[Y]ank diagnostic [E]rror' })
  vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

  -- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
  -- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
  -- is not what someone will guess without a bit more experience.
  --
  -- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
  -- or just use <C-\><C-n> to exit terminal mode
  vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })
  vim.api.nvim_create_autocmd('TermOpen', {
    pattern = '*',
    callback = function()
      vim.opt_local.number = false
      vim.opt_local.relativenumber = false
    end,
  })

  -- TIP: Disable arrow keys in normal mode
  vim.keymap.set('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
  vim.keymap.set('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
  vim.keymap.set('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
  vim.keymap.set('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')

  -- --  See `:help wincmd` for a list of all window commands
  -- vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
  -- vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
  -- vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
  -- vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

  -- Split management, tmux-like.
  vim.keymap.set('n', '<M-|>', '<cmd>vsplit<CR>', { desc = 'Vertical split' })
  vim.keymap.set('n', '<M-->', '<cmd>split<CR>', { desc = 'Horizontal split' })

  local close_split_or_buffer = function()
    local normal_windows = vim.tbl_filter(function(win) return vim.api.nvim_win_get_config(win).relative == '' end, vim.api.nvim_tabpage_list_wins(0))

    if #normal_windows > 1 then
      vim.cmd.close()
    else
      vim.cmd.bdelete()
    end
  end

  local close_buffer_keep_window = function()
    local buf = vim.api.nvim_get_current_buf()

    vim.cmd 'buffer #'

    if vim.api.nvim_get_current_buf() == buf then vim.cmd.enew() end

    vim.cmd.bdelete(buf)
  end

  vim.keymap.set('n', '<M-x>', close_split_or_buffer, { desc = 'Close split or buffer' })
  vim.keymap.set('n', '<M-=>', '<C-w>=', { desc = 'Equalize splits' })

  -- Resize splits with Alt+hjkl.
  vim.keymap.set('n', '<M-h>', '<cmd>vertical resize -10<CR>', { desc = 'Split narrower' })
  vim.keymap.set('n', '<M-l>', '<cmd>vertical resize +10<CR>', { desc = 'Split wider' })
  vim.keymap.set('n', '<M-j>', '<cmd>resize -5<CR>', { desc = 'Split shorter' })
  vim.keymap.set('n', '<M-k>', '<cmd>resize +5<CR>', { desc = 'Split taller' })

  -- NOTE: Some terminals have colliding keymaps or are not able to send distinct keycodes
  -- vim.keymap.set("n", "<C-S-h>", "<C-w>H", { desc = "Move window to the left" })
  -- vim.keymap.set("n", "<C-S-l>", "<C-w>L", { desc = "Move window to the right" })
  -- vim.keymap.set("n", "<C-S-j>", "<C-w>J", { desc = "Move window to the lower" })
  -- vim.keymap.set("n", "<C-S-k>", "<C-w>K", { desc = "Move window to the upper" })

  -- [[ Basic Autocommands ]]
  --  See `:help lua-guide-autocommands`

  -- Buffer manipulation
  vim.keymap.set('n', '<leader>n', '<cmd>bnext<CR>', { desc = 'Move to [N]ext buffer' })
  vim.keymap.set('n', '<leader>p', '<cmd>bprevious<CR>', { desc = 'Move to [P]revious buffer' })
  vim.keymap.set('n', '<leader>x', close_buffer_keep_window, { desc = '[X] Close buffer, keep split' })
  vim.keymap.set('n', '<leader>w', '<cmd>write<CR>', { desc = '[W]rite buffer' })
  vim.keymap.set('n', '<leader>fw', '<Cmd>noautocmd write<CR>', { desc = '[F]orce [W]rite without formatting' })
  vim.keymap.set('n', '<leader>!', ':!', { desc = 'Run shell command' })
  vim.keymap.set('n', '<leader>br', '<cmd>edit<CR>', { desc = '[B]uffer [R]eload from disk' })
  vim.keymap.set('n', '<leader>bR', '<cmd>edit!<CR>', { desc = '[B]uffer [R]eload from disk forcibly' })

  -- Copy file path / selection reference for pasting into AI chats
  local function copy_ref(opts)
    opts = opts or {}

    -- "%" is the current buffer's file name; ":." makes it relative to the cwd
    local path = vim.fn.expand("%:.")
    -- or absolute
    if opts.absolute then
      path = vim.fn.expand("%:p")
    end

    -- ref is what ends up in the clipboard; start with just the path
    local ref = "@" .. path

    if opts.visual then
      -- '< and '> are only set after leaving visual mode, so read the live selection:
      -- "v" is the line where visual mode was started (the anchor)
      local start_line = vim.fn.line("v")
      -- "." is the line the cursor is on now (the moving end of the selection)
      local end_line = vim.fn.line(".")
      -- if the selection was made upward, swap so start is always the smaller line
      if start_line > end_line then
        start_line, end_line = end_line, start_line
      end
      -- append the range, e.g. "lua/config/keymaps.lua:1:23"
      ref = ref .. ":" .. start_line .. ":" .. end_line
    end

    -- ask for an optional free-text note on the command line (Enter to skip)
    local note = vim.fn.input("Prompt (optional): ")
    if note ~= "" then
      -- append the note after the ref, separated by a space
      ref = ref .. " " .. note
    end

    -- write ref into the "+" register, which is the system clipboard
    vim.fn.setreg("+", ref)
    -- show a confirmation message with what was copied
    vim.notify("Copied: " .. ref)
    -- back to normal mode
    vim.api.nvim_input("<Esc>")
  end

  -- normal mode: copy just the file path
  vim.keymap.set("n", "<leader>cp", function()
    copy_ref({})
  end, { desc = "Copy file path" })

  -- visual mode: copy the file path plus the selected line range
  vim.keymap.set('n', '<leader>yp', function()
    copy_ref({})
  end, { desc = '[Y]ank relative file [P]ath' })

  vim.keymap.set("v", "<leader>yp", function()
    copy_ref({ visual = true })
  end, { desc = "[Y]ank relative file [P]ath with line range from visual selection" })

  vim.keymap.set('n', '<leader>yP', function()
    copy_ref({ absolute = true })
  end, { desc = '[Y]ank absolute file [P]ath' })

  vim.keymap.set("v", "<leader>yP", function()
    copy_ref({ visual = true })
  end, { desc = "[Y]ank absolute file [P]ath with line range from visual selection" })

  -- Highlight when yanking (copying) text
  --  Try it with `yap` in normal mode
  --  See `:help vim.hl.on_yank()`
  vim.api.nvim_create_autocmd('TextYankPost', {
    desc = 'Highlight when yanking (copying) text',
    group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
    callback = function() vim.hl.on_yank() end,
  })

  -- auto resize splits when the terminal's window is resized
  vim.api.nvim_create_autocmd("VimResized", {
    command = "wincmd =",
  })
end

-- ============================================================
-- SECTION 2: PLUGIN MANAGER INTRO
-- vim.pack intro, build hooks
-- ============================================================
do
  -- [[ Intro to `vim.pack` ]]
  -- `vim.pack` is a new plugin manager built into Neovim,
  --  which provides a Lua interface for installing and managing plugins.
  --
  --  See `:help vim.pack`, `:help vim.pack-examples` or the
  --  excellent blog post from the creator of vim.pack and mini.nvim:
  --  https://echasnovski.com/blog/2026-03-13-a-guide-to-vim-pack
  --
  --  To inspect plugin state and pending updates, run
  --    :lua vim.pack.update(nil, { offline = true })
  --
  --  To update plugins, run
  --    :lua vim.pack.update()
  --
  --
  --  Throughout the rest of the config there will be examples
  --  of how to install and configure plugins using `vim.pack`.
  --
  --  In this section we set up some autocommands to run build
  --  steps for certain plugins after they are installed or updated.

  local function run_build(name, cmd, cwd)
    local result = vim.system(cmd, { cwd = cwd }):wait()
    if result.code ~= 0 then
      local stderr = result.stderr or ''
      local stdout = result.stdout or ''
      local output = stderr ~= '' and stderr or stdout
      if output == '' then output = 'No output from build command.' end
      vim.notify(('Build failed for %s:\n%s'):format(name, output), vim.log.levels.ERROR)
    end
  end

  -- This autocommand runs after a plugin is installed or updated and
  --  runs the appropriate build command for that plugin if necessary.
  --
  -- See `:help vim.pack-events`
  vim.api.nvim_create_autocmd('PackChanged', {
    callback = function(ev)
      local name = ev.data.spec.name
      local kind = ev.data.kind
      if kind ~= 'install' and kind ~= 'update' then return end

      if name == 'telescope-fzf-native.nvim' and vim.fn.executable 'make' == 1 then
        run_build(name, { 'make' }, ev.data.path)
        return
      end

      if name == 'LuaSnip' then
        if vim.fn.has 'win32' ~= 1 and vim.fn.executable 'make' == 1 then run_build(name, { 'make', 'install_jsregexp' }, ev.data.path) end
        return
      end

      if name == 'nvim-treesitter' then
        if not ev.data.active then vim.cmd.packadd 'nvim-treesitter' end
        vim.cmd 'TSUpdate'
        return
      end
    end,
  })
end

---Because most plugins are hosted on GitHub, you can use the helper
---function to have less repetition in the following sections.
---@param repo string
---@return string
local function gh(repo) return 'https://github.com/' .. repo end

-- ============================================================
-- SECTION 3: UI / CORE UX PLUGINS
-- guess-indent, gitsigns, which-key, colorscheme, todo-comments, mini modules
-- ============================================================
do
  -- [[ Installing and Configuring Plugins ]]
  --
  -- To install a plugin simply call `vim.pack.add` with its git url.
  -- This will download the default branch of the plugin, which will usually be `main` or `master`
  -- You can also have more advanced specs, which we will talk about later.
  --
  -- For most plugins its not enough to install them, you also need to call their `.setup()` to start them.
  --
  -- For example, lets say we want to install `guess-indent.nvim` - a plugin for
  -- automatically detecting and setting the indentation.
  --
  -- We first install it from https://github.com/NMAC427/guess-indent.nvim
  -- and then call its `setup()` function to start it with default settings.
  vim.pack.add { gh 'NMAC427/guess-indent.nvim' }
  require('guess-indent').setup {}

  vim.pack.add { gh 'brenoprata10/nvim-highlight-colors' }
  require('nvim-highlight-colors').setup {}

  -- Because lua is a real programming language, you can also have some logic to your installation -
  -- like only installing a plugin if a condition is met.
  --
  -- Here we only install `nvim-web-devicons` (which adds pretty icons) if we have a Nerd Font,
  -- since otherwise the icons won't display properly.
  if vim.g.have_nerd_font then vim.pack.add { gh 'nvim-tree/nvim-web-devicons' } end

  -- Here is a more advanced configuration example that passes options to `gitsigns.nvim`
  --
  -- See `:help gitsigns` to understand what each configuration key does.
  -- Adds git related signs to the gutter, as well as utilities for managing changes
  vim.pack.add { gh 'lewis6991/gitsigns.nvim' }
  require('gitsigns').setup {
    signs = {
      add = { text = '┃' },
      change = { text = '┃' },
      delete = { text = '_' },
      topdelete = { text = '‾' },
      changedelete = { text = '~' },
      untracked = { text = '┆' },
    },
    signs_staged = {
      add = { text = '┃' },
      change = { text = '┃' },
      delete = { text = '_' },
      topdelete = { text = '‾' },
      changedelete = { text = '~' },
      untracked = { text = '┆' },
    },
    signs_staged_enable = true,
    current_line_blame_opts = {
      delay = 0,
    },
  }

  -- Open a searchable list of all uncommitted files in your project
  vim.keymap.set('n', '<leader>gs', '<cmd>Telescope git_status<CR>', { desc = 'Search [G]it [S]tatus' })
  vim.keymap.set('n', '<leader>gb', '<cmd>Gitsigns toggle_current_line_blame<CR>', { desc = '[G]it [B]lame current line toggle' })

  -- LazyGit needs a real TTY, so run it in a temporary terminal buffer.
  local function open_lazygit()
    vim.cmd 'update'
    vim.cmd 'botright new'
    vim.cmd 'resize 100%'

    local buf = vim.api.nvim_get_current_buf()
    vim.bo[buf].bufhidden = 'wipe'
    vim.fn.termopen('lazygit', {
      on_exit = function()
        vim.schedule(function()
          if vim.api.nvim_buf_is_valid(buf) then vim.api.nvim_buf_delete(buf, { force = true }) end
        end)
      end,
    })
    vim.cmd 'startinsert'
  end

  vim.keymap.set('n', '<leader>lg', open_lazygit, { desc = 'Open [L]azy[G]it' })

  vim.pack.add { gh 'sindrets/diffview.nvim' }
  require('diffview').setup {
    keymaps = {
      file_panel = {
        -- This completely frees up <leader>w globally and inside diffview
        { 'n', '<C-w><C-f>', false },
        { 'n', '<C-w>gf', false },
      },
    },
  }
  vim.keymap.set('n', '<leader>gdo', '<cmd>DiffviewOpen<CR>', { desc = '[G]it [D]iff [O]pen' })
  vim.keymap.set('n', '<leader>gdc', '<cmd>DiffviewClose<CR>', { desc = '[G]it [D]iff [C]lose' })

  --
  -- Useful plugin to show you pending keybinds.
  vim.pack.add { gh 'folke/which-key.nvim' }
  require('which-key').setup {
    -- Delay between pressing a key and opening which-key (milliseconds)
    delay = 0,
    icons = { mappings = vim.g.have_nerd_font },
    -- Document existing key chains
    spec = {
      { '<leader>a', group = '[A]I' },
      { '<leader>s', group = '[S]earch', mode = { 'n', 'v' } },
      { '<leader>t', group = '[T]oggle' },
      { '<leader>g', group = '[G]it', mode = { 'n', 'v' } },
      { 'gt', group = 'LSP Actions', mode = { 'n' } },
    },
  }
  vim.keymap.set('n', ']h', '<cmd>Gitsigns next_hunk<CR>', { desc = 'Next Git hunk' })
  vim.keymap.set('n', '[h', '<cmd>Gitsigns prev_hunk<CR>', { desc = 'Previous Git hunk' })

  -- [[ Colorscheme ]]
  -- You can easily change to a different colorscheme.
  -- Change the name of the colorscheme plugin below, and then
  -- change the command under that to load whatever the name of that colorscheme is.
  --
  -- If you want to see what colorschemes are already installed, you can use `:Telescope colorscheme`.
  vim.pack.add { gh 'folke/tokyonight.nvim' }

  ---@diagnostic disable-next-line: missing-fields
  require('tokyonight').setup {
    styles = {
      comments = { italic = false }, -- Disable italics in comments
    },
  }

  vim.pack.add { { src = 'https://github.com/catppuccin/nvim', name = 'catppuccin' } }

  require('catppuccin').setup {
    flavour = 'auto', -- latte, frappe, macchiato, mocha
    background = { -- :h background
      light = 'latte',
      dark = 'mocha',
    },
    transparent_background = true, -- disables setting the background color.
    float = {
      transparent = true, -- enable transparent floating windows
      solid = true, -- use solid styling for floating windows, see |winborder|
    },
    dim_inactive = {
        enabled = true, -- dims the background color of inactive window
        shade = "dark",
        percentage = 0.5, -- percentage of the shade to apply to the inactive window
    },
  }
  -- Load the colorscheme here.
  -- Like many other themes, this one has different styles, and you could load
  -- any other, such as 'tokyonight-storm', 'tokyonight-moon', or 'tokyonight-day'.
  vim.cmd.colorscheme 'catppuccin-nvim'

  -- Highlight todo, notes, etc in comments
  vim.pack.add { gh 'folke/todo-comments.nvim' }
  require('todo-comments').setup { signs = false }

  -- [[ mini.nvim ]]
  --  A collection of various small independent plugins/modules
  vim.pack.add { gh 'nvim-mini/mini.nvim' }

  local animate = require 'mini.animate'
  animate.setup {
    cursor = {
      enable = false,
    },
    scroll = {
      timing = animate.gen_timing.linear { duration = 50, unit = 'total' },
    },
    resize = {
      enable = false,
    },
  }

  -- Better Around/Inside textobjects
  --
  -- Examples:
  --  - va)  - [V]isually select [A]round [)]paren
  --  - yiiq - [Y]ank [I]nside [I]+1 [Q]uote
  --  - ci'  - [C]hange [I]nside [']quote
  local ai = require 'mini.ai'
  ai.setup {
    -- NOTE: Avoid conflicts with the built-in incremental selection mappings on Neovim>=0.12 (see `:help treesitter-incremental-selection`)
    mappings = {
      around_next = 'aa',
      inside_next = 'ii',
    },
    custom_textobjects = {
      F = ai.gen_spec.treesitter {
        a = '@function.outer',
        i = '@function.inner',
      },
    },
    n_lines = 500,
  }

  -- Add/delete/replace surroundings (brackets, quotes, etc.)
  --
  -- - saiw) - [S]urround [A]dd [I]nner [W]ord [)]Paren
  -- - sd'   - [S]urround [D]elete [']quotes
  -- - sr)'  - [S]urround [R]eplace [)] [']
  require('mini.surround').setup()
  require('mini.pairs').setup()

  -- Simple and easy statusline.
  --  You could remove this setup call if you don't like it,
  --  and try some other statusline plugin
  local statusline = require 'mini.statusline'

  require('mini.statusline').setup {
    use_icons = vim.g.have_nerd_font,
    content = {
      active = function()
        local mode, mode_hl = MiniStatusline.section_mode { trunc_width = 120 }
        local git = MiniStatusline.section_git { trunc_width = 75 }
        local diagnostics = MiniStatusline.section_diagnostics {
          trunc_width = 75,
          signs = { ERROR = '󰅚 ', WARN = '󰀪 ', INFO = '󰋽 ', HINT = '󰌶' },
        }
        local filename = MiniStatusline.section_filename { trunc_width = 140 }
        local location = MiniStatusline.section_location { trunc_width = 90 }
        local search = MiniStatusline.section_searchcount { trunc_width = 75 }

        -- Stitch them together in whatever layout order you prefer!
        return MiniStatusline.combine_groups {
          { hl = mode_hl, strings = { mode } },
          { hl = 'MiniStatuslineDevinfo', strings = { git } },
          '%<', -- Truncate here if everything doesn't fit
          -- 2. Add the diagnostics section to the layout
          { hl = 'MiniStatuslineFilename', strings = { filename } },
          '%=', -- Push everything past this point to the right side
          { hl = 'MiniStatuslineDevinfo', strings = { diagnostics } },
          { hl = mode_hl, strings = { location, search } },
        }
      end,
    },
  }
  -- You can configure sections in the statusline by overriding their
  -- default behavior. For example, here we set the section for
  -- cursor location to LINE:COLUMN
  ---@diagnostic disable-next-line: duplicate-set-field
  statusline.section_location = function() return '%2l:%-2v' end

  -- ... and there is more!
  --  Check out: https://github.com/nvim-mini/mini.nvim
end

-- ============================================================
-- SECTION 4: SEARCH & NAVIGATION
-- Telescope setup, keymaps, LSP picker mappings
-- ============================================================
do
  vim.pack.add { gh 'christoomey/vim-tmux-navigator' }
  vim.keymap.set({ 'n' }, '<c-h>', '<cmd><C-U>TmuxNavigateLeft<cr>', { desc = '← [H] left pane' })
  vim.keymap.set({ 'n' }, '<c-j>', '<cmd><C-U>TmuxNavigateDown<cr>', { desc = '↓ [J] down pane' })
  vim.keymap.set({ 'n' }, '<c-k>', '<cmd><C-U>TmuxNavigateUp<cr>', { desc = '↑ [K] up pane' })
  vim.keymap.set({ 'n' }, '<c-l>', '<cmd><C-U>TmuxNavigateRight<cr>', { desc = '→ [L] right pane' })

  -- FLASH: quick jump/search navigation
  vim.pack.add { gh 'folke/flash.nvim' }
  require('flash').setup {}

  vim.keymap.set({ 'n', 'x', 'o' }, 'fj', function() require('flash').jump() end, { desc = '[F]lash [J]ump to target' })
  vim.keymap.set({ 'n', 'x', 'o' }, 'ft', function() require('flash').treesitter() end, { desc = '[F]lash jump in [T]ree' })
  vim.keymap.set('o', 'j', function() require('flash').remote() end, { desc = 'Flash [J]ump (eg yj to flash jump during yank)' })
  vim.keymap.set({ 'o', 't' }, 'R', function() require('flash').treesitter_search() end, { desc = '[F]lash jump in [T]ree' })
  vim.keymap.set('c', '<C-s>', function() require('flash').toggle() end, { desc = 'Toggle Flash Search' })

  -- [[ Fuzzy Finder (files, lsp, etc) ]]
  --
  -- Telescope is a fuzzy finder that comes with a lot of different things that
  -- it can fuzzy find! It's more than just a "file finder", it can search
  -- many different aspects of Neovim, your workspace, LSP, and more!
  --
  -- There are lots of other alternative pickers (like snacks.picker, or fzf-lua)
  -- so feel free to experiment and see what you like!
  --
  -- The easiest way to use Telescope, is to start by doing something like:
  --  :Telescope help_tags
  --
  -- After running this command, a window will open up and you're able to
  -- type in the prompt window. You'll see a list of `help_tags` options and
  -- a corresponding preview of the help.
  --
  -- Two important keymaps to use while in Telescope are:
  --  - Insert mode: <c-/>
  --  - Normal mode: ?
  --
  -- This opens a window that shows you all of the keymaps for the current
  -- Telescope picker. This is really useful to discover what Telescope can
  -- do as well as how to actually do it!

  ---@type (string|vim.pack.Spec)[]
  local telescope_plugins = {
    gh 'nvim-lua/plenary.nvim',
    gh 'nvim-telescope/telescope.nvim',
    gh 'nvim-telescope/telescope-ui-select.nvim',
  }
  if vim.fn.executable 'make' == 1 then table.insert(telescope_plugins, gh 'nvim-telescope/telescope-fzf-native.nvim') end

  -- NOTE: You can install multiple plugins at once
  vim.pack.add(telescope_plugins)

  -- See `:help telescope` and `:help telescope.setup()`
  require('telescope').setup {
    -- You can put your default mappings / updates / etc. in here
    --  All the info you're looking for is in `:help telescope.setup()`
    --
    -- defaults = {
    --   mappings = {
    --     i = { ['<c-enter>'] = 'to_fuzzy_refine' },
    --   },
    -- },
    defaults = {
      layout_config = {
        prompt_position = 'top',
      },
      sorting_strategy = 'ascending',
    },
    pickers = {
      find_files = {
        hidden = true,
        find_command = {
          'fd',
          '--type',
          'f',
          '--hidden',
          '--exclude',
          '.git',
        },
      },
    },
    extensions = {
      ['ui-select'] = { require('telescope.themes').get_dropdown() },
    },
  }

  -- Enable Telescope extensions if they are installed
  pcall(require('telescope').load_extension, 'fzf')
  pcall(require('telescope').load_extension, 'ui-select')

  -- See `:help telescope.builtin`
  local builtin = require 'telescope.builtin'
  vim.keymap.set('n', '<leader>sh', builtin.help_tags, { desc = '[S]earch [H]elp' })
  vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = '[S]earch [K]eymaps' })
  vim.keymap.set('n', '<leader>sf', builtin.find_files, { desc = '[S]earch [F]iles' })
  vim.keymap.set('n', '<leader>sF', function()
    builtin.find_files {
      hidden = true,
      find_command = {
        'fd',
        '--type',
        'f',
        '--hidden',
        '--no-ignore',
        '--exclude',
        '.git',
        '--exclude',
        'node_modules',
        '--exclude',
        '.next',
      },
    }
  end, { desc = '[S]earch all [F]iles (incl. gitignored)' })
  vim.keymap.set('n', '<leader>ss', builtin.builtin, { desc = '[S]earch [S]elect Telescope' })
  vim.keymap.set({ 'n', 'v' }, '<leader>sw', builtin.grep_string, { desc = '[S]earch current [W]ord' })
  vim.keymap.set('n', '<leader>sg', builtin.live_grep, { desc = '[S]earch by [G]rep' })
  vim.keymap.set('n', '<leader>sd', builtin.diagnostics, { desc = '[S]earch [D]iagnostics' })
  vim.keymap.set('n', '<leader>sr', builtin.resume, { desc = '[S]earch [R]esume' })
  vim.keymap.set('n', '<leader>s.', builtin.oldfiles, { desc = '[S]earch Recent Files ("." for repeat)' })
  vim.keymap.set('n', '<leader>sc', builtin.commands, { desc = '[S]earch [C]ommands' })
  vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = '[ ] Find existing buffers' })

  -- Add Telescope-based LSP pickers when an LSP attaches to a buffer.
  -- If you later switch picker plugins, this is where to update these mappings.
  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('telescope-lsp-attach', { clear = true }),
    callback = function(event)
      local buf = event.buf

      -- Find references for the word under your cursor.
      vim.keymap.set('n', 'gtr', builtin.lsp_references, { buffer = buf, desc = '[G]o[T]o [R]eferences' })

      -- Jump to the implementation of the word under your cursor.
      -- Useful when your language has ways of declaring types without an actual implementation.
      vim.keymap.set('n', 'gti', builtin.lsp_implementations, { buffer = buf, desc = '[d]o[T]o [I]mplementation' })

      -- Jump to the definition of the word under your cursor.
      -- This is where a variable was first declared, or where a function is defined, etc.
      -- To jump back, press <C-t>.
      vim.keymap.set('n', 'gtd', builtin.lsp_definitions, { buffer = buf, desc = '[G]o[T]o [D]efinition' })

      -- Fuzzy find all the symbols in your current document.
      -- Symbols are things like variables, functions, types, etc.
      vim.keymap.set('n', 'gtds', builtin.lsp_document_symbols, { buffer = buf, desc = '[G]o[T]o [D]ocument [S]ymbols' })

      -- Fuzzy find all the symbols in your current workspace.
      -- Similar to document symbols, except searches over your entire project.
      vim.keymap.set('n', 'gtws', builtin.lsp_dynamic_workspace_symbols, { buffer = buf, desc = '[G]o[T]o [W]orkspace [S]ymbols' })

      -- Jump to the type of the word under your cursor.
      -- Useful when you're not sure what type a variable is and you want to see
      -- the definition of its *type*, not where it was *defined*.
      vim.keymap.set('n', 'gttd', builtin.lsp_type_definitions, { buffer = buf, desc = '[G]o[T]o [T]ype [D]efinition' })
    end,
  })

  -- Override default behavior and theme when searching
  vim.keymap.set('n', '<leader>/', function()
    -- You can pass additional configuration to Telescope to change the theme, layout, etc.
    builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
      winblend = 10,
      previewer = false,
    })
  end, { desc = '[/] Fuzzily search in current buffer' })

  -- It's also possible to pass additional configuration options.
  --  See `:help telescope.builtin.live_grep()` for information about particular keys
  vim.keymap.set(
    'n',
    '<leader>s/',
    function()
      builtin.live_grep {
        grep_open_files = true,
        prompt_title = 'Live Grep in Open Files',
      }
    end,
    { desc = '[S]earch [/] in Open Files' }
  )

  -- Shortcut for searching your Neovim configuration files
  vim.keymap.set('n', '<leader>sn', function() builtin.find_files { cwd = vim.fn.stdpath 'config' } end, { desc = '[S]earch [N]eovim files' })

  -- OIL: file navigation and management
  vim.pack.add { gh 'stevearc/oil.nvim' }

  require('oil').setup {
    skip_confirm_for_simple_edit = true,
    keymaps = {
      ["g?"] = { "actions.show_help", mode = "n" },
      ["<CR>"] = "actions.select",
      ["<C-v>"] = { "actions.select", opts = { vertical = true } },
      ["<C-t>"] = { "actions.select", opts = { tab = true } },
      ["<C-p>"] = "actions.preview",
      ["<C-c>"] = { "actions.close", mode = "n" },
      ["<C-l>"] = "actions.refresh",
      ["-"] = { "actions.parent", mode = "n" },
      ["_"] = { "actions.open_cwd", mode = "n" },
      ["`"] = { "actions.cd", mode = "n" },
      ["g~"] = { "actions.cd", opts = { scope = "tab" }, mode = "n" },
      ["gs"] = { "actions.change_sort", mode = "n" },
      ["gx"] = "actions.open_external",
      ["g."] = { "actions.toggle_hidden", mode = "n" },
      ["g\\"] = { "actions.toggle_trash", mode = "n" },
    },
    view_options = {
      show_hidden = true,
    },
  }

  vim.keymap.set('n', '-', '<CMD>Oil --float<CR>', { desc = 'Open parent directory' })

  -- Adds LSP diagnostics info to files in oil
  vim.pack.add { gh 'JezerM/oil-lsp-diagnostics.nvim'}
  require("oil-lsp-diagnostics").setup({
    count = true,
    parent_dirs = true,
    diagnostic_colors = {
      error = "DiagnosticError",
      warn  = "DiagnosticWarn",
      info  = "DiagnosticInfo",
      hint  = "DiagnosticHint",
    },
    diagnostic_symbols = {
      error = "",
      warn = "",
      info = "",
      hint = "󰌶",
    }
  })


  -- Adds Git Signs to files and directories in oil
  vim.pack.add { gh 'malewicz1337/oil-git.nvim' }

  require('oil-git').setup {
    symbol_position = 'signcolumn',
    can_use_signcolumn = function ()
      return 'yes:1'
    end,
    highlights = {
       OilGitAdded = { fg = '#008000', bold = true },
       OilGitModifiedStaged = { fg = '#9a6700', bold = true },
       OilGitModifiedUnstaged = { fg = '#b26a00', bold = true },
       OilGitBranch = { fg = '#0969da', bold = true },
       OilGitRenamed = { fg = '#8250df', bold = true },
       OilGitDeleted = { fg = '#cf222e', bold = true },
       OilGitCopied = { fg = '#8250df', bold = true },
       OilGitConflict = { fg = '#bc4c00', bold = true },
       OilGitUntracked = { fg = '#0969da', bold = true },
       OilGitIgnored = { fg = '#6e7781' },
     },
  }

  vim.pack.add { gh 'rachartier/tiny-inline-diagnostic.nvim' }
  vim.diagnostic.config({ virtual_text = false }) -- Disable Neovim's default virtual text diagnostics
  require('tiny-inline-diagnostic').setup {
    preset= 'powerline'
  }
end

-- ============================================================
-- SECTION 5: LSP
-- LSP keymaps, server configuration, Mason tools installations
-- ============================================================
do
  -- [[ LSP Configuration ]]
  -- Brief aside: **What is LSP?**
  --
  -- LSP is an initialism you've probably heard, but might not understand what it is.
  --
  -- LSP stands for Language Server Protocol. It's a protocol that helps editors
  -- and language tooling communicate in a standardized fashion.
  --
  -- In general, you have a "server" which is some tool built to understand a particular
  -- language (such as `gopls`, `lua_ls`, `rust_analyzer`, etc.). These Language Servers
  -- (sometimes called LSP servers, but that's kind of like ATM Machine) are standalone
  -- processes that communicate with some "client" - in this case, Neovim!
  --
  -- LSP provides Neovim with features like:
  --  - Go to definition
  --  - Find references
  --  - Autocompletion
  --  - Symbol Search
  --  - and more!
  --
  -- Thus, Language Servers are external tools that must be installed separately from
  -- Neovim. This is where `mason` and related plugins come into play.
  --
  -- If you're wondering about lsp vs treesitter, you can check out the wonderfully
  -- and elegantly composed help section, `:help lsp-vs-treesitter`

  -- Useful status updates for LSP.
  vim.pack.add { gh 'j-hui/fidget.nvim' }
  require('fidget').setup {}

  --  This function gets run when an LSP attaches to a particular buffer.
  --    That is to say, every time a new file is opened that is associated with
  --    an lsp (for example, opening `main.rs` is associated with `rust_analyzer`) this
  --    function will be executed to configure the current buffer
  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
    callback = function(event)
      -- NOTE: Remember that Lua is a real programming language, and as such it is possible
      -- to define small helper and utility functions so you don't have to repeat yourself.
      --
      -- In this case, we create a function that lets us more easily define mappings specific
      -- for LSP related items. It sets the mode, buffer and description for us each time.
      local map = function(keys, func, desc, mode)
        mode = mode or 'n'
        vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
      end

      map('K', vim.lsp.buf.hover, 'Docs')
      map('<C-s>', vim.lsp.buf.signature_help, 'Signature Docs')

      -- Rename the variable under your cursor.
      --  Most Language Servers support renaming across files, etc.
      map('<leader>r', vim.lsp.buf.rename, '[R]ename')

      -- Execute a code action, usually your cursor needs to be on top of an error
      -- or a suggestion from your LSP for this to activate.
      map('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction', { 'n', 'x' })

      -- WARN: This is not Goto Definition, this is Goto Declaration.
      --  For example, in C this would take you to the header.
      map('gtD', vim.lsp.buf.declaration, '[G]o[T]o [D]eclaration')

      -- The following two autocommands are used to highlight references of the
      -- word under your cursor when your cursor rests there for a little while.
      --    See `:help CursorHold` for information about when this is executed
      --
      -- When you move your cursor, the highlights will be cleared (the second autocommand).
      local client = vim.lsp.get_client_by_id(event.data.client_id)
      if client and client:supports_method('textDocument/documentHighlight', event.buf) then
        local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
        vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
          buffer = event.buf,
          group = highlight_augroup,
          callback = vim.lsp.buf.document_highlight,
        })

        vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
          buffer = event.buf,
          group = highlight_augroup,
          callback = vim.lsp.buf.clear_references,
        })

        vim.api.nvim_create_autocmd('LspDetach', {
          group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
          callback = function(event2)
            vim.lsp.buf.clear_references()
            vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
          end,
        })
      end

      -- The following code creates a keymap to toggle inlay hints in your
      -- code, if the language server you are using supports them
      --
      -- This may be unwanted, since they displace some of your code
      if client and client:supports_method('textDocument/inlayHint', event.buf) then
        map('<leader>th', function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf }) end, '[T]oggle Inlay [H]ints')
      end
    end,
  })

  -- Enable the following language servers
  --  Feel free to add/remove any LSPs that you want here. They will automatically be installed.
  --  See `:help lsp-config` for information about keys and how to configure
  ---@type table<string, vim.lsp.Config>
  local servers = {
    -- GO
    gopls = {},

    -- JS/TS ecosystsem servers
    -- NOTE: Some languages (like typescript) have entire language plugins that can be useful:
    --    https://github.com/pmizio/typescript-tools.nvim
    --    But for many setups, the LSP (`ts_ls`) will work just fine
    ts_ls = {},
    eslint = {},
    tailwindcss = {},
    cssls = {},
    html = {},
    jsonls = {},

    -- Terraform
    terraformls = {},

    -- LUA
    stylua = {}, -- Used to format Lua code
    lua_ls = {
      -- Special Lua Config, as recommended by neovim help docs
      on_init = function(client)
        client.server_capabilities.documentFormattingProvider = false -- Disable formatting (formatting is done by stylua)

        if client.workspace_folders then
          local path = client.workspace_folders[1].name
          if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then return end
        end

        client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua, {
          runtime = {
            version = 'LuaJIT',
            path = { 'lua/?.lua', 'lua/?/init.lua' },
          },
          workspace = {
            checkThirdParty = false,
            -- NOTE: this is a lot slower and will cause issues when working on your own configuration.
            --  See https://github.com/neovim/nvim-lspconfig/issues/3189
            library = vim.tbl_extend('force', vim.api.nvim_get_runtime_file('', true), {
              '${3rd}/luv/library',
              '${3rd}/busted/library',
            }),
          },
        })
      end,
      ---@type lspconfig.settings.lua_ls
      settings = {
        Lua = {
          format = { enable = false }, -- Disable formatting (formatting is done by stylua)
        },
      },
    },
  }

  vim.pack.add {
    gh 'neovim/nvim-lspconfig',
    gh 'mason-org/mason.nvim',
    gh 'mason-org/mason-lspconfig.nvim',
    gh 'WhoIsSethDaniel/mason-tool-installer.nvim',
  }

  -- Automatically install LSPs and related tools to stdpath for Neovim
  require('mason').setup {}

  -- Ensure the servers and tools above are installed
  --
  -- To check the current status of installed tools and/or manually install
  -- other tools, you can run
  --    :Mason
  --
  -- You can press `g?` for help in this menu.
  local ensure_installed = vim.tbl_keys(servers or {})
  vim.list_extend(ensure_installed, {
    -- GO ecosystem
    'goimports',
    'gofumpt',
    'staticcheck',

    -- JS ecosystem
    'prettierd',

    -- Terraform / OpenTofu
    'terraform',

    -- Postgres
    'pgformatter',
  })

  require('mason-tool-installer').setup { ensure_installed = ensure_installed }

  for name, server in pairs(servers) do
    vim.lsp.config(name, server)
    vim.lsp.enable(name)
  end
end

-- ============================================================
-- SECTION 6: FORMATTING
-- conform.nvim setup and keymap
-- ============================================================
do
  -- [[ Formatting ]]
  vim.pack.add { gh 'stevearc/conform.nvim' }
  require('conform').setup {
    notify_on_error = false,
    format_on_save = function(bufnr)
      -- You can specify filetypes to autoformat on save here:
      local enabled_filetypes = {
        go = true,
        javascript = true,
        javascriptreact = true,
        typescript = true,
        typescriptreact = true,
        css = true,
        scss = true,
        html = true,
        json = true,
        markdown = true,
        sql = true,
      }
      if enabled_filetypes[vim.bo[bufnr].filetype] then
        return { timeout_ms = 3000 }
      else
        return nil
      end
    end,
    default_format_opts = {
      lsp_format = 'fallback', -- Use external formatters if configured below, otherwise use LSP formatting. Set to `false` to disable LSP formatting entirely.
    },
    -- You can also specify external formatters in here.
    formatters_by_ft = {
      go = {
        'goimports',
        'gofmt',
      },
      -- JS ecosystem
      javascript = { 'prettierd' },
      javascriptreact = { 'prettierd' },
      typescript = { 'prettierd' },
      typescriptreact = { 'prettierd' },
      css = { 'prettierd' },
      scss = { 'prettierd' },
      html = { 'prettierd' },
      json = { 'prettierd' },
      markdown = { 'prettierd' },
      sql = {
        'pg_format',
        extra_args = { '--wrap-limit', '80', '--wrap-after', '1', '--comma-break' },
      },
    },
  }

  vim.keymap.set({ 'n', 'v' }, '<leader>f', function() require('conform').format { async = true } end, { desc = '[F]ormat buffer' })

  -- Split comma-separated items onto separate lines in the visual selection.
  vim.keymap.set('v', '<leader>s,', ':s/,/,\\r/g<CR>', { desc = '[S]plit selection at [,] commas' })

  vim.pack.add { gh 'MeanderingProgrammer/render-markdown.nvim'}
  require('render-markdown').setup({
    pipe_table = { enabled = false },
    heading = {
      sign = false,
      border = true,
      border_virtual = true,
      position = 'inline',
      above = '▄',
      below = '▀',
      left_pad = 2,
    },
  })

  vim.pack.add { gh 'ice345/markdown-table-wrap.nvim' }
  require('markdown-table-wrap').setup({})

end

-- ============================================================
-- SECTION 7: AUTOCOMPLETE & SNIPPETS & LLM
-- blink.cmp and luasnip setup
-- ============================================================
do
  -- [[ Snippet Engine ]]

  -- NOTE: You can also specify plugin using a version range for its git tag.
  --  See `:help vim.version.range()` for more info
  vim.pack.add { { src = gh 'L3MON4D3/LuaSnip', version = vim.version.range '2.*' } }
  require('luasnip').setup {}

  -- `friendly-snippets` contains a variety of premade snippets.
  --    See the README about individual language/framework/plugin snippets:
  --    https://github.com/rafamadriz/friendly-snippets
  --
  vim.pack.add { gh 'rafamadriz/friendly-snippets' }
  require('luasnip.loaders.from_vscode').lazy_load()

  vim.g.llama_config = {
    show_info = 0,
    n_cmpl = 3,

    -- Autocomplete engine
    -- Keep plugin trigger private; user-facing <leader>ai maps below.
    keymap_fim_trigger     = "<M-i>",
    -- Keep llama.vim on a private key so blink.cmp can own <C-y>.
    -- blink's <C-y> mapping below falls back to this when the completion menu is closed.
    keymap_fim_accept_full = "<M-y>",
    keymap_fim_accept_line = "<C-j>",
    keymap_fim_accept_word = "<C-l>",
    -- Avoid <C-n>/<C-p>: blink.cmp uses those for menu selection.
    keymap_fim_next        = "<M-n>",
    keymap_fim_prev        = "<M-N>",

    auto_fim_debounce_ms  = 150,
   }
   vim.pack.add { { src = gh 'Tom-Bury/llama.vim', version = 'feat/debounce' } }

  local trigger_llama_fim = function()
    vim.cmd.startinsert()
    vim.schedule(function() vim.api.nvim_feedkeys(vim.keycode '<M-i>', 'i', false) end)
  end

  vim.keymap.set('n', '<leader>aic', function() vim.fn['llama#toggle_auto_fim']() end, { desc = '[AI] Toggle [C]ompletion' })
  vim.keymap.set('n', '<leader>aif', trigger_llama_fim, { desc = '[AI] Trigger [F]IM completion' })
  vim.keymap.set('i', '<M-i>', function()
    vim.api.nvim_feedkeys(vim.keycode '<M-i>', 'i', false)
  end, { desc = '[A]I completion' })

  vim.keymap.set('n', '<leader>aii', function()
    local line = vim.api.nvim_get_current_line()
    if line == '' then
      vim.notify('Current line is empty', vim.log.levels.WARN)
      return
    end

    vim.notify('Asking Codex...', vim.log.levels.INFO)
    local output = vim.fn.systemlist({ 'zsh', '-ic', 'ask_codex --quiet --plain -- ' .. vim.fn.shellescape(line) })

    if vim.v.shell_error ~= 0 then
      vim.notify(table.concat(output, '\n'), vim.log.levels.ERROR)
      return
    end

    if #output == 0 then
      vim.notify('Codex returned no output', vim.log.levels.WARN)
      return
    end

    vim.api.nvim_buf_set_lines(0, vim.fn.line('.') - 1, vim.fn.line('.'), false, output)
  end, { desc = '[AI] [I]nsert Codex output of current line' })

  -- [[ Autocomplete Engine ]]
  vim.pack.add { { src = gh 'saghen/blink.cmp', version = vim.version.range '1.*' } }
  require('blink.cmp').setup {
    keymap = {
      -- 'default' (recommended) for mappings similar to built-in completions
      --   <c-y> to accept ([y]es) the completion.
      --    This will auto-import if your LSP supports it.
      --    This will expand snippets if the LSP sent a snippet.
      -- 'super-tab' for tab to accept
      -- 'enter' for enter to accept
      -- 'none' for no mappings
      --
      -- For an understanding of why the 'default' preset is recommended,
      -- you will need to read `:help ins-completion`
      --
      -- No, but seriously. Please read `:help ins-completion`, it is really good!
      --
      -- All presets have the following mappings:
      -- <c-space>: Open menu or open docs if already open
      -- <c-n>/<c-p> or <up>/<down>: Select next/previous item
      -- <c-e>: Hide menu
      -- <c-k>: Toggle signature help
      --
      -- Keep Tab/Shift-Tab as normal indentation keys instead of snippet-jump keys.
      -- Use <c-n>/<c-p> for completion selection and <c-y> to accept.
      -- See `:help blink-cmp-config-keymap` for defining your own keymap
      preset = 'default',
      ['<Tab>'] = {},
      ['<S-Tab>'] = {},
      ['<C-y>'] = {
        function(cmp)
          if cmp.is_visible() then return cmp.accept() end

          vim.api.nvim_feedkeys(vim.keycode '<M-y>', 'i', false)
          return true
        end,
      },

      -- For more advanced Luasnip keymaps (e.g. selecting choice nodes, expansion) see:
      --    https://github.com/L3MON4D3/LuaSnip?tab=readme-ov-file#keymaps
    },

    appearance = {
      -- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
      -- Adjusts spacing to ensure icons are aligned
      nerd_font_variant = 'mono',
    },

    completion = {
      -- By default, you may press `<c-space>` to show the documentation.
      -- Optionally, set `auto_show = true` to show the documentation after a delay.
      documentation = { auto_show = false, auto_show_delay_ms = 500 },
    },

    sources = {
      default = { 'lsp', 'path', 'snippets' },
    },

    snippets = { preset = 'luasnip' },

    -- Blink.cmp includes an optional, recommended rust fuzzy matcher,
    -- which automatically downloads a prebuilt binary when enabled.
    --
    -- By default, we use the Lua implementation instead, but you may enable
    -- the rust implementation via `'prefer_rust_with_warning'`
    --
    -- See `:help blink-cmp-config-fuzzy` for more information
    fuzzy = { implementation = 'lua' },

    -- Shows a signature help window while you type arguments for a function
    signature = { enabled = true },
  }
end

-- ============================================================
-- SECTION 8: TREESITTER
-- Parser installation, syntax highlighting, folds, indentation
-- ============================================================
do
  -- [[ Configure Treesitter ]]
  --  Used to highlight, edit, and navigate code
  --
  --  See `:help nvim-treesitter-intro`

  -- NOTE: You can also specify a branch or a specific commit
  vim.pack.add {
    { src = gh 'nvim-treesitter/nvim-treesitter', version = 'main' },
    { src = gh 'nvim-treesitter/nvim-treesitter-textobjects' },
  }

  -- Ensure basic parsers are installed
  local parsers = { 'bash', 'c', 'diff', 'html', 'lua', 'luadoc', 'markdown', 'markdown_inline', 'query', 'vim', 'vimdoc' }
  require('nvim-treesitter').install(parsers)

  ---@param buf integer
  ---@param language string
  local function treesitter_try_attach(buf, language)
    -- Check if a parser exists and load it
    if not vim.treesitter.language.add(language) then return end
    -- Enable syntax highlighting and other treesitter features
    vim.treesitter.start(buf, language)

    -- Enable treesitter based folds
    -- For more info on folds see `:help folds`
    vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
    vim.wo.foldmethod = 'expr'
    vim.opt.foldtext = '' -- folded-line label
    -- vim.opt.foldtext = 'v:lua.vim.treesitter.foldtext()' -- folded-line label
    -- Don't start a file fully folded
    vim.wo.foldlevel = 99
    vim.opt.foldcolumn = '0'

    -- Check if treesitter indentation is available for this language, and if so enable it
    -- in case there is no indent query, the indentexpr will fallback to the vim's built in one
    local has_indent_query = vim.treesitter.query.get(language, 'indents') ~= nil

    -- Enable treesitter based indentation
    if has_indent_query then vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
  end

  local available_parsers = require('nvim-treesitter').get_available()
  vim.api.nvim_create_autocmd('FileType', {
    callback = function(args)
      local buf, filetype = args.buf, args.match

      local language = vim.treesitter.language.get_lang(filetype)
      if not language then return end

      local installed_parsers = require('nvim-treesitter').get_installed 'parsers'

      if vim.tbl_contains(installed_parsers, language) then
        -- Enable the parser if it is already installed
        treesitter_try_attach(buf, language)
      elseif vim.tbl_contains(available_parsers, language) then
        -- If a parser is available in `nvim-treesitter`, auto-install it and enable it after the installation is done
        require('nvim-treesitter').install(language):await(function() treesitter_try_attach(buf, language) end)
      else
        -- Try to enable treesitter features in case the parser exists but is not available from `nvim-treesitter`
        treesitter_try_attach(buf, language)
      end
    end,
  })
end

-- ============================================================
-- SECTION 9: OPTIONAL EXAMPLES / NEXT STEPS
-- kickstart.plugins.* examples
-- ============================================================
do
  -- The following comments only work if you have downloaded the kickstart repo, not just copy pasted the
  -- init.lua. If you want these files, they are in the repository, so you can just download them and
  -- place them in the correct locations.

  -- NOTE: Next step on your Neovim journey: Add/Configure additional plugins for Kickstart
  --
  --  Here are some example plugins that I've included in the Kickstart repository.
  --  Uncomment any of the lines below to enable them (you will need to restart nvim).
  --
  -- require 'kickstart.plugins.debug'
  -- require 'kickstart.plugins.indent_line'
  -- require 'kickstart.plugins.lint'
  -- require 'kickstart.plugins.autopairs'
  -- require 'kickstart.plugins.neo-tree'
  -- require 'kickstart.plugins.gitsigns' -- adds gitsigns recommended keymaps

  -- NOTE: You can add your own plugins, configuration, etc from `lua/custom/plugins/*.lua`
  --
  --  Uncomment the following line and add your plugins to `lua/custom/plugins/*.lua` to get going.
  -- require 'custom.plugins'
end

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
