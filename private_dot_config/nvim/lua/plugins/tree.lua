-- The file tree, open from the start in a project. Space e hides or shows it.
local function wanted()
  local file = vim.fn.argv(0)
  if vim.fn.argc() == 0 or vim.fn.isdirectory(file) == 1 then
    return true
  end
  -- Not for commit messages, nor a lone file outside any project
  local path = vim.fn.fnamemodify(file, ":p")
  return not path:find("/%.git/") and not path:find("/%.jj/") and vim.fs.root(path, { ".git", ".jj" }) ~= nil
end

return {
  "nvim-neo-tree/neo-tree.nvim",
  init = function()
    vim.api.nvim_create_autocmd("VimEnter", {
      callback = function()
        if vim.o.columns >= 100 and wanted() then
          vim.schedule(function()
            vim.cmd("Neotree show")
          end)
        end
      end,
    })
  end,
  opts = {
    close_if_last_window = true,
    filesystem = {
      filtered_items = { hide_dotfiles = false, hide_gitignored = true, never_show = { ".git", ".jj" } },
    },
    window = { width = 32 },
  },
}
