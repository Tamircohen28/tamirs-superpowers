// Pure version helpers for the mod's host-version gates. Nothing here touches `$`:
// the caller reads `$.session.version()` at its own call site and hands the
// string in. The gates exist because the npm `stable` channel trails `latest`
// (2.1.292 against 2.1.302 at the time of writing): a tree that uses a prop the
// host does not know is not drawn at all ("the engine draws its own"), so every
// newer prop is used only where the host is known to read it, and the 2.1.287
// tree is the fallback everywhere else — including when the version is unknown.

/** `Text` `weight` (and `size`/`mono`/`tabular`) replaced `bold` here. */
export const TYPOGRAPHY_SINCE = '2.1.299'

/** The three numbers of a release version, or null for anything that is not one. */
export function parseVersion(version: string | undefined): [number, number, number] | null {
  if (!version) return null
  const m = version.match(/^(\d+)\.(\d+)\.(\d+)/)
  if (!m) return null
  return [Number(m[1]), Number(m[2]), Number(m[3])]
}

/** Whether `version` is `min` or later. Unknown or unparseable reads as older. */
export function atLeast(version: string | undefined, min: string): boolean {
  const a = parseVersion(version)
  const b = parseVersion(min)
  if (!a || !b) return false
  for (let i = 0; i < 3; i += 1) {
    const x = a[i] ?? 0
    const y = b[i] ?? 0
    if (x !== y) return x > y
  }
  return true
}

/** Whether the host reads `Text` `weight` rather than the deprecated `bold`. */
export function hasTypography(version: string | undefined): boolean {
  return atLeast(version, TYPOGRAPHY_SINCE)
}

/**
 * The props that draw a run of text heavy: `weight` on a host that reads it,
 * `bold` (read as `weight: 'semibold'` since 2.1.299, drawn bold before) elsewhere.
 */
export function strongText(version: string | undefined): { weight: 'semibold' } | { bold: true } {
  return hasTypography(version) ? { weight: 'semibold' } : { bold: true }
}

/**
 * `$.ui.toast` `place: "bar"` with `key`/`priority`, and `$.tool.register`
 * traits (`isReadOnly`, `isConcurrencySafe`, `title`, `whenToUse`, `searchHint`),
 * and `promptCache` on `session.measure`: all three arrived together.
 */
export const BAR_TOAST_SINCE = '2.1.333'
export const TOOL_TRAITS_SINCE = '2.1.333'

/** A `Box` inside a pane may scroll its own rows (`overflowY="scroll"`). */
export const PANE_SCROLL_SINCE = '2.1.337'

/** Whether the host keeps a keyed toast as one replaceable line on the notification bar. */
export function hasBarToast(version: string | undefined): boolean {
  return atLeast(version, BAR_TOAST_SINCE)
}

/** Whether the host reads the traits a registered tool declares. */
export function hasToolTraits(version: string | undefined): boolean {
  return atLeast(version, TOOL_TRAITS_SINCE)
}

/** Whether a pane's `Box` may carry `overflowY="scroll"`. */
export function hasPaneScroll(version: string | undefined): boolean {
  return atLeast(version, PANE_SCROLL_SINCE)
}

/**
 * `$.store` compare-and-set: `get(key, { isVersioned: true })` answers
 * `{ value, version }`, and `set`/`delete` with `{ ifVersion }` act only while
 * the key stands at that version, answering `{ isSet | isDeleted, version }`.
 */
export const STORE_CAS_SINCE = '2.1.333'

/**
 * `$.state.set(ref, value, { lasts: "transcript" })` (and `update`'s fourth
 * argument): the value comes back on resume and fork, follows a rewind and
 * survives compaction; `/clear` starts without it.
 */
export const STATE_LASTS_SINCE = '2.1.333'

/** Whether the host's `$.store` takes `isVersioned` reads and `ifVersion` writes. */
export function hasStoreCas(version: string | undefined): boolean {
  return atLeast(version, STORE_CAS_SINCE)
}

/** Whether the host keeps a `$.state` value with the conversation (`lasts: "transcript"`). */
export function hasStateLasts(version: string | undefined): boolean {
  return atLeast(version, STATE_LASTS_SINCE)
}
