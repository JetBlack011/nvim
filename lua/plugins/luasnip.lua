return {
  "L3MON4D3/LuaSnip",
  config = function()
    local ls = require("luasnip")
    ls.setup({
      enable_autosnippets = true,
      -- ${VISUAL}: select text, press <Tab>, then type the trigger.
      cut_selection_keys = "<Tab>",
      -- Update mirrors (e.g. \end{...}) while typing, not only on InsertLeave.
      update_events = "TextChanged,TextChangedI",
      -- Leave a snippet once the cursor moves out of it, so <Tab> doesn't jump back.
      region_check_events = "InsertEnter",
      delete_check_events = "TextChanged,InsertLeave",
    })

    -- One file per filetype (snippets/<ft>.lua) or a folder (snippets/<ft>/*.lua).
    -- Files are reloaded automatically when you save them.
    require("luasnip.loaders.from_lua").lazy_load({
      paths = { vim.fn.stdpath("config") .. "/snippets" },
    })

    vim.api.nvim_create_user_command("SnipEdit", function()
      require("luasnip.loaders").edit_snippet_files()
    end, { desc = "Edit snippet files for the current filetype" })
  end,
}
