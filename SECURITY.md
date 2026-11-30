# Security policy

This repository is a public development project. Development artifacts are not production releases; Windows packages are unsigned and Android test builds normally use temporary signing keys. Use the verified build links and checksum instructions in TESTING_GUIDE.md.

## Reporting
Report suspected credential exposure, signing-key issues, malicious artifacts or exploitable vulnerabilities privately to the repository owner. If GitHub private vulnerability reporting is enabled, use the repository Security tab. Otherwise contact the owner through an existing private channel. Do not include live secrets, private save codes or exploit details in public issues.

## Maintainer rules
- Never commit signing keys, passwords, access tokens, personal save data or export_credentials.cfg. Store persistent signing credentials only in protected secrets; release signing must never run on untrusted PRs.
- If a secret is exposed, revoke or rotate it first, investigate access and affected artifacts, and then coordinate any history cleanup. Deleting a file from the latest commit is insufficient.
- Review workflow changes before running them with credentials. Keep permissions minimal and verify source revision/checksums before distributing builds.
- Do not claim a clean secret history or successful physical-device testing without evidence. See REPOSITORY_MAINTENANCE.md for current audit scope and pending work.
