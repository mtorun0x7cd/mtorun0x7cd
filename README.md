<!--
SPDX-FileCopyrightText: 2026 Mert Torun
SPDX-License-Identifier: MIT
-->

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/banner.svg" />
    <img src="docs/banner-light.svg" alt="mtorun0x7cd" width="846" />
  </picture>
</p>

# Mert Torun

M.Sc. Computer Science & Engineering (Technische Informatik)

[Website: mtorun0x7cd.com](https://mtorun0x7cd.com) · [ORCID: 0009-0003-7932-9043](https://orcid.org/0009-0003-7932-9043) · [Working paper: 10.57684/COS-1494](https://doi.org/10.57684/COS-1494) · [LinkedIn: mtorun0x7cd](https://www.linkedin.com/in/mtorun0x7cd)

How can one tell that a system does what it should, and nothing beyond that? With a brake or a lock, one wants to know before it matters. For me, this question connects the verification of safety-critical systems with information security.

My bachelor's thesis of 2021 was already concerned with how secure and how convenient it is to sign in without a password. The following year, Apple, Google and Microsoft jointly announced that they would use passkeys to make this kind of sign-in possible across devices and platforms.

One and the same circuit design should give the same result on every computer. In my master's thesis, I show how open-source design tools run in ephemeral containers without root privileges, so that builds are reproducible on Windows, Linux and macOS.

My working paper examines the opening question in the case of a light rail vehicle's anti-skid system, which keeps the wheels from locking under braking. The system's existing test and diagnosis module was retrofitted; the paper describes a method for checking, through simulation, measurement and system tests, whether the module is still functionally equivalent to the original design.

The repositories below are work under this account, together with an upstream extension developed as the practical part of my Master's thesis. The account itself holds the repositories of the works listed under Publications, the conventions the other projects are built to, and archives of completed academic and engineering work, most of them student team projects. The archived projects are preserved as records rather than maintained as living tools, documented so that their methods and results remain legible after the work has closed.

---

## Publications

- **Ensuring Functional Equivalence in Retrofitted Anti-Skid Systems for European Public Transportation: A Hybrid Two-Layer Verification Methodology.** Working paper in a series, *Kölner Beiträge zur technischen Informatik*, 2/2026. [https://doi.org/10.57684/COS-1494](https://doi.org/10.57684/COS-1494) · URN [urn:nbn:de:hbz:832-cos4-14942](https://nbn-resolving.org/urn:nbn:de:hbz:832-cos4-14942) · CC BY-NC-ND 4.0
- **Design and Implementation of a Modular Architecture for the Transparent Integration of Containerized Execution Environments for Heterogeneous Open-Source Binaries in OneWare Studio.** Master's thesis, Technische Hochschule Köln, 2026. [https://doi.org/10.57683/EPUB-3597](https://doi.org/10.57683/EPUB-3597) · URN [urn:nbn:de:hbz:832-epub4-35974](https://nbn-resolving.org/urn:nbn:de:hbz:832-epub4-35974) · CC BY 4.0
- **Password- / Keyless authentication.** Bachelor's thesis, Technische Hochschule Köln, 2021, published 2026. [https://doi.org/10.57683/EPUB-3598](https://doi.org/10.57683/EPUB-3598) · URN [urn:nbn:de:hbz:832-epub4-35985](https://nbn-resolving.org/urn:nbn:de:hbz:832-epub4-35985) · CC BY 4.0

All are open access and listed with their DOIs and URNs on my [ORCID record](https://orcid.org/0009-0003-7932-9043).

---

## Repositories

### Published works

- **[anti-skid-verification](https://github.com/mtorun0x7cd/anti-skid-verification)**: two-layer functional-equivalence verification for safety-critical FPGA rail retrofits; the repository of the paper listed under Publications.
- **[thesis-fentwums-container-extension](https://github.com/mtorun0x7cd/thesis-fentwums-container-extension)**: the repository of the Master's thesis listed under Publications, with its LaTeX sources, the version of record and the cross-platform evaluation apparatus for the container extension below, benchmarking synthesis, place-and-route and simulation across iCE40 and ECP5 with the upstream sources pinned as submodules.
- **[raven-one-simulink](https://github.com/mtorun0x7cd/raven-one-simulink)**: educational simulator that makes the calculation steps of the RSA encryption algorithm visible, with an MD5 engine written from scratch; the practical part of the Bachelor's thesis listed under Publications.

### Upstream contribution

- **[FEntwumS.ContainerExtension](https://github.com/FEntwumS/FEntwumS.ContainerExtension)**: OneWare Studio extension that runs FPGA toolchains such as GHDL, Yosys and nextpnr in containers, opt-in per tool, with an optional fallback to the host's own tools when no container engine is reachable; developed as the practical part of the Master's thesis listed under Publications and contributed to the FEntwumS project.

### Template

- **[template](https://github.com/mtorun0x7cd/template)**: the project template the repositories here are built to, with the meta-file family, licensing information as REUSE defines it, a tokenised README skeleton, one script that runs every check, and the CI, release and secret-scanning workflows.

### Archived student projects

- **[component-lending-system](https://github.com/mtorun0x7cd/component-lending-system)**: PHP/MySQL lending platform for an embedded-systems lab, with tiered role-based access and stock recalculated by schema triggers.
- **[coupon-management](https://github.com/mtorun0x7cd/coupon-management)**: Django platform run against two storage engines, with a written benchmark procedure for PostgreSQL and MongoDB.
- **[nao-ball-pickup](https://github.com/mtorun0x7cd/nao-ball-pickup)**: vision-guided ball detection and head tracking, with a fixed-pose pickup motion, for the SoftBank NAO 6 humanoid.
- **[warehouse-management-system](https://github.com/mtorun0x7cd/warehouse-management-system)**: multi-tier Java Swing warehouse client over JPA/MySQL.

---

## Verify

I usually sign the documents I issue, and I sign the commits and tags I push to the repositories under this account, so that a recipient can check their integrity and authenticity. Documents and code are signed by independent mechanisms, each verifiable on its own.

**Documents**: the signature is made with my S/MIME certificate. It is detached CMS (RFC 5652) and travels beside the document as `DOCUMENT.p7s`, never inside it, so a PDF reader shows no signature and none is expected. Check it offline:

```bash
openssl cms -verify -binary -inform DER -content DOCUMENT -in DOCUMENT.p7s -certfile mert-torun-smime.pem -nointern -CAfile dtrust-sbr-root.pem -out /dev/null
```

- **How to check**: offline with the command above, in the folder that holds the document, its `.p7s` file, `mert-torun-smime.pem` and `dtrust-sbr-root.pem`. The last two, my S/MIME certificate and the root certificate in PEM, are under Files on the [Verify](https://mtorun0x7cd.com/verify) page of my website.
- **Issuer**: `dtrust-sbr-root.pem` holds the issuer's root, D-Trust SBR Root CA 1 2022; the intermediate D-Trust SBR CA 1-22-1 2022 is read from the `.p7s`. The Verify page gives the root's SHA-256 fingerprint and links the documents in which D-Trust itself and the request to Mozilla's root store give the same one.
- **After expiry**: the command checks the certificate at the current time, so it fails once the certificate has expired. To check a signature made before then, add `-attime` followed by the time of signing in seconds since 1970-01-01 UTC.
- **Certificate fingerprint**: confirm the certificate for `info@mtorun0x7cd.com` (issued by D-Trust SBR CA 1-22-1 2022) against its SHA-256 fingerprint before trusting it; the Verify page gives the same one, so that you can compare it independently of this account:

    ```text
    11:BC:CF:B3:93:93:06:17:E5:95:87:8A:00:B3:82:43:AC:76:13:00:3E:3A:76:0E:98:B2:AA:05:BF:AD:55:A5
    ```

**Code**: the commits and tags I push to the repositories under this account are signed with an SSH key; GitHub renders these as **Verified**. A change merged on github.com itself carries GitHub's own signature instead, and a fork under this account keeps the commits of its upstream authors.

- **Signing-key fingerprint**: the Ed25519 signing key is published at [`/users/mtorun0x7cd/ssh_signing_keys`](https://api.github.com/users/mtorun0x7cd/ssh_signing_keys); confirm it against its SHA-256 fingerprint:

    ```text
    SHA256:h0XIy0K+hRkQ921LjtoKu/jSPvvlP0r4BiAMuyEPIrI
    ```

- **How to check**: in a clone of this repository or of any repository of this account listed above, with `curl`, `jq` and Git, which checks SSH signatures since 2.34. The second command prints the fingerprint above; the third answers `Good "git" signature` and ends with 0 for a commit I pushed, or ends with 1 for a commit the key did not sign, such as a change merged on github.com. `verify-tag` checks a release tag the same way.

    ```bash
    curl -s https://api.github.com/users/mtorun0x7cd/ssh_signing_keys | jq -r '"* " + .[].key' > allowed_signers
    ssh-keygen -lf allowed_signers
    git -c gpg.ssh.allowedSignersFile=allowed_signers verify-commit HEAD
    ```

---

## Support & Sponsorship

The [Support](https://mtorun0x7cd.com/support) page of my website says what contributions go towards. If you find my work valuable, you can support it here:

- **[GitHub Sponsors](https://github.com/sponsors/mtorun0x7cd)**: one-off or monthly, through a GitHub account.
- **[Buy Me a Coffee](https://buymeacoffee.com/mtorun0x7cd)**: one-off, with or without an account, or monthly.
- **Cryptocurrency**:
    <details>
    <summary>View Bitcoin (BTC) &amp; Monero (XMR) Addresses</summary>
    <br>

    **Bitcoin (BTC)**:

    ```text
    bc1qysjvx7h5dcrxvrzj6mpdrccs0qmescrkqrgzsm
    ```

    **Monero (XMR)**:

    ```text
    4397wSjVyk5C7LR2BB3xLUQZeE8M1UBEJhSZ9KRCryFU7HDBZXnSQZHeK4fTUL8FhFXF9cLcTrg9GiY5agqSF7DKKEj8bcP
    ```

    </details>

---

## Contact

**Mert Torun, M.Sc.**: Verification of Safety-Critical Systems · Information Security  
mtorun0x7cd

- **Website**: [mtorun0x7cd.com](https://mtorun0x7cd.com)
- **Email**: [info@mtorun0x7cd.com](mailto:info@mtorun0x7cd.com)
- **ORCID**: [orcid.org/0009-0003-7932-9043](https://orcid.org/0009-0003-7932-9043)
- **LinkedIn**: [linkedin.com/in/mtorun0x7cd](https://www.linkedin.com/in/mtorun0x7cd)
- **Instagram**: [instagram.com/iammtorun0x7cd](https://www.instagram.com/iammtorun0x7cd)
