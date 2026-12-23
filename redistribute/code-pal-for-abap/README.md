# code pal for ABAP

Checks for Code Inspector and ABAP Test Cockpit (ATC) that help to follow the [Clean ABAP](https://github.com/SAP/styleguides/blob/main/clean-abap/CleanABAP.md) style guide.

> This is an unofficial redistribution of [SAP/code-pal-for-abap](https://github.com/SAP/code-pal-for-abap) as a TRM package. It is not maintained or endorsed by the authors of the project. The ABAP code is the one of the upstream tag [`1.16.3`](https://github.com/SAP/code-pal-for-abap/tree/1.16.3), without changes.

Upstream now calls this edition the legacy version, for local checks on systems from SAP_BASIS 7.40. For remote checks and ABAP Cloud see the [Cloud Edition](https://github.com/SAP/code-pal-for-abap-cloud).

## Requirements

- SAP_BASIS 7.40 SP 8 or higher
- SAP Note [2527903](https://launchpad.support.sap.com/#/notes/2527903), latest version, on releases below SAP_BASIS 7.57. If a support package already contains it, download it in `SNOTE` so that TRM can detect it.

## Install

```
trm install code-pal-for-abap
```

Then, also after every upgrade:

1. Run report `Y_CI_CHECK_REGISTRATION` with run mode `Activate` (transaction `SE38`).
2. Create, or regenerate, a global check variant with the `code pal for ABAP` group (transaction `SCI`).
3. Set the user parameter `SATC_CI_MODE` to `X` (transaction `SU3`), so ATC runs in Code Inspector mode.

## Usage

Run the variant from `SCI`, `SCII` or ATC. Checks can also be configured with profiles in transaction `Y_CODE_PAL_PROFILE`: a profile assigned to a user overrides the Code Inspector variant.

## Documentation

- [Checks](https://github.com/SAP/code-pal-for-abap/blob/1.16.3/docs/check_documentation.md)
- [How to configure](https://github.com/SAP/code-pal-for-abap/blob/1.16.3/pages/how-to-configure.md)
- [How to execute](https://github.com/SAP/code-pal-for-abap/blob/1.16.3/pages/how-to-execute.md)

## Support

Report bugs and requests about code pal for ABAP to the [upstream project](https://github.com/SAP/code-pal-for-abap/issues). Report problems with this TRM package only (installation, missing objects) to its publisher.

## License

Apache License 2.0, Copyright 2021 SAP SE or an SAP affiliate company and code pal for ABAP contributors. The original text is in the `LICENSE` file of this package.
