vim.api.nvim_create_autocmd("FileType", {
  desc = "Format on save in projects that use Biome",
  callback = function(event)
    if vim.fs.root(event.buf, { "biome.json", "biome.jsonc" }) then
      vim.b[event.buf].autoformat = true
    end
  end,
})
