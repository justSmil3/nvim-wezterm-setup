return {
  "alvan/vim-closetag",
  ft = {
    "html",
    "xml", 
    "xhtml",
    "phtml",
    "jsx",
    "tsx",
    "astro",
  },
  config = function ()
    vim.g.closetag_filenames = "*.html, *.xhtml, *.phtml, *.jsx, *.tsx, *.astro"
  end,
}
