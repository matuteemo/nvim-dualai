# Contributing

Issues and pull requests are welcome: bug reports, fixes, docs, and ideas for the AI panel.

## Test your change in isolation

Work on a clone run through `NVIM_APPNAME`, so your own config is never touched:

```sh
git clone https://github.com/matuteemo/nvim-dualai.git ~/.config/nvim-dualai-dev
NVIM_APPNAME=nvim-dualai-dev nvim
```

Before opening a PR, start it once from a clean state and check that `:checkhealth lazyvim` and `:messages` show no new errors.

## Style

- Format Lua with [StyLua](https://github.com/JohnnyMorgan/StyLua) using the repo's `stylua.toml`:

  ```sh
  stylua --check lua/
  ```

- All code comments, keymap descriptions and messages are in English.
- Comments explain *why*, not what the code does.
- If you add or change a keymap, update the table in `README.md`.
- Commit `lazy-lock.json` only when your change needs a plugin update, and say why in the PR.

## Planning bigger changes

The `openspec/` directory holds proposals, specs and task lists for larger changes, made with [OpenSpec](https://github.com/Fission-AI/OpenSpec). It is optional: small fixes do not need a proposal. For a bigger change, opening an issue to discuss it first is enough.
