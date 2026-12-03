# Check a draft path

In the project's active `.vale.ini`, add `ai-tells` to `Packages` and to `BasedOnStyles` for the draft path. Preserve the existing entries. If the project installs its styles from packages, run `vale sync` after the edit.

From the project root, substitute the actual draft path in both commands. The first command reads standard input without writing to the draft.

```sh
printf '%s\n' 'The kiln uses a robust latch.' |
  vale --config=.vale.ini --output=line --path=notes/kiln.md
vale --config=.vale.ini --output=line notes/kiln.md
```

Look for `ai-tells.OverusedVocabulary` on `robust` in the first result. A configuration error also gives a nonzero exit. Check the rule name before accepting the probe.

## Optional rules

Use a release of `ai-tells-experimental.zip` that contains the optional interface rule. Add the URL of the archive to `Packages`. Run `vale sync`. Add the setting in the matching file section. Display warnings to see its findings.

```ini
ai-tells-opt-in.InterfaceNarration = YES
```

Probe `A tile opens with its commands.` under the target path and check for `ai-tells-opt-in.InterfaceNarration`. Vale can accept the setting even when the rule file is absent.

To keep full forms in controlled language, turn off the conflicting experimental rule in the applicable configuration. Check other active styles for contraction rules.

```ini
ai-tells-experimental.ContractionAvoidance = NO
```

## Source blocks

Place `IgnoredClasses` before the file sections. Use the actual class names in the HTML.

```ini
IgnoredClasses = terminal, code-sample
```

For extracted text, record the position of each block so the writer can correct the source. If an installed document rule measures across headings, lint each section as a separate input.

```markdown
# Kiln controls

## panel.json / cooldown.notice

Keep the lid closed until the lamp goes out.

## controls.js / holdLabel

Hold the lever for two seconds.
```

## Literal readings

These sentences trigger alerts even though the wording is literal.

| Sentence | Rule | Literal reading |
| --- | --- | --- |
| `The kit includes pins for shafts, clips for rods, and washers for bolts.` | `ai-tells.VerbTricolon` | An inventory lists three parts. |
| `Both lamps turn on at the same time.` | `ai-tells.HedgingPhrases` | The lamps turn on together. |
| `While the burner is hot, wear gloves.` | `ai-tells.DefensiveHedges` | The operator wears gloves during the hot period. |

Keep the literal wording. Record the reason for the exception. Restore the rule after the block.
