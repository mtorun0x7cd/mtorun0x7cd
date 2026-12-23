# Security policy

## Scope

This repository holds the content of a public GitHub profile. It contains no deployed software and processes no personal data. Only the current state of the default branch is maintained; there are no versions. The two signing credentials whose fingerprints it publishes, the S/MIME certificate and the SSH signing key, are in scope, together with the artefacts they authenticate.

## What to report privately

- A secret, a credential or personal data committed to this repository by mistake, in a file or in the history.
- A problem with either published signing credential or with an artefact it authenticates, for example a fingerprint in the profile README that does not match the certificate or the key.
- A weakness in the workflows under `.github/` or in the hook under `.githooks/` that could let someone change what the repository runs or publishes.
- An action pinned here at a version with a published vulnerability.

## How to report

Use GitHub's private vulnerability reporting (the Security tab, then Report a vulnerability), or write to <info@mtorun0x7cd.com>, naming the file, the problem and how to see it. You can encrypt your report with S/MIME to my certificate, which is on the [Verify](https://mtorun0x7cd.com/verify) page of my website; check it against the SHA-256 fingerprint in the profile README before use.

## What is not a vulnerability

Compiled binaries, installers and release archives carry no signature, as stated under Signed artefacts; their lack of one is not a vulnerability. Neither is an unsigned commit in a repository under another account, an upstream commit in a fork under this account, or a commit merged on github.com that carries GitHub's own signature, nor is a signature that fails to verify because the document was changed after signing: that is the check doing its work.

## What to expect

I will confirm receipt as soon as I have read your report; how long a fix takes depends on the vulnerability. The rest, such as how long to hold back a publication, is set out under [Reporting vulnerabilities](https://mtorun0x7cd.com/contact#disclosure) on my website.

## Signed artefacts

Two independent mechanisms are used. The commits and tags that the owner of this account pushes to its repositories are signed with an SSH key, and GitHub renders them as Verified; a change merged on github.com carries GitHub's own signature instead. Documents issued by mtorun0x7cd are usually signed with an S/MIME certificate. Compiled binaries, installers and release archives are not signed (this is not code signing), and commits in repositories under other accounts are not signed.

The SSH signing key is published at <https://api.github.com/users/mtorun0x7cd/ssh_signing_keys>; the S/MIME certificate is on the [Verify](https://mtorun0x7cd.com/verify) page of my website. Confirm both against the SHA-256 fingerprints in the profile README before trusting them. Document signatures are detached CMS (RFC 5652): the signature travels beside the document as `DOCUMENT.p7s`, never inside it, and is checked with `openssl cms -verify -binary -inform DER -content DOCUMENT -in DOCUMENT.p7s -certfile mert-torun-smime.pem -nointern -CAfile dtrust-sbr-root.pem -out /dev/null`. `mert-torun-smime.pem` is the S/MIME certificate in PEM and `dtrust-sbr-root.pem` the issuer's root in PEM, D-Trust SBR Root CA 1 2022, while the intermediate D-Trust SBR CA 1-22-1 2022 is read from the `.p7s`; the profile README says how to obtain and check them, and how to check a signature after the certificate has expired.
