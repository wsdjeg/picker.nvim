# picker.nvim

`picker.nvim` is a lightweight, high-performance fuzzy finder for Neovim,
built around a simple and extensible design.
It provides a fast fzy-based matcher, flexible UI layouts,
and an easy-to-write source API that lets you create custom pickers with minimal code.
Whether you need file search, LSP symbols, diagnostics, or fully custom workflows,
`picker.nvim` offers a clean and composable approach without the overhead of larger frameworks.

[![Run Tests](https://github.com/wsdjeg/picker.nvim/actions/workflows/test.yml/badge.svg)](https://github.com/wsdjeg/picker.nvim/actions/workflows/test.yml)
[![GitHub License](https://img.shields.io/github/license/wsdjeg/picker.nvim)](LICENSE)
[![GitHub Issues or Pull Requests](https://img.shields.io/github/issues/wsdjeg/picker.nvim)](https://github.com/wsdjeg/picker.nvim/issues)
[![GitHub commit activity](https://img.shields.io/github/commit-activity/m/wsdjeg/picker.nvim)](https://github.com/wsdjeg/picker.nvim/commits/master/)
[![GitHub Release](https://img.shields.io/github/v/release/wsdjeg/picker.nvim)](https://github.com/wsdjeg/picker.nvim/releases)
[![luarocks](https://img.shields.io/luarocks/v/wsdjeg/picker.nvim)](https://luarocks.org/modules/wsdjeg/picker.nvim)

![picker-neovim](https://wsdjeg.net/images/picker-neovim.png)

<!-- vim-markdown-toc GFM -->

- [✨ Features](#-features)
- [📦 Installation](#-installation)
- [🔧 Configuration](#-configuration)
- [⚙️ Basic Usage](#-basic-usage)
    - [Picker Command](#picker-command)
    - [Key bindings](#key-bindings)
    - [Lua API](#lua-api)
- [📚 Builtin sources](#-builtin-sources)
    - [files](#files)
    - [cmd_history](#cmd_history)
    - [search_history](#search_history)
    - [picker_config](#picker_config)
    - [highlights](#highlights)
    - [async_files](#async_files)
    - [colorscheme](#colorscheme)
    - [buftags](#buftags)
    - [buffers](#buffers)
    - [lines](#lines)
    - [help_tags](#help_tags)
    - [qflist](#qflist)
    - [loclist](#loclist)
    - [registers](#registers)
    - [tags](#tags)
    - [jumps](#jumps)
    - [marks](#marks)
    - [lsp_document_symbols](#lsp_document_symbols)
    - [lsp_workspace_symbols](#lsp_workspace_symbols)
    - [lsp_references](#lsp_references)
    - [lsp_definitions](#lsp_definitions)
    - [lsp_implementations](#lsp_implementations)
    - [lsp_type_definitions](#lsp_type_definitions)
    - [lsp_declarations](#lsp_declarations)
    - [emoji](#emoji)
    - [key-mappings](#key-mappings)
- [🔌 Third party sources](#-third-party-sources)
- [🧩 Custom source](#-custom-source)
- [🎯 Custom matcher](#-custom-matcher)
- [🪟 Custom layout](#-custom-layout)
- [🧪 Testing](#-testing)
- [❓ FAQ](#-faq)
- [📣 Self-Promotion](#-self-promotion)
- [💬 Feedback](#-feedback)
- [🙏 Credits](#-credits)
- [📄 License](#-license)

<!-- vim-markdown-toc -->

## ✨ Features

- High-performance fuzzy matching powered by the fzy algorithm with optional FFI acceleration
- Pluggable matcher system — switch between `fzy`, `matchfuzzy`, `levenshtein`, or your own
- Simple yet extensible source API
- Flexible UI layouts (floating window, preview panel)
- 26 built-in picker sources covering files, buffers, LSP, quickfix and more
- Asynchronous filtering with Lua coroutines, so typing never blocks the UI
- Growing ecosystem of third-party extensions
- Fully configurable actions & key mappings
- Live preview and asynchronous loading support

## 📦 Installation

picker.nvim works with all major Neovim plugin managers.
Neovim 0.11+ is recommended for best compatibility.

- **Using [nvim-plug](https://github.com/wsdjeg/nvim-plug)**

  ```lua
  require('plug').add({
    {
      'wsdjeg/picker.nvim',
    },
  })
  ```

- **Using [lazy.nvim](https://github.com/folke/lazy.nvim)**

  ```lua
  {
    "wsdjeg/picker.nvim",
    event = "VeryLazy",
    config = function()
      require("picker").setup()
    end,
  }
  ```

- **Using [packer.nvim](https://github.com/wbthomason/packer.nvim)**

  ```lua
  use({
    'wsdjeg/picker.nvim',
    config = function()
      require('picker').setup()
    end,
  })
  ```

- **Using [luarocks](https://luarocks.org/)**

  ```
  luarocks install picker.nvim
  ```

## 🔧 Configuration

This example shows a basic setup for picker.nvim.
It customizes how items are matched, how the picker window looks
and where it appears, and how you move around and open items.
The goal is to keep the picker simple, fast, and comfortable to
use while staying out of your way.

```lua
require('plug').add({
  {
    'wsdjeg/picker.nvim',
    config = function()
      require('picker').setup({
        filter = {
          ignorecase = false, -- ignorecase (boolean): defaults to false
          matcher = 'fzy', -- 'fzy', 'matchfuzzy' or 'levenshtein', or a matcher module
        },
        window = {
          layout = 'default', -- layout name, see |picker-custom-layout|
          width = 0.8, -- set picker screen width, default is 0.8 * vim.o.columns
          height = 0.8, -- default is 0.8 * vim.o.lines
          col = 0.1,
          row = 0.1,
          border = 'rounded', -- border style of picker windows
          current_icon = '>', -- sign text marking the current item
          current_icon_hl = 'CursorLine',
          enable_preview = false,
          preview_timeout = 500, -- preview debounce in milliseconds
          show_score = false, -- display/hide match score at the end of each item.
        },
        highlight = {
          matched = 'Tag',
          score = 'Comment',
        },
        prompt = {
          position = 'bottom', -- set prompt position, bottom or top
          icon = '>',
          icon_hl = 'Error',
          insert_timeout = 100, -- debounce before filtering, in milliseconds
          title = true, -- display/hide source name
        },
        mappings = {
          close = '<Esc>',
          next_item = '<Tab>',
          previous_item = '<S-Tab>',
          open_item = '<Enter>',
          toggle_preview = '<C-p>',
        },
      })
    end,
  },
})
```

## ⚙️ Basic Usage

### Picker Command

1. fuzzy finder picker source.

run `:Picker` command without source name, the built-in `sources` source
lists every available picker source found in `lua/picker/sources/`.

```
:Picker
```

2. open picker source.

run `:Picker` command with a name of source.

```
:Picker <name>
```

3. specific default input

with `--input` option, users also can specific default input text.

```
:Picker files --input=foo
```

or use `<cword>` for word under cursor.

```
:Picker help_tags --input=<cword>
```

`<Tab>` completes source names, and `--input=` when the argument starts with
`-`.

### Key bindings

In picker prompt window, the these mappings are defined by default.

| key binding | description                                  |
| ----------- | -------------------------------------------- |
| `Tab`       | next item                                    |
| `S-Tab`     | previous item                                |
| `Enter`     | default action                               |
| `Esc`       | close picker                                 |
| `C-p`       | toggle preview window                        |

`<C-c>`, `<C-j>` and `<F1>`-`<F12>` are mapped to `<Nop>` in the prompt
buffer, and the prompt buffer uses the `picker-prompt` filetype, so other
plugins (completion, for example) can opt out of that buffer.

### Lua API

| function                                              | description                                                     |
| ----------------------------------------------------- | --------------------------------------------------------------- |
| `require('picker').open(argv, opt)`                    | open source `argv[1]`, or the source list when `argv` is empty   |
| `require('picker').setup(opt)`                         | merge `opt` into the defaults                                   |
| `require('picker.config').get()`                       | return the merged config                                        |
| `require('picker.windows').open(source, opt)`          | open an inline source table                                     |
| `require('picker.windows').handle_prompt_changed()`    | re-filter with current prompt text and redraw                   |

`opt` accepts:

| field   | type    | description                                                     |
| ------- | ------- | --------------------------------------------------------------- |
| `input` | string? | initial prompt text                                             |
| `buf`   | integer?| buffer handed to `source.set(opt)`, e.g. for `lines` or LSP sources |

## 📚 Builtin sources

| source                | description                             |
| --------------------- | --------------------------------------- |
| async_files           | async files (requires job.nvim)         |
| buffers               | listed buffers                          |
| buftags               | ctags outline for current buffer        |
| cmd_history           | results from `:history :`               |
| colorscheme           | all colorschemes                        |
| emoji                 | emoji entries                           |
| files                 | files in current dir                    |
| help_tags             | neovim help tags source                 |
| highlights            | highlight group source                  |
| jumps                 | jump list                               |
| key-mappings          | key mappings                            |
| lines                 | lines in current buffer                 |
| loclist               | location list source                    |
| lsp_declarations      | lsp declarations                        |
| lsp_definitions       | lsp definitions                         |
| lsp_document_symbols  | document symbols result from lsp client |
| lsp_implementations   | lsp implementations                     |
| lsp_references        | lsp references                          |
| lsp_type_definitions  | lsp type definitions                    |
| lsp_workspace_symbols | workspace symbols                       |
| marks                 | marks list                              |
| picker_config         | picker config source                    |
| qflist                | quickfix source                         |
| registers             | registers context                       |
| search_history        | results from `:history /`               |
| tags                  | tags list                               |

### files

The default command for listing files is:

```lua
{ 'rg', '--files', '--hidden', '--ignore', '--text', '--glob', '!.git/' }
```

this can be changed via:

```lua
require('picker.sources.files').set({ cmd = { 'rg', '--files' } })
```

`set()` also loads `nvim-web-devicons` when it is available.

| key binding | description                        |
| ----------- | ---------------------------------- |
| `<Enter>`   | open select file                   |
| `<C-v>`     | open select file in vertical split |
| `<C-t>`     | open select file in new tabpage    |
| `<C-h>`     | toggle hidden files (redraw list)  |

### cmd_history

filter results from `:history cmd`.

| key binding | description                   |
| ----------- | ----------------------------- |
| `<Enter>`   | execute select command        |
| `<C-d>`     | delete select command history |

### search_history

filter results from `:history search`.

| key binding | description           |
| ----------- | --------------------- |
| `<Enter>`   | search select pattern |
| `<C-d>`     | delete select history |

### picker_config

filter and setup picker.nvim without changing configuration file.

| items               | description                          |
| ------------------- | ------------------------------------ |
| prompt-top          | change the prompt position to top    |
| prompt-bottom       | change the prompt position to bottom |
| show-score          | display matched score                |
| hide-score          | hide matched score                   |
| ignorecase          | change filter ignorecase to true     |
| noignorecase        | change filter ignorecase to false    |
| matcher-fzy         | use fzy matcher                      |
| matcher-matchfuzzy  | use built-in matchfuzzy matcher      |
| matcher-levenshtein | use levenshtein matcher              |
| layout-\*           | change window layout                 |

picker_config source will list all available [custom layouts](#-custom-layout).

| key binding | description                |
| ----------- | -------------------------- |
| `<Enter>`   | set selected picker config |

### highlights

filter results from `:highlight`

| key binding | description                        |
| ----------- | ---------------------------------- |
| `<Enter>`   | yank selected highlight group name |

### async_files

same as `files` source, but require [job.nvim](https://github.com/wsdjeg/job.nvim).
When job.nvim is missing, `enabled()` returns `false` and the picker is not
opened.

| key binding | description                        |
| ----------- | ---------------------------------- |
| `<Enter>`   | open select file                   |
| `<C-v>`     | open select file in vertical split |
| `<C-t>`     | open select file in new tabpage    |
| `<C-h>`     | toggle hidden files (redraw list)  |

### colorscheme

filter colorschemes.

| key binding | description                    |
| ----------- | ------------------------------ |
| `<Enter>`   | change to selected colorscheme |

### buftags

filter ctags outline, require `ctags` command.

| key binding | description        |
| ----------- | ------------------ |
| `<Enter>`   | jump to select tag |

### buffers

file results from `nvim_list_bufs()`

| key binding | description                          |
| ----------- | ------------------------------------ |
| `<Enter>`   | switch to select buffer               |
| `<C-v>`     | open select buffer in vertical split  |
| `<C-t>`     | open select buffer in new tabpage     |

### lines

| key binding | description           |
| ----------- | --------------------- |
| `<Enter>`   | jump to selected line |

### help_tags

| key binding | description            |
| ----------- | ---------------------- |
| `<Enter>`   | jump selected help tag |

### qflist

| key binding | description                      |
| ----------- | -------------------------------- |
| `<Enter>`   | jump selected quickfix list item |

### loclist

| key binding | description                |
| ----------- | -------------------------- |
| `<Enter>`   | jump selected loclist item |

### registers

| key binding | description            |
| ----------- | ---------------------- |
| `<Enter>`   | paste selected context |

### tags

| key binding | description          |
| ----------- | -------------------- |
| `<Enter>`   | jump to selected tag |

### jumps

| key binding | description            |
| ----------- | ---------------------- |
| `<Enter>`   | jump selected position |

### marks

| key binding | description            |
| ----------- | ---------------------- |
| `<Enter>`   | jump selected position |

### lsp_document_symbols

| key binding | description          |
| ----------- | -------------------- |
| `<Enter>`   | jump selected symbol |

### lsp_workspace_symbols

| key binding | description          |
| ----------- | -------------------- |
| `<Enter>`   | jump selected symbol |

### lsp_references

| key binding | description             |
| ----------- | ----------------------- |
| `<Enter>`   | jump selected reference |

### lsp_definitions

| key binding | description                 |
| ----------- | --------------------------- |
| `<Enter>`   | jump to selected definition |

### lsp_implementations

| key binding | description               |
| ----------- | ------------------------- |
| `<Enter>`   | jump to selected location |

### lsp_type_definitions

| key binding | description                      |
| ----------- | -------------------------------- |
| `<Enter>`   | jump to selected type definition |

### lsp_declarations

| key binding | description                           |
| ----------- | ------------------------------------- |
| `<Enter>`   | jump to selected declaration location |

### emoji

filter emoji entries from [muan/unicode-emoji-json](https://github.com/muan/unicode-emoji-json).

This source will try to use job.nvim to download emoji json data, if job.nvim is not installed, `vim.fn.system()` will be used.
The json file is cached in `stdpath('cache') .. '/picker.nvim/data-by-emoji.json'`.

| key binding | description           |
| ----------- | --------------------- |
| `<Enter>`   | insert selected emoji |

### key-mappings

| key binding | description                  |
| ----------- | ---------------------------- |
| `<Enter>`   | trigger selected key mapping |

## 🔌 Third party sources

| source            | description                                                                                     |
| ----------------- | ----------------------------------------------------------------------------------------------- |
| mru               | most recent used files, need [mru.nvim](https://github.com/wsdjeg/mru.nvim)                     |
| project           | project history, need [rooter.nvim](https://github.com/wsdjeg/rooter.nvim)                      |
| bookmarks         | all bookmarks, need [bookmarks.nvim](https://github.com/wsdjeg/bookmarks.nvim)                  |
| zettelkasten      | zettelkasten notes source from [zettelkasten.nvim](https://github.com/wsdjeg/zettelkasten.nvim) |
| zettelkasten_tags | zettelkasten tags source from [zettelkasten.nvim](https://github.com/wsdjeg/zettelkasten.nvim)  |
| git-branch        | git branch source from [git.nvim](https://github.com/wsdjeg/git.nvim)                           |
| music-player      | music-player source form [music-player.nvim](https://github.com/wsdjeg/music-player.nvim)       |
| plug              | plugins source for [nvim-plug](https://github.com/wsdjeg/nvim-plug)                             |
| chat              | AI chat sessions [chat.nvim](https://github.com/wsdjeg/chat.nvim)                               |
| chat_model        | available models of current provider in chat.nvim                                               |
| chat_provider     | available providers in chat.nvim                                                                |

## 🧩 Custom source

a source main module should be `picker.sources.<name>`,
that means you can create a custom source in `lua/picker/sources/` directory in your plugin.

### PickerItem

| field       | type                                                        | description                                       |
| ----------- | ----------------------------------------------------------- | ------------------------------------------------- |
| `str`       | string                                                      | required, the line rendered in the picker list     |
| `value`     | any                                                         | passed to actions and `default_action`             |
| `bufnr`     | integer?                                                    | convenience field for buffer based sources         |
| `highlight` | `{ [1]: integer, [2]: integer, [3]: string }[]`?             | static highlight ranges, see below                 |

`highlight` entries are `{ start_col, end_col, hl_group }`, consumed directly
by `nvim_buf_set_extmark`: `start_col` is a 0-indexed start, `end_col` is an
exclusive end. Do not convert them.

### PickerSource

```lua
--- @class PickerSource
--- @field name? string Displayed as prompt title when `prompt.title` is true
--- @field get function Return a list of PickerItem
--- @field default_action function Called when the selected item is opened
--- @field set? function Change source options at runtime, receives the `opt`
---                          table passed to `open()`
--- @field preview_win? boolean Whether the source uses the preview window
--- @field preview? function Preview the item under cursor
--- @field actions? table|function Action map { key = fun(entry) }, or a function
---                                 returning one. The picker window is closed
---                                 before the action runs.
--- @field redraw_actions? table|function Action map { key = fun(entry) }, or a
---                                 function returning one. The picker window stays
---                                 open and the list is redrawn after the action.
--- @field enabled? function Return false when the source can not be used
--- @field cleanup? function Called when the picker is closed by the close
---                          mapping, before the windows are torn down
--- @field state? table Filter state
--- @field filter_items table Managed by filter.lua, do not set manually
```

`enabled()` returning `false` makes `:Picker <name>` bail out without opening
a window, which is how optional dependencies such as job.nvim are guarded.

To create picker source in script without using `lua/picker/` directory:

```lua
local custom_source = {
  get = function()
    return vim.tbl_map(function(t)
      return {
        value = t,
        str = t,
      }
    end, vim.split(vim.o.runtimepath, ','))
  end,
  default_action = function(entry)
    vim.print(entry)
  end,
}

require('picker.windows').open(custom_source, {})
```

Any `lua/picker/sources/<name>.lua` file placed in your own plugin's runtime
path is picked up automatically by `:Picker` and its command-line completion.

## 🎯 Custom matcher

picker.nvim uses a pluggable matcher system. Three built-in matchers are
provided:

| Matcher       | Description                                                    |
| ------------- | -------------------------------------------------------------- |
| `fzy`         | Fzy algorithm with automatic FFI acceleration (default)        |
| `matchfuzzy`  | Delegates to Neovim's built-in `vim.fn.matchfuzzypos`          |
| `levenshtein` | Levenshtein edit distance scoring                              |

Switch matchers via config:

```lua
require('picker').setup({
  filter = {
    matcher = 'levenshtein', -- or 'fzy', 'matchfuzzy'
  },
})
```

You can also pass a custom matcher module directly (instead of a string name):

```lua
local my_matcher = require('picker.matchers.fzy')
require('picker').setup({
  filter = {
    matcher = my_matcher,
  },
})
```

An unknown matcher name falls back to `fzy`.

### Creating a custom matcher

A matcher is a Lua module that implements the `PickerMatcher` interface.
At minimum, it must provide `positions()` and `get_implementation_name()`.
The shared `has_match` pre-filter is available from the base module.

```lua
-- lua/picker/matchers/my_matcher.lua
local base = require('picker.matchers')

local M = {}

-- Use the shared pre-filter (or implement your own)
M.has_match = base.has_match

--- Return match positions and score.
---@param needle string Search query
---@param haystack string Candidate string
---@param case_sensitive? boolean
---@return table<integer, integer> positions 1-indexed positions in haystack
---@return number score Higher is better
function M.positions(needle, haystack, case_sensitive)
  -- Your matching logic here
  -- Return matched positions and a score
  return { 1, 2, 3 }, 1.0
end

--- Return the active implementation name.
---@return string
function M.get_implementation_name()
  return 'my_matcher'
end

return M
```

Then use it by name (if placed in `lua/picker/matchers/`) or pass the
module directly:

```lua
require('picker').setup({
  filter = {
    matcher = 'my_matcher', -- loads from lua/picker/matchers/my_matcher.lua
  },
})
```

Optional members: `has_match`, `score`, `filter`, plus the score helpers
`get_score_min`, `get_score_max`, `get_max_length`, `get_score_floor` and
`get_score_ceiling`.

### FFI acceleration

The `fzy` matcher automatically detects LuaJIT FFI availability at load
time and uses accelerated C-level array operations when available. No
configuration is needed - this is fully automatic.

Check the active implementation at runtime:

```lua
local fzy = require('picker.matchers.fzy')
print(fzy.get_implementation_name()) -- "ffi" or "lua"
```

## 🪟 Custom layout

picker.nvim use `default` layout by default. a layout should provide following public functions:

```lua
local M = {}

---@class PickerLayout
---@field prompt_buf integer
---@field prompt_win integer
---@field list_buf integer
---@field list_win integer
---@field preview_buf integer
---@field preview_win integer

---@param source PickerSource
---@param config PickerConfig
---@return PickerLayout
function M.render_windows(source, config) end

return M
```

Place the module in `lua/picker/layout/<name>.lua` and select it with
`window.layout`:

```lua
require('picker').setup({
  window = {
    layout = 'my_layout',
  },
})
```

An unknown layout name is reported through a notification instead of raising
a Lua error.

The `picker_config` source lists every layout found in `lua/picker/layout/`,
so you can switch layouts at runtime without editing your config.

## 🧪 Testing

Tests use the [luaunit](https://github.com/bluebird75/luaunit) framework and
run in headless Neovim.

```bash
# Run the whole test suite
make test

# Run only matching test files
make test PATTERN=fzy
make test PATTERN=config
make test PATTERN=test/config_spec.lua
```

The Makefile target downloads luaunit into `test/.deps/` on first run
(`make install-deps`), then executes `test/run.lua`.

Equivalent manual invocation:

```bash
nvim --headless -u test/minimal_init.lua \
  -c "lua dofile('test/run.lua')" \
  -c "qa!"
```

Writing a new test file (`test/<module>_spec.lua`):

```lua
local lu = require('luaunit')

TestExample = {}

function TestExample:test_something()
  lu.assertEquals(1 + 1, 2)
end

return TestExample
```

Test tables must be global: `test/run.lua` uses `dofile()` and lets luaunit
discover `Test*` tables, so a `local TestExample = {}` is silently skipped.

Tests are executed automatically on every push to `master` and on pull
requests via GitHub Actions.

Clean up test artifacts with `make clean`.

## ❓ FAQ

1. how to disable nvim-cmp in picker.nvim buffer?

```lua
require('cmp').setup({
  enabled = function()
    if vim.bo.filetype == 'picker-prompt' then
      return false
    end
    return true
  end,
})
```

2. how to use picker.nvim as `vim.ui.select`?

```lua
vim.ui.select = function(items, opt, callback)
  local source = {}
  opt = opt or {}
  if opt.prompt then
    source.name = opt.prompt
  else
    source.name = 'Select one of:'
  end

  source.get = function()
    local entrys = {}
    for idx, item in ipairs(items) do
      local entry = {
        value = item,
        idx = idx, -- this also can be nil
      }

      if opt.format_item then
        entry.str = opt.format_item(item)
      else
        entry.str = item
      end
      table.insert(entrys, entry)
    end
    return entrys
  end

  source.default_action = function(entry)
    if callback then
      callback(entry.value, entry.idx)
    end
  end

  require('picker.windows').open(source, {
    buf = vim.api.nvim_get_current_buf(),
  })
end
```

## 📣 Self-Promotion

Like this plugin? Star the repository on
GitHub.

Love this plugin? Follow [me](https://wsdjeg.net/) on
[GitHub](https://github.com/wsdjeg) or [Twitter](https://x.com/EricWongDEV).

## 💬 Feedback

If you encounter any bugs or have suggestions, please file an issue in the [issue tracker](https://github.com/wsdjeg/picker.nvim/issues)

## 🙏 Credits

- [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim)
- [denite.nvim](https://github.com/Shougo/denite.nvim)

## 📄 License

Licensed under GPL-3.0.

