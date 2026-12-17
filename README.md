# ASTRO RnD — Sileo Repository

The official Sileo repository for **Pulse**, hosted with GitHub Pages.

## Add to Sileo

Open this link on your jailbroken iPhone:

**[Add ASTRO RnD to Sileo](sileo://source/https://wallh4ck.github.io/)**

Or add the source manually:

```text
https://wallh4ck.github.io/
```

## Packages

| Package | Identifier | Architecture |
| --- | --- | --- |
| Pulse | `com.astro.pulse` | `iphoneos-arm64` (rootless) |

Pulse is downloaded from the [latest Pulse release](https://github.com/wallh4ck/Pulse/releases/latest) during deployment. The generated `Packages` index includes checksums, file sizes and native Sileo depiction links.

## Update the repository

After publishing a new Pulse release:

1. Open the **Actions** tab in this repository.
2. Select **Publish Sileo repository**.
3. Choose **Run workflow** on `main`.

The workflow downloads the latest compatible `.deb`, rebuilds `Packages`, `Packages.gz` and `Packages.bz2`, updates version references, and deploys the site. A `repository_dispatch` event of type `pulse-release` can also trigger the same workflow.

## Repository layout

```text
index.html                         Repository landing page
Release                           APT repository metadata
depictions/com.astro.pulse/       Native and Sileo depictions
scripts/build-repo.sh              Package index and site builder
.github/workflows/publish.yml     GitHub Pages deployment
```

Generated files such as `debs/`, `Packages*` and `_site/` are produced by the workflow and do not need to be committed manually.

---

Maintained by **ASTRO RnD** · [Pulse source code](https://github.com/wallh4ck/Pulse)
