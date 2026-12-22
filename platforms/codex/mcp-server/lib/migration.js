import content from './content.js';

const registry = content.migrationRegistry;
const surfaces = new Map(Object.values(registry.platforms)
  .flatMap((platform) => Object.entries(platform.surfaces)));
const statuses = new Set(['native', 'adapter', 'partial', 'emulated', 'unsupported']);

function evidencePath(path) {
  if (path === undefined) return;
  if (typeof path !== 'string' || !/^[a-zA-Z0-9._/-]{1,240}$/.test(path)
    || path.split('/').some((part) => !part || part === '..' || part === '.')) {
    throw new Error('Evidence paths must be relative file labels, not URLs or traversal paths.');
  }
  return path;
}

function status(surface, capability) {
  if (surface?.support !== 'supported') return 'unverified';
  const value = surface.capabilities?.[capability]?.status;
  return statuses.has(value) ? value : 'unverified';
}

export function auditHostMigration({ source, target, inventory }) {
  const from = surfaces.get(source);
  const to = surfaces.get(target);
  const results = inventory.map(({ capability, path }) => {
    const evidence_path = evidencePath(path);
    const source_status = status(from, capability);
    const target_status = status(to, capability);
    const reference = to?.capabilities?.[capability];
    const fallback = reference?.fallback ?? (Object.hasOwn(registry.capability_definitions, capability)
      ? registry.capability_definitions[capability].degradation : null);
    let disposition;
    let action;
    if (target_status === 'unsupported') {
      disposition = 'blocked';
      action = fallback ? 'Fallback: ' + fallback : 'Replace or omit the dependency.';
    } else if (source_status === 'unverified' || source_status === 'unsupported' || target_status === 'unverified') {
      disposition = 'unverified';
      action = 'Verify the source dependency and test the target host before relying on this feature.';
    } else if (source_status !== 'native' || target_status !== 'native') {
      disposition = 'adapt';
      action = 'Review differences in the source and target integrations. Test the adapted behavior before migrating.';
      if (fallback) action += ' Fallback to consider: ' + fallback;
    } else {
      disposition = 'native_reference';
      action = 'Use the target-specific format and run a local smoke test; this is not a drop-in compatibility guarantee.';
    }
    return {
      capability, ...(evidence_path === undefined ? {} : { evidence_path }),
      source_status, target_status, disposition, action,
      ...(target_status === 'unverified' || !reference?.last_verified ? {} : { reference_checked_on: reference.last_verified }),
    };
  });
  return {
    scope: "Reference audit, not inspected: no repository content was read or runtime validation performed. Statuses describe this toolkit's recorded integrations, not all products or your exact host versions.",
    source, target,
    registry: {
      schema_version: registry.schema_version,
      last_reviewed: registry.last_reviewed,
      url: 'https://github.com/Tamircohen28/tamirs-superpowers/blob/master/core/capabilities/platforms.json',
    },
    results,
    next_step: inventory.length
      ? 'Resolve blocked and unverified rows before migration, then test the actual checkout.'
      : 'Supply the capabilities the project relies on and optional relative evidence paths. No compatibility result can be inferred from an empty inventory.',
  };
}
