# abapGit

Git client for ABAP: version, share and install ABAP objects with any Git server.

> This is an unofficial redistribution of [abapGit/abapGit](https://github.com/abapGit/abapGit) as a TRM package. It is not maintained or endorsed by the authors of the project. The ABAP code is the one of the upstream tag [`v1.134.0`](https://github.com/abapGit/abapGit/tree/v1.134.0), without changes.

## Requirements

SAP_BASIS 7.02 SP 8 or higher.

## Install

```
trm install abapgit
```

This is the developer version of abapGit (classes and interfaces in packages), not the single report `ZABAPGIT_STANDALONE`.

## Usage

Run transaction `ZABAPGIT`. To work with online repositories, the system must reach the Git server and trust its certificates: see [SSL setup](https://docs.abapgit.org/guide-ssl-setup.html).

SAP GUI for Windows is recommended by the project.

## Documentation

- [Documentation](https://docs.abapgit.org)
- [Changelog](https://github.com/abapGit/abapGit/blob/v1.134.0/changelog.txt)

## Support

Report bugs and requests about abapGit to the [upstream project](https://github.com/abapGit/abapGit/issues). Report problems with this TRM package only (installation, missing objects) to its publisher.

## License

MIT, Copyright (c) 2014 abapGit Contributors. The original text is in the `LICENSE` file of this package. Third-party components are listed in the `NOTICE` file.
