local function hook_source()
  vim.g.quickrun_config = {
    ['outputter/buffer/opener'] = '%{winwidth(0) * 2 < winheight(0) * 5 ? "new" : "botright vnew"}',
    ['outputter/error/error'] = 'quickfix',

    html = {
      ['outputter/buffer/opener'] = '',
      ['command'] = 'firefox',
      ['exec'] = '%c %s'
    }
  }
end

return {
  {
    'thinca/vim-quickrun',
    config = hook_source
  }
}
