# Agent instructions

Writers use `vale-ai-tells` to edit technical prose. Reviewers use its YAML rules to find words, sentence structures and rhetorical patterns common in machine writing. A match calls for a reading of the text. The README gives the current rule count.

Read the instructions for your tools and any memory files your agent loads. If Vale catches a cliché in your own draft, you can have a little fun at your own expense.

## Repository map

- `styles/ai-tells/` contains the core prose rules. `styles/ai-tells-commits/` contains the commit rules.
- `styles/ai-tells-experimental/` contains optional structural rules and document measures. `EXPERIMENTAL.md` describes them.
- `styles/config/` contains Tengo scripts, the agent output template, the rule message view, and vocabularies.
- `.vale.ini` selects Vale, Google, proselint, write-good, and the core and experimental pack styles for Markdown. Commit buffers use the core and commit styles. `.vale-messages.ini` checks the wording of rule messages.
- `test-document.md` contains positive examples. `test-false-positives.md` contains clean prose. `test-commit-messages.md` contains commit examples. `.vale-test.ini` selects their styles. `.vale-test-mdx.ini` raises selected warnings to errors for the clean `test-mdx.md` fixture.
- `tools/` contains the corpus builder and the two draft scripts. The public plugin stores its skills in `plugins/ai-tells/skills/`. The project also uses prose repair skills from repotools under `.claude/skills/`.
- `.github/workflows/` contains CI, security checks, release tasks, and Renovate. `.pre-commit-config.yaml` selects the hooks.
- `mise.toml` pins project tools and selects project and shared tasks. `mise.lock` records versions, URLs, and digests.
- `vendir.yml` specifies the repotools source, tag, and destination directories. `vendir.lock.yml` records the source commit for each directory. `vendir` supplies the tool pins in `.config/mise/conf.d/` and the tasks in `.repotools/tasks/`.
- `README.md` lists the rules. `CHANGELOG.md` records releases. `TODO.md` tracks open work.

The Claude Code marketplace manifest is `.claude-plugin/marketplace.json`. The Codex marketplace manifest is `.agents/plugins/marketplace.json`. Both list the plugin under `plugins/ai-tells/`.

## Commands

To install the writing skills, use the commands for your agent.

The local Claude Code installation succeeded. The `claude plugin validate` command lists the skills with the `ai-tells:` prefix. Codex installation is untested.

| Agent | Add the marketplace | Install the plugin |
| --- | --- | --- |
| Claude Code | `claude plugin marketplace add N4M3Z/vale-ai-tells` | `claude plugin install ai-tells@vale-ai-tells` |
| Codex | `codex plugin marketplace add N4M3Z/vale-ai-tells` | `codex plugin add ai-tells@vale-ai-tells` |

On a fresh clone, run `mise run bootstrap`. It runs `vendir sync`, then `mise install`, then `vale sync`, then the hook installer. A fresh clone includes the vendored files. Without the task templates, mise cannot load tasks that extend them. Use `mise install` and `vendir sync` to recover missing tools and files.

