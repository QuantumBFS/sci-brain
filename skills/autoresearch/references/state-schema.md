# STATE.md schema

`<project>/research/STATE.md` is the single source of truth for pipeline
position and loop configuration. Skills update it; humans may edit it.

Template (copy verbatim when initializing a project; `#` lines are guidance,
keep them):

    # Autoresearch State

    - stage: topics            # topics | db | validator | run | done
    - topic: (unset)           # slug of the chosen topic once stage >= db
    - time_limit_seconds: 300  # hard wall-clock limit per scored run
                               # (default 5 min; user-confirmed, and
                               # adjustable, at the validator stage)
    - authorized_attempts: 0   # attempts the loop may run without user review
    - next_attempt: 1          # next .worktrees/attempt-NNN number
    - next_cycle: 1            # next reflection cycle number
    - cycle_end_hook: []       # sound, bell, or command argv; [] or absent disables it
    - last_tidy: (none)        # date of the last tidy-up (references/tidy-up.md); absent = never
    - gates:
      - survey_gate: pending     # pending | passed YYYY-MM-DD
      - validator_gate: pending  # pending | passed YYYY-MM-DD
    - validator_env: (unset)   # docker | fallback (<reason>)
    - overrides: (none)        # every user-approved protocol deviation, dated

Rules:

- `authorized_attempts` is set when the agent proposes a trial count, suggested
  3 to 15, from how many non-trivial ideas remain and effort versus expected
  gain, and the user approves it. Never exceed `authorized_attempts`.
- Legacy state files with `batch_size` or `recommended_cycle_size` stay valid;
  ignore those fields.
- `cycle_end_hook` accepts `sound` for a generated chime, `bell` for a
  terminal bell, or a JSON
  array of command arguments. Only set or
  change it at the user's request; a missing field means disabled. See
  `cycle-end-hook.md` for sound examples and execution rules.
- A gate flips to `passed` only by the stage that owns it (`db`
  for `survey_gate`, `validator` for `validator_gate`), after its
  checklist verifies on disk.
- `overrides:` is append-only. Any deviation from the hard protocol rules must
  be recorded here with a date and reason; skills never deviate silently.
- `attempt-NNN` numbering is zero-padded to 3 digits and never reused, even
  for crashed attempts.
