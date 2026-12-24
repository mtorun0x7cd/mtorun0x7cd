# Security policy

## Scope

This repository holds the content of a public GitHub profile. It contains no deployed software and processes no personal data. Only the current state of the default branch is maintained; there are no versions. The signing credentials whose fingerprints it publishes, the S/MIME certificate and the SSH signing key, are in scope, together with the artefacts they authenticate.

## What to report privately

- A secret, a credential or personal data committed to this repository by mistake, in a file or in the history.
- A problem with either published signing credential or with an artefact it authenticates, for example a fingerprint in the profile README that does not match the certificate or the key.
- A weakness in the workflows under `.github/` or in the hook under `.githooks/` that could let someone change what the repository runs or publishes.
- An action pinned here at a version with a published vulnerability.

## How to report

Use GitHub's [private vulnerability reporting](https://github.com/mtorun0x7cd/mtorun0x7cd/security/advisories/new), or write to <info@mtorun0x7cd.com>, naming the file, the problem and how to see it. You can encrypt your report with S/MIME to my certificate, which is on the [Verify](https://mtorun0x7cd.com/verify) page of my website; check it against the SHA-256 fingerprint in the profile README before use.

## What is not a vulnerability

Compiled binaries, installers and release archives carry no signature, as stated under Signed artefacts; their lack of one is not a vulnerability. Neither is an unsigned commit in a repository under another account, or a commit merged on github.com that carries GitHub's own signature, nor is a signature that fails to verify because the document was changed after signing: that is the check doing its work.

## What to expect

I will confirm receipt as soon as I have read your report; how long a fix takes depends on the vulnerability. The rest, such as how long to hold back a publication, is set out under [Reporting vulnerabilities](https://mtorun0x7cd.com/contact#disclosure) on my website.

## Signed artefacts

The commits and tags that the owner of this account pushes to its repositories are signed with an SSH key, and GitHub renders them as Verified; a change merged on github.com carries GitHub's own signature instead. Documents issued by mtorun0x7cd are usually signed with an S/MIME certificate. Compiled binaries, installers and release archives are not signed (this is not code signing). Of the commits in repositories under other accounts, some carry my signature and others do not; a missing one there says nothing about a commit's origin.

The fingerprints to compare the certificate and the key with stand in the [profile README](README.md#verify) and on the [Verify](https://mtorun0x7cd.com/verify) page of my website. The commands for checking a commit or a tag stand in both places too, the one for a document on that page.
