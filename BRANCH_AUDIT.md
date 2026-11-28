# Parallel development inventory

Audit baseline: main 449a5c6ca023c26eecfee2b8ebc6a68aee024007 (gameplay 0.5.1), candidate #220 head 432cb0744fa74d01a7af97ac3a04d9b7832fc175 (0.5.2). All numbers are historical observations, not permanent branch status.

Do not merge old branches wholesale or assume a historical successful build establishes compatibility with current main. Preserve branches and compare actual features against the current implementation before selective porting. No gameplay changes are made by this audit.

| PR | Historical scope | Head | Ahead/behind main | Exact-head Windows / Android | Disposition |
|---|---|---|---|---|---|
| #190 | Rural time trial | 2934aab15d538c1a3714b9a12d6316904036756e | 2/307 at prior audit | pass/pass | Port first when developing races |
| #191 | AI duel | 48e3728ba2e19a1849725f7e5c9bcb34351e88be | 3/307 at prior audit | pass/pass | Port after time trial |
| #192 | City circuit, difficulty | 8bf3be184c07493645074b91e0f2711465829533 | 4/307 at prior audit | pass/pass | Port after duel |
| #183 | Testing guide | bbcb7b12b255706262625385eee9d8acb92eb95e | 1/304 | no runs returned | Refresh documentation against actual release process |
| #166 | Street names, crossing warnings, infill | 68b0fd592f393d53a7362f324f3b78cc26d0b7cb | 4/331 | pass/pass | Review physical street detail separately from map code |
| #165 | Map guidance, ten destinations | 5e42e8d449ce46abdc6ca305cd381ad0d0dcc27b | 3/331 | pass/pass | Compare existing map and navigation before porting missing details |
| #164 | Road-cell GPS | 253157646e70811ff8c1e894e2da497205fc3d5b | 2/332 | pass/pass | Compare existing public road graph; do not replace blindly |
| #163 | Map atlas, minimap | 42b106df3f5f5f5cb0b4c1ad63e5a7b9483b25c6 | 1/333 | pass/pass | Review zoom and coverage against canonical map |
| #138 | Old consolidated develop candidate | 897046f69a7afc43141b7d9c12970222c77c0082 | 88/373 | smoke fail / Android fail; no Windows pass returned | Archive for comparison only, not canonical |
| #129 | Mobile performance | 5a3833813ff3f5e437720041b1e24e1b2ced39d9 | 65/373 | fail/fail | Measure current code before selective optimization |
| #101 | Journal navigation | 33e814bc1b40887316aa3efece7c066a6295e188 | 33/373 | no runs returned | Compare current journal UX |
| #48 | Underground archive | a861331dcbd75e2c328f8649add8b61421f2692d | 1/404 | fail/pass | Compare content; do not merge on empty compare file list alone |
| #47 | Underground atmosphere | ed2b230e9e5c36ff2b5981fc54568c1134345b66 | 1/403 | pass/pass | Compare ambience and door behavior before porting |
| #29 | Wallet and parcel delivery | e202dbe3ed5bdd5f5bc5fa08da6ca6398d46f73d | 32/733 | pass/pass | Current economy exists; compare missing behavior only |
| #28 | Fuel and refueling | 65d310686ed6b49ba934e6ed1cd1cf83cb8026dd | 17/733 | pass/pass | Current fuel system exists; compare missing behavior only |

## Recovery order

1. Finish #220 exact-head CI and merge only after both platforms pass.
2. Continue NPC interaction work on the canonical lineage.
3. When prioritizing racing, use historical #190–192 as source material: separate geometry and checkpoint logic from legacy economy, save data, menu and version changes. Port the time trial first, using current exclusive job state rules and vehicle ownership checks. Reconcile saved data and capture numbering; test cancellation, duplicate rewards, legacy saves and PC/touch controls. Only then add AI and city variants.
4. For map, journal, ambient world details and mobile performance, compare current code and identify actual missing features before implementation. Preserve historical branches even if superseded; no deletions or closures without checking coverage.

This audit does not establish that all old features are missing, or that all old features have already been incorporated. It records the evidence necessary to avoid duplicating work.
