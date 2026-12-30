# TaskGTD engineering policy

## Start here

TaskGTD is a privacy-preserving, local-first GTD desktop application for Linux and
macOS. Product intent and existing constraints remain in [README](README.md) and
[product planning](.planning/PROJECT.md). Keep user data local, file-level sync,
and the established Flutter/Dart stack. Existing product commitments and
platform boundaries are unchanged by this adoption.

Agent Temper is pinned at `238c13edcbcc69809dd7de228c1ecc6a050dcf0c`; see
[provenance](.agent-temper/SOURCE.md), [checksums](.agent-temper/SHA256SUMS) and
[method](.agent-temper/METHOD.md). Select the
[GitHub profile](.agent-temper/profiles/github.md) only. No optional role routing,
strict test-first or UI extension is selected. The owner approves changes to
policy, product scope, authority, dependencies and platform commitments.

## Work and authority

After independent review and owner acceptance of this adoption, GitHub Issues
become the sole live work tracker. Use the profile's progress labels and
bounded issue scope, acceptance, dependencies, owner and actual verification.
If required labels or policy decisions are missing, resolve them with the owner
before selecting dependent work. Existing `.planning/` records preserve product
intent, requirements, history and backlog evidence; they are not a parallel live
queue after cutover. Do not assume unpublished local history is represented on
GitHub. Reconcile the outstanding [roadmap](.planning/ROADMAP.md) backlog and
any local work with the owner before selecting product implementation.

The owner authorized this bounded documentation onboarding and its issue/PR.
Future product work follows the owner's explicit scope and recorded approvals.
Routine implementation within a selected scope does not authorize dependency,
architecture, product or platform changes. Independent review and all applicable
existing checks precede integration; the owner retains merge authority until
explicitly delegated. No release/tag, deployment, signing credentials, secret
access, spending, external communications or new persistent service authority
follows from adoption. Preserve users' work and private data. README's license
is currently TBD; do not infer a license for original source from Agent Temper's
separate license.

## Verification and delivery

- Consult [analysis rules](analysis_options.yaml), existing source in `lib/` and
  focused tests in `test/`. Follow existing Flutter/Dart conventions and the
  product documentation. Read the relevant procedure and issue before editing.
- README records setup (`flutter pub get`), local Linux/macOS run and release
  builds. Select meaningful `flutter analyze` and `flutter test` checks as
  affected by the task; these recommendations do not replace existing gates.
  Distinguish real platform verification from source-only review.
- Preserve the [CodeQL workflow](.github/workflows/codeql.yml) and
  [release workflow](.github/workflows/release.yml), including existing triggers
  and required protections. Before integration verify actual required checks.
  Prose/metadata adoption needs source, link, manifest and independent reader
  review; no runtime or release claims follow. Do not trigger a release tag.
- Follow the [verification reference](.agent-temper/docs/reference/verification.md)
  for focused checks, evidence and stopping rules. Use [documentation guidance](.agent-temper/docs/reference/documentation.md).
  For substantial output follow [artifact lifecycle](.agent-temper/docs/reference/artifact-lifecycle.md);
  record scope, limits, owner, cleanup trigger and recovery/evidence holds in
  the issue before generating anything. Preserve existing ignored files and
  dependencies; cleanup or cache eviction outside owned outputs requires owner
  authorization. Missing required gates or executor decisions block affected work.
- Use the [workflow](.agent-temper/docs/reference/workflow.md), including
  finite batches, independent review and issue reconciliation. Keep startup
  policy durable and concise; put live progress and finite approvals in the issue,
  not AGENTS.md or PROJECT.md.
