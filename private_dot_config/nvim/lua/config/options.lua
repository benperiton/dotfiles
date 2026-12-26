-- The language helpers in mise.toml, for this Neovim only. They go last on the
-- PATH, so a project's own Node or Biome is used if it has one.
if vim.fn.executable("mise") == 1 then
  local found = vim.system({ "mise", "-C", vim.fn.stdpath("config"), "bin-paths" }, { text = true }):wait()
  if found.code == 0 then
    vim.env.PATH = vim.env.PATH .. ":" .. vim.trim(found.stdout):gsub("\n", ":")
  end
end

-- Format on save only where the project has Biome set up, see autocmds.lua.
-- Space c f formats by hand anywhere.
vim.g.autoformat = false

-- Ordinary line numbers, not counted from the cursor
vim.opt.relativenumber = false
