# TRM OSS

Open source software (OSS) for SAP ABAP, redistributed as [TRM](https://docs.trmregistry.com/) packages on [trmregistry.com](https://trmregistry.com).

TRM (Transport Request Manager) is a package manager for SAP ABAP. This repository holds the package files (manifest, readme, changelog, license and notices) of each redistributed project, in [`redistribute`](redistribute).

These are unofficial redistributions: they are not maintained or endorsed by the authors of the original projects.

## Redistributed projects

| Project | Description | License | Original source | TRM redistribution | Latest original release | Latest TRM release | Unpublished releases |
| --- | --- | --- | --- | --- | --- | --- | --- |
| [abap2UI5](redistribute/abap2ui5) | Build UI5 apps purely in ABAP | [MIT](redistribute/abap2ui5/LICENSE) | [abap2UI5/abap2UI5](https://github.com/abap2UI5/abap2UI5) | [abap2ui5](https://trmregistry.com/package/abap2ui5) | [![abap2UI5 latest tag](https://img.shields.io/github/v/tag/abap2UI5/abap2UI5?filter=!*-*&label=tag)](https://github.com/abap2UI5/abap2UI5/tags) | [![abap2ui5 latest TRM version](https://img.shields.io/endpoint?url=https://trmregistry.com/public/shieldio/version/abap2ui5)](https://trmregistry.com/package/abap2ui5) | ✅ All releases published |
| [abap2xlsx](redistribute/abap2xlsx) | Read and generate Excel spreadsheets with ABAP | [Apache-2.0](redistribute/abap2xlsx/LICENSE) | [abap2xlsx/abap2xlsx](https://github.com/abap2xlsx/abap2xlsx) | [abap2xlsx](https://trmregistry.com/package/abap2xlsx) | [![abap2xlsx latest tag](https://img.shields.io/github/v/tag/abap2xlsx/abap2xlsx?label=tag)](https://github.com/abap2xlsx/abap2xlsx/tags) | [![abap2xlsx latest TRM version](https://img.shields.io/endpoint?url=https://trmregistry.com/public/shieldio/version/abap2xlsx)](https://trmregistry.com/package/abap2xlsx) | ✅ All releases published |
| [abapGit](redistribute/abapgit) | Git client for ABAP | [MIT](redistribute/abapgit/LICENSE) | [abapGit/abapGit](https://github.com/abapGit/abapGit) | [abapgit](https://trmregistry.com/package/abapgit) | [![abapGit latest tag](https://img.shields.io/github/v/tag/abapGit/abapGit?label=tag)](https://github.com/abapGit/abapGit/tags) | [![abapgit latest TRM version](https://img.shields.io/endpoint?url=https://trmregistry.com/public/shieldio/version/abapgit)](https://trmregistry.com/package/abapgit) | ✅ All releases published |
| [ABAP to JSON](redistribute/abap-to-json) | ABAP to JSON serializer and deserializer | [Apache-2.0](redistribute/abap-to-json/LICENSE) | [SAP/abap-to-json](https://github.com/SAP/abap-to-json) | [abap-to-json](https://trmregistry.com/package/abap-to-json) | [![ABAP to JSON latest tag](https://img.shields.io/github/v/tag/SAP/abap-to-json?label=tag)](https://github.com/SAP/abap-to-json/tags) | [![abap-to-json latest TRM version](https://img.shields.io/endpoint?url=https://trmregistry.com/public/shieldio/version/abap-to-json)](https://trmregistry.com/package/abap-to-json) | ✅ All releases published |
| [code pal for ABAP](redistribute/code-pal-for-abap) | Clean ABAP checks for Code Inspector and ABAP Test Cockpit | [Apache-2.0](redistribute/code-pal-for-abap/LICENSE) | [SAP/code-pal-for-abap](https://github.com/SAP/code-pal-for-abap) | [code-pal-for-abap](https://trmregistry.com/package/code-pal-for-abap) | [![code pal for ABAP latest release](https://img.shields.io/github/v/release/SAP/code-pal-for-abap?label=release)](https://github.com/SAP/code-pal-for-abap/releases) | [![code-pal-for-abap latest TRM version](https://img.shields.io/endpoint?url=https://trmregistry.com/public/shieldio/version/code-pal-for-abap)](https://trmregistry.com/package/code-pal-for-abap) | ✅ All releases published |

For projects distributed with Git, the latest original release is the latest tag, except for code pal for ABAP, which uses its GitHub releases: its tag `1.17` was never released. Untagged commits and branches are not redistributed.

**Unpublished releases** lists the original releases that are not on trmregistry.com yet. It is updated every Monday and starts from the releases in [`releases.json`](releases.json): earlier ones are not checked.

To install a package, use its TRM name, for example:

```
trm install abapgit
```

## License requirement

A project can be redistributed only if its license is permissive enough to allow it, such as MIT or Apache-2.0. Projects with no license can't be redistributed.

Each project keeps its original license, included in its folder together with any third-party notices.

## Request a package

To ask for a project to be redistributed, first check that it isn't in the table above, then [open an issue](../../issues/new) with:

- **Project name** and a short description
- **Original source**, such as the link to the Git repository
- **License**, with a link to the license file
- **Latest release**: for Git projects, the latest tag
- **Requirements**, if known, such as the minimum SAP_BASIS release or other projects it depends on

You can also open an issue if a TRM package is behind its original release, or if there is a problem with the package itself. Report bugs in the ABAP code to the original project.

If you are an author of a redistributed project and have a concern about its package, open an issue too.
