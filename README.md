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

I usually sign the documents I issue, and I sign the commits and tags I push to the repositories under this account. The [Verify](https://mtorun0x7cd.com/verify) page of my website says how to check each of them and gives the same two fingerprints, so that you can compare them independently of this account.

**Documents**: the signature, made with my S/MIME certificate, is in a separate `.p7s` file, so a PDF reader shows none. SHA-256 fingerprint of the certificate:

`11:BC:CF:B3:93:93:06:17:E5:95:87:8A:00:B3:82:43:AC:76:13:00:3E:3A:76:0E:98:B2:AA:05:BF:AD:55:A5`

**Commits and tags**: the signature is made with my SSH key (Ed25519), and GitHub marks it as **Verified**; a change merged on github.com carries GitHub’s own signature instead. SHA-256 fingerprint of the key:

`SHA256:h0XIy0K+hRkQ921LjtoKu/jSPvvlP0r4BiAMuyEPIrI`

These two commands, run in a clone of one of my repositories with Git 2.34 or later, check the latest commit with the key from my website:

```bash
curl -O https://mtorun0x7cd.com/allowed_signers
git -c gpg.ssh.allowedSignersFile=allowed_signers verify-commit HEAD
```

If the signature is valid, Git reports `Good "git" signature for`, followed by my email address and, at the end of the same line, the fingerprint of the key. With `verify-tag` and the name of a tag in place of `verify-commit HEAD`, the second command checks a tag. A change merged on github.com does not pass this check, because I did not sign it.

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