Before you run the tests, set `VALE_AI_TELLS_BASE_STYLES` to the pre-change `styles/` directory. See the [baseline instructions in the README](README.md#working-on-this-repository). The tests also accept `../base/styles`.

Run these commands from the repository root.

```sh
vale --config=.vale-test.ini --output=ai-tells-agent.tmpl test-document.md
mise run test
mise run lint
mise run repotools:lint-workflows
mise run check-all
```

Expect alerts from the positive fixture. The fixture guard checks expected alerts and commit subjects. It also checks the clean fixtures. For an individual check, use `mise run` with a task name from the `lint` sequence.

Tasks with the `repotools:` prefix come from the vendored payload. The project's own tasks are in `mise.toml`. APM manages the hooks in `.claude/`. After changing `apm.yml` or the APM hook declarations, run `mise run apm-sync`. The pre-commit hook runs `mise run lint-apm` to check for drift.

| Task | Check |
| --- | --- |
| `repotools:check-vendored` | Vendored files match the Git index |
| `repotools:check-pins` | All repotools pins select one release |
| `repotools:lint-yaml` | YAML with ryl |
| `repotools:lint-markdown` | Markdown with rumdl |
| `repotools:lint-config` | JSON and other supported configuration with Biome |
| `repotools:lint-spelling` | Spelling with cspell |
| `lint-prose` | Documentation with Vale |
| `lint-messages` | Each rule's diagnostic with Vale |
| `repotools:lint-toml` | TOML with tombi |
| `repotools:lint-mise` | mise formatting with `mise fmt --check` |
| `lint-editorconfig` | Files against EditorConfig |

Workflow CI runs `actionlint` separately. Use `check-all` to run lint and tests before the full-history `gitleaks` scan.

Run `mise run repotools:prek` for staged files. To check all files, run `mise run repotools:prek-all`. The command `mise run build-package` builds the three release archives locally. For an authorized release, `mise run release vX.Y.Z` tags and pushes the version. After the release workflow finishes, the task updates the notes.

## Change a rule

1. Measure the proposed pattern on human technical prose before adding it. Run `mise run corpus-build` once per machine. The default cache is `~/.cache/vale-ai-tells/corpus`. The header of `tools/corpus-build.sh` lists the sources and cutoff date. The `fetch` calls pin the commits for the published sources.
2. Run `mise run corpus-grep 'valve[a-z]* pressure'` with your own PCRE pattern. It counts matching paragraphs by corpus and prints samples. Go and Python standard libraries supply reference prose. For a clause, quote examples from PEPs, Go proposals, the Go blog, Rust RFCs, or Pro Git. These contain explanations and arguments. Confirm the final counts with Vale on the corpus. Its regular expression engine differs from the one used for the search.
3. Keep a pattern with tens of matches of the intended kind and document the cost. Hundreds of matches mean the pattern is ordinary English. Record the count and one or two examples in the rule comment. Record the patterns the measurements ruled out.
4. Choose the extension for the match. Core rules use `existence` and `sequence`. The density rule uses `occurrence`. The house compound rule uses `substitution`. Experimental rules also use Tengo through `script`, plus `metric`, `capitalization` and `substitution`. Supply the fields the extension reads, such as `tokens` or `swap`.
5. Set `level: error` when the construction is a tell in each reading. Set `level: warning` when a literal reading also fits. Users can change levels in their configuration. When an exemption removes an error but leaves the form of the tell, cover that span with a companion warning. Match the warning spans to the exempt spans exactly.
6. For a rule that supplies only a match placeholder, write `AI <label>: '%s'. <concrete action>.` For substitution rules, use `%s` for the replacement first and `'%s'` for the match second. Omit placeholders for document rules that supply neither value. Explain the match and give the writer a usable word or edit. Omit the literal flagged phrase from the diagnostic. Avoid em dashes, clichés and verbs that assign human acts to objects. For a warning, describe the literal reading that lets the writer keep the wording. The `RuleMessage` view selects the YAML message with Dasel. The `lint-messages` task checks that prose against the core style.
7. Compare the old and new alerts by rule, location, and level. Preserve all expected matches on the pack's positive fixtures. Reject any new alert on its clean fixtures. Each new clean fixture example must trigger an alert at that location under the old rule. Run the fixture guard and `rumdl check --config .rumdl.toml .` with the added fixtures in place.
8. Compare both rules on the same human corpus. Check both the text files and the Markdown sources. Reject an added alert. Count removals by rule. Read all removals up to 60 per rule. For larger sets, read a random sample of 60. Record the share of intended removals, any wrong removal, and two examples where available. Accept only removals of the intended kind. A lost match on a real corpus or base fixture sentence fails the change.
9. If the new rule misses an invented example that the old rule handled, record the known trade in the rule comment. The change can proceed with that trade. Vale stops a script rule after two seconds. Mark a comparison that times out as incomplete.
10. Before committing, run the positive fixture and check the false positives. Update the README when adding or removing a rule.

## Commit messages

Use the Conventional Commits form `type(scope): subject`. Keep the subject under 80 characters. Write the subject, body and trailers in the ignored root file `COMMIT_AGENTMSG`.

Credit the AI tool with the kernel-style trailer `Assisted-by: AGENT:VERSION [TOOL]`. Place it before the DCO `Signed-off-by` trailer. Reserve `Co-authored-by` for human authors.

Install the hooks once with `mise run repotools:prek-install`. Preview the four shared repotools hooks with `mise run lint-commit-msg`. Correct each finding in the draft. For an approved commit, run `git commit -s -F COMMIT_AGENTMSG`. The commit runs the hooks again.

| Hook | Check |
| --- | --- |
| `commitlint` | Conventional Commits syntax and length |
| `commit-trailers` | Trailer format and order |
| `vale-commit-msg` | Wording under the core and commit styles |
| `cspell-commit-msg` | Spelling |

## Lint output contract

Both `lint-prose` and `lint-messages` pass `--output=ai-tells-agent.tmpl`. At pre-commit, the Vale hook calls `lint-prose`. Supply the flag when calling Vale directly.

Find the template at `styles/config/templates/ai-tells-agent.tmpl`. The core archive `ai-tells.zip` includes it. After `vale sync`, Vale finds it under `StylesPath/config/templates/`. Installing the core package suffices.

For each file with alerts, the template prints a file header. Each finding occupies one line with its line number, column span, severity, rule, exact match, and message. A replacement action with a parameter adds `replace_with=`. Totals appear on the last line. With zero findings, the template output is empty. Check the exit status for errors and read the output for warnings.

The repotools prose repair skills count finding lines with `grep -c '^[0-9]'`. They read `replace_with=` to make corrections. Changing the line format or a field name breaks that public interface.

## Draft a document

Run `mise run lint-draft <file>` on the draft. It runs Vale and cspell and adds rumdl for Markdown. It reports the three results together. A pass from `lint-prose` covers wording alone.

Vale can read a path with no styles and exit zero. The draft task sends known bad text through Vale under the target path. A silent probe produces `unscoped-path`. Draft under a path that binds styles. The configuration excludes Markdown under `styles/` and `tmp/`. It also excludes `.repotools/`, `.config/mise/conf.d/`, and the listed paths under `.claude/`. Check for a finding from the pack when other styles are active.

Run `mise run fix-prose-replacements <file>` to apply the replacements from the rules that supply them. These include Google and proselint rules and `ai-tells.HouseStyle`. The script checks the quoted span before each edit. It skips a stale span and guards against an invalid pronoun contraction after a preposition. Review the remaining findings.

Use the [setup skill](plugins/ai-tells/skills/setup/SKILL.md) for generated prose or a path without coverage. Use the [writing tests](plugins/ai-tells/skills/draft/SKILL.md) for a new draft. Use the [rewrite procedure](plugins/ai-tells/skills/deslop/SKILL.md) for a full edit of existing text.

## Session limits

Leave the vendored payload under `vendir` control. Keep the commit hooks active. Preserve a correct literal sentence when a rule flags it in error. Record the reason for a narrow exception. Report missed checks or timeouts before calling a change ready.
