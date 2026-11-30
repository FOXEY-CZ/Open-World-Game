# Staged supply-chain hardening — not active

Reviewed 2026-11-30 against CI candidate 713924017a50c6cb63727c2c6956994bd902da13. Apply only after #242 finishes and merges; preserve the active head and ongoing full tests.

## Verified action revisions

Official upstream GitHub REST tag references were read for each action; all returned objects of type commit. Cross-checked with GitHub runner log action download SHAs in successful jobs 141835562908 (Android), 141835559983 (smoke), and 141833460677 (previous verified Windows launch).

| Existing reference | Exact commit SHA | Expected occurrences in #242 |
|---|---|---:|
| actions/checkout@v4 | 11d5960a326750d5838078e36cf38b85af677262 | 5 |
| actions/setup-java@v4 | cf277c60eb25467037889841efdb72551f06f6c3 | 1 |
| actions/upload-artifact@v4 | ea165f8d65b6e75b540449e92b4886f43607fa02 | 10 |
| actions/download-artifact@v4 | d3f86a106a0bac45b974a628896c90dbdf5c8093 | 1 |

Source URLs:
- https://api.github.com/repos/actions/checkout/git/ref/tags/v4
- https://api.github.com/repos/actions/setup-java/git/ref/tags/v4
- https://api.github.com/repos/actions/upload-artifact/git/ref/tags/v4
- https://api.github.com/repos/actions/download-artifact/git/ref/tags/v4

On verified #242 descendant, re-enumerate all uses entries and confirm official refs remain appropriate. Replace each reference with owner/repo@full SHA and a comment noting v4. Do not mix in version upgrades; preserve all action parameters and workflow permissions. Run all relevant CI again; never call pinning proof of security of upstream source.

## Godot downloads

Official release metadata https://api.github.com/repos/godotengine/godot-builds/releases/tags/4.3-stable lists SHA512-SUMS.txt (asset 186101415, 4172 bytes), Linux x86_64 engine archive and standard export templates. Release asset digest fields are null. Direct checksum file content retrieval failed through current connector and browser search. Do not invent hashes or claim verification. Obtain and inspect official checksum file, require exactly one valid 128-hex hash per exact archive name, store verified literal hashes in repository; verify downloaded bytes using sha512sum -c before unzip, chmod or execution. Fail closed on mismatch. Do not use wildcard matching or execute downloaded checksum data. Android SDK command-line archive requires separate official checksum verification. Do not treat fetching a checksum from same source as independent authenticity proof.

## Dependency updates and repository safeguards

After pinning, consider Dependabot github-actions weekly grouped updates with at most one open update PR; review each exact upstream commit and required CI before merging. Do not automatically enable paid services, auto-merge, or change signing. Public repo main protection, secret scanning and permanent releases require owner settings/access; follow REPOSITORY_MAINTENANCE.md. For mandatory checks, use real final job names, not an assumed workflow label, and account for docs-only updates. No settings have been changed.

No runtime changes, no new version, no active workflow modifications. This file is a staged maintenance increment; do not restart #242 merely to apply it.
