return {
  "chrisgrieser/nvim-spider",
  -- Lua functions, not <cmd>lua strings: multicursor does not replay the latter
  -- at the extra cursors, so only the main cursor would move.
  -- Load right after startup: when a keypress is what loads the plugin, that
  -- first motion moves only the main cursor.
  event = "VeryLazy",
  keys = {
    {
      "w",
      function()
        require("spider").motion("w")
      end,
      mode = { "n", "o", "x" },
      desc = "Spider-w (subword motion)",
    },
    {
      "e",
      function()
        require("spider").motion("e")
      end,
      mode = { "n", "o", "x" },
      desc = "Spider-e (subword motion)",
    },
    {
      "b",
      function()
        require("spider").motion("b")
      end,
      mode = { "n", "o", "x" },
      desc = "Spider-b (subword motion)",
    },
    {
      "ge",
      function()
        require("spider").motion("ge")
      end,
      mode = { "n", "o", "x" },
      desc = "Spider-ge (subword motion)",
    },
  },
}
