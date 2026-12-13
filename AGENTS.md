# ai-tells-lint

Report-only Python linter for LLM writing tells in markdown prose and code/config comments, packaged with a `treefmt-nix` module.

## rules

- `ai_tells_lint.py` uses only the Python standard library; do not add third-party Python dependencies
- keep `ai-tells-lint` report-only (never auto-edit scanned files)
- exit `0` when clean, `1` on hits, `2` on I/O, unsupported suffix, or invalid config errors
- every rule in `rules.toml` carries a `source` and `examples` checked by unit tests, with word and phrase lists sorted alphabetically

## architecture

Source routing:

- linter implementation: `ai_tells_lint.py`
- built-in rule catalog: `rules.toml`
- unit tests & fixtures: `test_ai_tells_lint.py`, `fixtures/`
- Nix packaging & treefmt module: `flake.nix`, `nix/`
- configuration & rule docs: `docs/reference.md`

## verification

```bash
nix develop -c python3 -m unittest -v test_ai_tells_lint
nix develop -c python3 ai_tells_lint.py fixtures/hits.*
nix fmt
nix build --no-link -L .#checks.x86_64-linux.{formatting,ai-tells-lint,unit,cli,treefmt-module}
```

- `nix fmt` runs `ai-tells-lint` itself across the repo; any prose or comment hit fails `nix fmt` and `checks.<system>.formatting`
- skip `nix flake check` on `x86_64-linux` hosts with `aarch64-linux` `binfmt` enabled (multi-arch `checks`)

## sharp edges

- `fixtures/` and `rules.toml` contain tells on purpose and stay excluded from the repo's own lint pass
- `ai-tells-lint` has no file include/exclude config of its own; treefmt's `includes` and `excludes` control scanned files
