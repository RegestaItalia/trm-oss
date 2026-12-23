# ABAP to JSON

Serialize ABAP data to JSON and deserialize it back: the open source version of the standard class `/UI2/CL_JSON`, as `Z_UI2_JSON`.

> This is an unofficial redistribution of [SAP/abap-to-json](https://github.com/SAP/abap-to-json) as a TRM package. It is not maintained or endorsed by the authors of the project. The ABAP code is the one of the upstream tag [`v21`](https://github.com/SAP/abap-to-json/tree/v21), without changes.

The TRM version `21.0.0` is the upstream release `v21`, which matches patch level 21 of `/UI2/CL_JSON`.

## Requirements

SAP_BASIS 7.02 or higher.

On 7.02 and 7.31 the kernel must also support `CALL TRANSFORMATION id` for JSON (kernel patch 116, SAP Notes [1648418](https://launchpad.support.sap.com/#/notes/1648418) and [1650141](https://launchpad.support.sap.com/#/notes/1650141)). TRM can't check the kernel: without this support, strings with escaped characters may be deserialized as empty, with no error.

The upstream sources disagree on the minimum release: the README asks for SAP_BASIS 7.57 or higher to install with abapGit, the [documentation](https://github.com/SAP/abap-to-json/blob/v21/docs/basic.md#supported-sap_basis-releases) says the code was tested from 7.00. This package requires 7.02 because the code of this version uses syntax and a JSON transformation that 7.00 doesn't have.

## Install

```
trm install abap-to-json
```

## Usage

```abap
DATA: lt_flight TYPE STANDARD TABLE OF sflight,
      lv_json   TYPE string.

SELECT * FROM sflight INTO TABLE lt_flight.

lv_json = z_ui2_json=>serialize( data        = lt_flight
                                 pretty_name = z_ui2_json=>pretty_mode-camel_case ).

z_ui2_json=>deserialize( EXPORTING json        = lv_json
                                   pretty_name = z_ui2_json=>pretty_mode-camel_case
                         CHANGING  data        = lt_flight ).
```

## Documentation

- [Base usage](https://github.com/SAP/abap-to-json/blob/v21/docs/basic.md)
- [Advanced usage](https://github.com/SAP/abap-to-json/blob/v21/docs/advanced.md)
- [FAQ](https://github.com/SAP/abap-to-json/blob/v21/docs/faq.md)

## Support

Report bugs and requests about ABAP to JSON to the [upstream project](https://github.com/SAP/abap-to-json/issues). Report problems with this TRM package only (installation, missing objects) to its publisher.

## License

Apache License 2.0, Copyright 2013-2023 SAP SE or an SAP affiliate company and abap-to-json contributors. The original text is in the `LICENSE` file of this package. SAP's terms for calls to its APIs are in the upstream [REUSE.toml](https://github.com/SAP/abap-to-json/blob/v21/REUSE.toml).
