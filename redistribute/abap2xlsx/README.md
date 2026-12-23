# abap2xlsx

Read and generate Excel spreadsheets (`.xlsx`) with ABAP, without Excel on the client or the server.

> This is an unofficial redistribution of [abap2xlsx/abap2xlsx](https://github.com/abap2xlsx/abap2xlsx) as a TRM package. It is not maintained or endorsed by the authors of the project. The ABAP code is the one of the upstream tag [`v7.16.0`](https://github.com/abap2xlsx/abap2xlsx/tree/v7.16.0), without changes.

## Requirements

SAP_BASIS 7.02 or higher.

## Install

```
trm install abap2xlsx
```

The demo programs are not included: they are in a [separate repository](https://github.com/abap2xlsx/demos).

## Usage

```abap
DATA: lo_excel  TYPE REF TO zcl_excel,
      lo_sheet  TYPE REF TO zcl_excel_worksheet,
      lo_writer TYPE REF TO zif_excel_writer,
      lv_file   TYPE xstring.

CREATE OBJECT lo_excel.
lo_sheet = lo_excel->get_active_worksheet( ).
lo_sheet->set_cell( ip_column = 'B' ip_row = 2 ip_value = 'Hello world' ).

CREATE OBJECT lo_writer TYPE zcl_excel_writer_2007.
lv_file = lo_writer->write_file( lo_excel ). " content of the .xlsx file
```

The calls can raise `ZCX_EXCEL`.

## Documentation

- [Documentation](https://abap2xlsx.github.io/abap2xlsx/)
- [Demo programs](https://github.com/abap2xlsx/demos)

## Support

Report bugs and requests about abap2xlsx to the [upstream project](https://github.com/abap2xlsx/abap2xlsx/issues). Report problems with this TRM package only (installation, missing objects) to its publisher.

## License

Apache License 2.0, by the [abap2xlsx contributors](https://github.com/abap2xlsx/abap2xlsx/graphs/contributors). The original text is in the `LICENSE` file of this package.
