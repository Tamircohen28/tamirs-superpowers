// The mod's $.state contract (Claude Code >= 2.1.287 "mods"). Named by
// .claude-plugin/plugin.json `types`; `claude plugin validate` holds every
// $.state key mod/register.tsx names to what is declared here.
//
// Every value here is session state the host keeps across a hot reload of the
// module: /clear, /resume and /branch reset it, and the mod's
// `classic.SessionStart` hook reloads it then. On Claude Code 2.1.333+ two
// values, `limitWarning` and `dismissed`, are written with
// `lasts: "transcript"` and so are also kept with the conversation: a resume
// or a fork brings them back, a rewind puts back what stood, a compaction
// carries them, and `/clear` starts without them (the hook seeds them then).
// Two values are also written through to `$.store`, which outlives the
// session (see mod/register.tsx: `rate-limit.dismissed`, `skill-suggest.seen`,
// by compare-and-set on 2.1.333+); the rest is re-read from disk or re-pushed
// by `session.measure`.

/** One task of the active objective, as the pane draws it. */
export type ModsObjectiveTask = {
  id: string
  title: string
  /** core/workflow/task-schema.json `status`. */
  status: string
  role?: string
  branch?: string
  /** core/workflow/handoff-schema.json `status`, when a handoff file exists. */
  handoff?: string
}

/** The objective `.dev-files/objectives/<id>/objective.json` describes. */
export type ModsObjective = {
  id: string
  title: string
  /** core/workflow/objective-schema.json `status`. */
  status: string
  tasks: ModsObjectiveTask[]
  /** When the pane last re-read it, `$.clock.now()` milliseconds. */
  readAt: number
}

/** `$.session.usage()` figures as `session.measure` last pushed them. */
export type ModsUsage = {
  contextPercent?: number
  rateLimits: { kind: string; percentUsed: number; resetsAt?: string }[]
  costUsd?: number
  /**
   * The main conversation's prompt cache, from `session.measure` (2.1.333+):
   * the figures scripts/statusline.sh draws as its prompt-cache line on the CLI.
   * Absent on an older host and before the first response.
   */
  promptCache?: { isWarm: boolean; expiresAt?: number; recacheTokens?: number }
}

/** The rate-limit window that crossed the warning threshold, while it has. */
export type ModsLimitWarning = {
  kind: string
  percentUsed: number
  resetsAt?: string
}

declare module 'claude-code' {
  interface PluginState {
    'tamirs-superpowers': {
      objective: ModsObjective | null
      usage: ModsUsage | null
      /** The band's warning, while one stands; on 2.1.333+ kept with the transcript. */
      limitWarning: ModsLimitWarning | null
      /**
       * The person pressed Dismiss on the warning band at this percentage, per
       * window kind (`five_hour`, `seven_day`, `spend_limit`). The session's
       * cache of the `rate-limit.dismissed` store value; on 2.1.333+ kept with
       * the transcript (`lasts: "transcript"`), so it is per transcript.
       */
      dismissed: Record<string, number>
      /** Subagents spawned and not yet completed, for the spinner suffix. */
      workers: number
    }
  }
}
