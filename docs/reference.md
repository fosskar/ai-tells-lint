# Configuration and rules reference

## Configuration keys

Without `--config PATH`, `ai-tells-lint` reads `.ai-tells-lint.toml` from the working directory or the nearest parent directory that has one. Without a file, all built-in rules run unchanged.

| Key                       | Value                | Description                                                                                                                                                                                             |
| ------------------------- | -------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `select`                  | list of rule ids     | Run only these rules. Default: all rules.                                                                                                                                                               |
| `ignore`                  | list of rule ids     | Do not run these rules.                                                                                                                                                                                 |
| `extend.<id>`             | list of strings      | Add words or phrases to a `words` or `phrases` rule.                                                                                                                                                    |
| `allow.<id>`              | list of strings      | Remove words or phrases from a `words` or `phrases` rule. Matching is case-insensitive, and each entry must be in the rule. Removing all turns it off.                                                  |
| `min-hits.<id>`           | integer              | Report the rule only in paragraphs or comment blocks where it hits at least this often. Overrides the rule's own `min-hits`.                                                                            |
| `per-file-ignores.<glob>` | list of rule ids     | Do not run these rules on files matching the glob. `*` also matches `/`. Paths are matched as given on the command line and relative to the working directory, which is the project root under treefmt. |
| `[[rule]]`                | array of rule tables | Add rules, in the same schema as [`rules.toml`](../rules.toml).                                                                                                                                         |

### Rule table schema

| Key                         | Description                                                                                         |
| --------------------------- | --------------------------------------------------------------------------------------------------- |
| `id`                        | Lowercase words joined by `-`. Must not repeat a built-in id.                                       |
| `message`                   | Printed with each hit.                                                                              |
| `words`, `phrases`, `regex` | Exactly one of the three (lists of words, phrases, or case-insensitive Python regular expressions). |
| `raw`                       | `true` to also match inside code, quotes, and URLs. Default `false`.                                |
| `min-hits`                  | Report only where a paragraph or comment block has at least this many hits. Default `1`.            |
| `examples`, `source`        | Optional. Example sentences and where the rule comes from, for documentation.                       |

Ids in `select`, `ignore`, `extend`, `allow`, `min-hits`, and `per-file-ignores` can reference built-in and added rules. An unknown key or rule id, a wrong type, or an invalid regex exits 2 with a message identifying the key or rule.

## Suppressing a hit

Put a marker in a comment to keep a deliberate use. In markdown, use an HTML comment (markers in prose, inline code, or fenced code have no effect).

| Marker                                   | Effect                                                                            |
| ---------------------------------------- | --------------------------------------------------------------------------------- |
| `ai-tells-lint: allow em-dash`           | Suppress `em-dash` on this line.                                                  |
| `ai-tells-lint: allow-next-line em-dash` | Suppress `em-dash` on the next line.                                              |
| `ai-tells-lint: off`                     | Suppress all rules (or listed rule ids) from this line until `ai-tells-lint: on`. |
| `ai-tells-lint: on`                      | End an `off` region for all rules (or listed rule ids).                           |

Each marker accepts a comma-separated list of rule ids, or none for all rules. A multi-line hit is reported on its first line:

```markdown
Firms leverage debt to fund buybacks. <!-- ai-tells-lint: allow ai-vocabulary -->
```

```python
x = cache_size  # the pivotal value, from the spec  ai-tells-lint: allow ai-vocabulary
```

## Built-in rules

[`rules.toml`](../rules.toml) holds the built-in rules with their word lists, a `source` for each, and an example checked by unit tests.

| Rule                     | Flags                                                                                               |
| ------------------------ | --------------------------------------------------------------------------------------------------- |
| `em-dash`                | The em dash character.                                                                              |
| `ai-vocabulary`          | Single words that LLMs overuse.                                                                     |
| `delve`                  | `delve into` and its forms.                                                                         |
| `copula-dodge`           | `serves as a` and similar phrases in place of `is`.                                                 |
| `puffery`                | Promotional phrases that inflate significance, such as `nestled in`.                                |
| `plays-a-role`           | `plays a crucial role` and its variants.                                                            |
| `didactic-hedge`         | `it is important to note` and similar lead-ins.                                                     |
| `vague-attribution`      | Claims attributed to unnamed experts or studies.                                                    |
| `challenges-boilerplate` | Closing sentences about remaining challenges and an uncertain future.                               |
| `chatbot-phrase`         | Chat replies left in the text: greetings, offers to help, knowledge cutoff disclaimers.             |
| `chatbot-opener`         | `Certainly!`, `Absolutely!`, or `Of course!` opening a sentence.                                    |
| `negative-parallelism`   | `not just X, but Y` and `it is not X, it is Y`.                                                     |
| `performative-honesty`   | `to be honest`, `let me be clear`, and similar.                                                     |
| `staged-reveal`          | Lead-ins that announce a point before making it.                                                    |
| `negation-chain`         | Stacked `no X, no Y, no Z` negation lists.                                                          |
| `participle-tail`        | A trailing `, highlighting its ...` clause that adds commentary.                                    |
| `signposting`            | Explainer phrases that announce the structure of the text.                                          |
| `signposting-emphatic`   | `Full stop.` as a closer and `At the end of the day` opening a sentence.                            |
| `therapy-voice`          | Counselling phrases such as `sit with that`.                                                        |
| `stilted-wording`        | Formal or literary wording where an everyday phrase exists, such as `tire of`.                      |
| `markup-artefact`        | Chatbot citation markup, `utm_source` tracking parameters, and AI attribution lines, also in links. |
