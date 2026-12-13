# ai-tells-lint

A report-only Python (stdlib-only) linter for LLM writing tells in markdown prose and code/config comments. It prints each overused pattern (em dashes, inflated vocabulary, chatbot pleasantries, citation artefacts) without modifying files, and integrates as a `treefmt-nix` formatter so `nix fmt` and flake checks fail while a tell remains.

> [!NOTE]
> `ai-tells-lint` is not meant to hide AI-assisted writing (disclose that where it matters, such as with an `Assisted-by:` commit trailer). It flags stock LLM phrasing so readers do not have to wade through slop.

## Usage

```console
$ ai-tells-lint fixtures/hits.sh
fixtures/hits.sh:2:15: copula-dodge: inflated copula; write "is" or "are": serves as the
fixtures/hits.sh:3:13: ai-vocabulary: word overused by LLMs; use a plainer or more specific word: pivotal
fixtures/hits.sh:3:26: em-dash: em dash; use a comma, colon, parentheses or a new sentence: —
```

Each hit prints `path:line:col: rule-id: message: match`. Exit status is `0` when clean, `1` on hits, and `2` on I/O, unsupported suffix, or invalid config errors.

Supported file suffixes: `.md`/`.markdown` (prose only), `.nix`, `.sh`/`.bash`/`.zsh`, `.py` (comments only, skipping docstrings), `.go`, and `.rs` (comments only, skipping strings and raw literals).

### With `treefmt-nix`

Import `inputs.ai-tells-lint.treefmtModules.default` in `flake-parts` or `treefmt-nix.lib.evalModule`:

```nix
{
  inputs.ai-tells-lint.url = "github:fosskar/ai-tells-lint";

  perSystem.treefmt = {
    imports = [ inputs.ai-tells-lint.treefmtModules.default ];

    programs.ai-tells-lint = {
      enable = true;
      excludes = [ "vendor/*" ];
      settings = {
        ignore = [ "em-dash" ];
        allow.ai-vocabulary = [ "leverage" ];
      };
    };
  };
}
```

Options: `enable`, `package`, `includes`, `excludes` (precedence over `includes`), and `settings` (passed via `--config`; when empty, `.ai-tells-lint.toml` is read).

## Configuration

Without `--config PATH`, `ai-tells-lint` reads `.ai-tells-lint.toml` from the working directory or nearest parent directory:

```toml
select = ["em-dash", "ai-vocabulary", "ticket-id"]
ignore = ["em-dash"]

[extend]
ai-vocabulary = ["synergy"]

[allow]
ai-vocabulary = ["leverage", "genuinely"]

[min-hits]
ai-vocabulary = 3

[per-file-ignores]
"docs/finance/*" = ["ai-vocabulary"]
```

Suppress a deliberate use inline with `ai-tells-lint: allow <rule>` in a comment (HTML comment in markdown). See [docs/reference.md](docs/reference.md) for the full configuration schema, suppression markers, and all 21 built-in rules in [`rules.toml`](rules.toml).

## Development

```bash
nix develop
python3 -m unittest -v test_ai_tells_lint
python3 ai_tells_lint.py fixtures/hits.*
nix fmt
nix flake check
```

`fixtures/` and `rules.toml` contain tells on purpose and are excluded from the repo's own lint.

## Credits

Rule patterns draw from [Wikipedia: Signs of AI writing](https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing), Simon Willison's [LLM cliché highlighter](https://tools.simonwillison.net/llm-cliche-highlighter), [vale-ai-tells](https://github.com/tbhb/vale-ai-tells), [vale-llm-slop](https://github.com/Syntaf/vale-llm-slop), Farid Zakaria's [Hiding my AI slop from my Nix friends](https://fzakaria.com/2026/09/28/hiding-my-ai-slop-from-my-nix-friends), and [tyre's HN comment](https://news.ycombinator.com/item?id=49413456). Each rule's `source` field in [`rules.toml`](rules.toml) cites its origin.

## License

[MIT](LICENSE)
