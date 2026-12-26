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

M.Sc. Computer Science & Engineering

[Website: mtorun0x7cd.com](https://mtorun0x7cd.com) · [ORCID: 0009-0003-7932-9043](https://orcid.org/0009-0003-7932-9043) · [LinkedIn: mtorun0x7cd](https://www.linkedin.com/in/mtorun0x7cd) · [Instagram: iammtorun0x7cd](https://www.instagram.com/iammtorun0x7cd)

How can one tell that a system does what it should, and nothing beyond that?

With a brake or a lock, one wants to know before it matters. For me, this question connects the verification of safety-critical systems with information security: the brake with the lock. It takes only a moment to find out whether the right key fits. That says nothing about whether a wrong one fits too.

My bachelor’s thesis of 2021 was about the lock: how secure and how convenient it is to sign in without a password. The following year, Apple, Google and Microsoft jointly announced that they would use passkeys to make this kind of sign-in possible across devices and platforms.

Tools, too, have to do what they should, and do the same on every computer. My master’s thesis shows how to make open-source tools for designing digital circuits work reproducibly on Windows, Linux and macOS: by running them in containers whose version is fixed.

My working paper is about the brake: the anti-skid system of a light rail vehicle keeps the wheels from locking under braking. Several people at TH Köln developed a retrofitted version of the system’s test and diagnosis module. In it, a programmable logic device (FPGA) emulates the old microcontroller, which is no longer made, and runs the old program. The paper describes how to check, through simulation, measurement and system tests, whether the module still does what it did before, that is, whether it is functionally equivalent to the original.

---

## Publications

- **Ensuring Functional Equivalence in Retrofitted Anti-Skid Systems for European Public Transportation: A Hybrid Two-Layer Verification Methodology.** Working paper in a publication series, *Kölner Beiträge zur technischen Informatik*, 2/2026. [https://doi.org/10.57684/COS-1494](https://doi.org/10.57684/COS-1494) · URN [urn:nbn:de:hbz:832-cos4-14942](https://nbn-resolving.org/urn:nbn:de:hbz:832-cos4-14942) · CC BY-NC-ND 4.0 · repository [anti-skid-verification](https://github.com/mtorun0x7cd/anti-skid-verification)
- **Design and Implementation of a Modular Architecture for the Transparent Integration of Containerized Execution Environments for Heterogeneous Open-Source Binaries in OneWare Studio.** Master’s thesis, Technische Hochschule Köln, 2026. [https://doi.org/10.57683/EPUB-3597](https://doi.org/10.57683/EPUB-3597) · URN [urn:nbn:de:hbz:832-epub4-35974](https://nbn-resolving.org/urn:nbn:de:hbz:832-epub4-35974) · CC BY 4.0 · repository [thesis-fentwums-container-extension](https://github.com/mtorun0x7cd/thesis-fentwums-container-extension)
- **Password- / Keyless authentication.** Bachelor’s thesis, Technische Hochschule Köln, 2021, published 2026. [https://doi.org/10.57683/EPUB-3598](https://doi.org/10.57683/EPUB-3598) · URN [urn:nbn:de:hbz:832-epub4-35985](https://nbn-resolving.org/urn:nbn:de:hbz:832-epub4-35985) · CC BY 4.0 · repository [raven-one-simulink](https://github.com/mtorun0x7cd/raven-one-simulink), with the simulator written for the thesis, Raven One SimuLink, which has nothing to do with Simulink from MathWorks

All are open access and listed with their DOIs and URNs on my [ORCID record](https://orcid.org/0009-0003-7932-9043). Each repository holds the version of record and its errata.

---

## Further repositories

### Upstream contribution

- **[OneWare Container Extension](https://github.com/FEntwumS/FEntwumS.ContainerExtension)**: the practical part of my master’s thesis, contributed to the FEntwumS project. The extension for the OneWare Studio development environment runs design tools in containers, for example with Docker, and so in the same environment on every computer.

### Template

- **[template](https://github.com/mtorun0x7cd/template)**: the template for my repositories: a README and a citation file to fill in, licensing information as REUSE defines it, security and contribution notes, and workflows for checks, releases and secret scanning.

### Archived student projects

Team projects from my studies, kept as records and no longer developed.

- **[component-lending-system](https://github.com/mtorun0x7cd/component-lending-system)**: a web application for lending the electronic components of a university laboratory, in PHP with MySQL.
- **[coupon-management](https://github.com/mtorun0x7cd/coupon-management)**: a web application for sharing coupons, in Django, run with PostgreSQL and with MongoDB to compare the two.
- **[nao-ball-pickup](https://github.com/mtorun0x7cd/nao-ball-pickup)**: software with which a humanoid robot, the NAO 6, detects a ball, follows it with its head and performs a fixed motion to pick it up.
- **[warehouse-management-system](https://github.com/mtorun0x7cd/warehouse-management-system)**: a desktop application for browsing a catalogue, placing orders and sending messages, in Java with MySQL.

---

## Verify

I usually sign the documents I issue, and I sign the commits and tags I push to the repositories under this account, so that a recipient can check their integrity and authenticity. Documents and code are signed by independent mechanisms, each verifiable on its own.

**Documents**: the signature is made with my S/MIME certificate. It is detached CMS (RFC 5652) and travels beside the document as a `.p7s` file, never inside it, so a PDF reader shows no signature and none is expected. The command for checking a document, the two certificate files it needs and what it does not check are on the [Verify](https://mtorun0x7cd.com/verify) page of my website.

- **Certificate fingerprint**: confirm the certificate for `info@mtorun0x7cd.com` (issued by D-Trust SBR CA 1-22-1 2022) against its SHA-256 fingerprint before trusting it; the Verify page gives the same one, so that you can compare it independently of this account:

    <pre><code>11:BC:CF:B3:93:93:06:17:E5:95:87:8A:00:B3:82:43:AC:76:13:00:3E:3A:76:0E:98:B2:AA:05:BF:AD:55:A5</code></pre>

**Code**: the commits and tags I push to the repositories under this account are signed with an SSH key; GitHub renders these as **Verified**. A change merged on github.com itself carries GitHub's own signature instead.

- **Signing-key fingerprint**: the Ed25519 signing key is published at [`/users/mtorun0x7cd/ssh_signing_keys`](https://api.github.com/users/mtorun0x7cd/ssh_signing_keys); confirm it against its SHA-256 fingerprint:

    <pre><code>SHA256:h0XIy0K+hRkQ921LjtoKu/jSPvvlP0r4BiAMuyEPIrI</code></pre>

- **How to check**: in a clone of this repository or of any repository of this account listed above, with `curl`, `jq` and Git, which checks SSH signatures since 2.34. The second command prints the fingerprint above; the third answers `Good "git" signature` and ends with 0 for a commit I pushed, or ends with 1 for a commit the key did not sign, such as a change merged on github.com. `verify-tag` checks a release tag the same way.

    ```bash
    curl -s https://api.github.com/users/mtorun0x7cd/ssh_signing_keys | jq -r '"* " + .[].key' > allowed_signers
    ssh-keygen -lf allowed_signers
    git -c gpg.ssh.allowedSignersFile=allowed_signers verify-commit HEAD
    ```

---

## Contact

**Mert Torun, M.Sc.**: Verification of Safety-Critical Systems · Information Security  
mtorun0x7cd

- **Website**: [mtorun0x7cd.com](https://mtorun0x7cd.com)
- **Email**: [info@mtorun0x7cd.com](mailto:info@mtorun0x7cd.com)
- **ORCID**: [orcid.org/0009-0003-7932-9043](https://orcid.org/0009-0003-7932-9043)
- **LinkedIn**: [linkedin.com/in/mtorun0x7cd](https://www.linkedin.com/in/mtorun0x7cd)
- **Instagram**: [instagram.com/iammtorun0x7cd](https://www.instagram.com/iammtorun0x7cd)

---

## Support my work

Much of my work and many of my projects are freely accessible. Anyone who finds them useful can support them here; the [Support](https://mtorun0x7cd.com/support) page of my website says what contributions go towards. Any support is voluntary and given without anything in return. I do not ask anyone for it by message.

- **[GitHub Sponsors](https://github.com/sponsors/mtorun0x7cd)**: one-off or monthly, through a GitHub account.
- **[Buy Me a Coffee](https://buymeacoffee.com/mtorun0x7cd)**: one-off, with or without an account, or monthly with an account.
- **Cryptocurrencies**: a payment cannot be reversed, so compare the address your wallet shows with the one given here before you pay.
    <details>
    <summary>Bitcoin (BTC) and Monero (XMR) addresses</summary>
    <br>

    **Bitcoin (BTC)**:

    <pre><code>bc1qysjvx7h5dcrxvrzj6mpdrccs0qmescrkqrgzsm</code></pre>

    **Monero (XMR)**:

    <pre><code>4397wSjVyk5C7LR2BB3xLUQZeE8M1UBEJhSZ9KRCryFU7HDBZXnSQZHeK4fTUL8FhFXF9cLcTrg9GiY5agqSF7DKKEj8bcP</code></pre>

    </details>
