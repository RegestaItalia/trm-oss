# abap2UI5

Build UI5 apps purely in ABAP: one class is one app, with no JavaScript, OData or RAP.

> This is an unofficial redistribution of [abap2UI5/abap2UI5](https://github.com/abap2UI5/abap2UI5) as a TRM package. It is not maintained or endorsed by the authors of the project. The ABAP code is the one of the upstream tag [`1.153.0`](https://github.com/abap2UI5/abap2UI5/tree/1.153.0), without changes.

## Requirements

SAP_BASIS 7.50 or higher, on-premise or private cloud. Older releases and ABAP Cloud need other upstream editions (tags `1.153.0-702` and `1.153.0-cloud`), which are not in this package.

## Install

```
trm install abap2ui5
```

Then activate the ICF node `/sap/bc/z2ui5` (transaction `SICF`, *Activate Service*) and open `https://<host>:<port>/sap/bc/z2ui5`.

The constant `Z2UI5_IF_APP=>VERSION` says `1.152.0`: the upstream tag `1.153.0` was set one commit before the version number was raised. The code is the one of 1.153.0.

## Usage

```abap
CLASS zcl_my_app DEFINITION PUBLIC.
  PUBLIC SECTION.
    INTERFACES z2ui5_if_app.
ENDCLASS.

CLASS zcl_my_app IMPLEMENTATION.
  METHOD z2ui5_if_app~main.
    client->message_box_display( `Hello ABAP!` ).
  ENDMETHOD.
ENDCLASS.
```

Start it with `https://<host>:<port>/sap/bc/z2ui5?app_start=zcl_my_app`.

## Documentation

- [Documentation](https://abap2ui5.github.io/docs/)
- [Samples](https://github.com/abap2UI5/samples)

## Support

Report bugs and requests about abap2UI5 to the [upstream project](https://github.com/abap2UI5/abap2UI5/issues). Report problems with this TRM package only (installation, missing objects) to its publisher.

## License

MIT, Copyright (c) 2023 - present abap2UI5. The original text is in the `LICENSE` file of this package. Third-party components are listed in the `NOTICE` file.
