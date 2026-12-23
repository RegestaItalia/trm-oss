# Changelog

Changes of abap2xlsx, taken from the [release notes of v7.16.0](https://github.com/abap2xlsx/abap2xlsx/releases/tag/v7.16.0). The wording is the authors'. Earlier versions are in the [releases](https://github.com/abap2xlsx/abap2xlsx/releases).

## 7.16.0 - 2022-08-13

### Removed

- remove unused subpackage definition ([#1024](https://github.com/abap2xlsx/abap2xlsx/pull/1024) by AndreaBorgia-Abo)
- Remove apack ([#1029](https://github.com/abap2xlsx/abap2xlsx/pull/1029) by AndreaBorgia-Abo)

### Changed

- the demo programs are now kept in a [separate repository](https://github.com/abap2xlsx/demos); previously they were a subpackage of this project.
- ip_style TYPE any + add_new_style( io_clone_of = ) ([#929](https://github.com/abap2xlsx/abap2xlsx/pull/929) by sandraros)
- release7.15.0 ([#957](https://github.com/abap2xlsx/abap2xlsx/pull/957) by sandraros)
- screenshot with new URL of abap2xlsx project ([#967](https://github.com/abap2xlsx/abap2xlsx/pull/967) by sandraros)
- move folders to archive repository ([#991](https://github.com/abap2xlsx/abap2xlsx/pull/991) by sandraros)
- Refactor headings logic in BIND_TABLE ([#960](https://github.com/abap2xlsx/abap2xlsx/pull/960) by sandraros)
- Delete objects moved to abap2xlsx/demos repository ([#998](https://github.com/abap2xlsx/abap2xlsx/pull/998) by sandraros)
- Update abapGit-installation.md ([#1001](https://github.com/abap2xlsx/abap2xlsx/pull/1001) by AndreaBorgia-Abo)
- README about the demos repository ([#1005](https://github.com/abap2xlsx/abap2xlsx/pull/1005) by sandraros)
- finish moving demo-related files (delete from old) ([#1009](https://github.com/abap2xlsx/abap2xlsx/pull/1009) by AndreaBorgia-Abo)
- replace pass by value with pass by reference ([#1022](https://github.com/abap2xlsx/abap2xlsx/pull/1022) by gregorwolf)
- docs: add missing full stop ([#1023](https://github.com/abap2xlsx/abap2xlsx/pull/1023) by schmelto)
- Replace Pass by value with reference ([#1027](https://github.com/abap2xlsx/abap2xlsx/pull/1027) by pksingh78)
- ReplacePass by value with reference-1 ([#1028](https://github.com/abap2xlsx/abap2xlsx/pull/1028) by pksingh78)
- replace use of ixml_iid_element ([#1036](https://github.com/abap2xlsx/abap2xlsx/pull/1036) by larshp)
- replace use of DTEL FIELDNAME ([#1035](https://github.com/abap2xlsx/abap2xlsx/pull/1035) by larshp)
- update abaplint configuration ([#1033](https://github.com/abap2xlsx/abap2xlsx/pull/1033) by larshp)
- replace use of TABFDPOS ([#1034](https://github.com/abap2xlsx/abap2xlsx/pull/1034) by larshp)

### Added

- Add missing exception handling ([#974](https://github.com/abap2xlsx/abap2xlsx/pull/974) by aspeitkamp)
- comments support in reader, initial version ([#976](https://github.com/abap2xlsx/abap2xlsx/pull/976) by AndreaBorgia-Abo)
- zdemo_excel29 demo file from Web Repository ([#989](https://github.com/abap2xlsx/abap2xlsx/pull/989) by sandraros)
- Reader: custom paper height and width ([#984](https://github.com/abap2xlsx/abap2xlsx/pull/984) by sandraros)
- add steampunk linting setup ([#925](https://github.com/abap2xlsx/abap2xlsx/pull/925) by larshp)
- Create publishing-a-new-release.md ([#966](https://github.com/abap2xlsx/abap2xlsx/pull/966) by sandraros)
- Release 7.16.0 ([#1053](https://github.com/abap2xlsx/abap2xlsx/pull/1053) by AndreaBorgia-Abo)

### Fixed

- zdemo_excel20 shows old abap2xlsx URL ([#963](https://github.com/abap2xlsx/abap2xlsx/pull/963) by sandraros)
- Handle exceptions in demo programs ([#962](https://github.com/abap2xlsx/abap2xlsx/pull/962) by sandraros)
- remove CONDENSE from formulas ([#968](https://github.com/abap2xlsx/abap2xlsx/pull/968) by AndreaBorgia-Abo)
- Read XLSX from third-party providers (namespaces) ([#935](https://github.com/abap2xlsx/abap2xlsx/pull/935) by sandraros)
- Fix demo programs 3 and 33 ([#956](https://github.com/abap2xlsx/abap2xlsx/pull/956) by sandraros)
- GET_TABLE skip bottom empty rows ([#959](https://github.com/abap2xlsx/abap2xlsx/pull/959) by sandraros)
- BIND_TABLE incorrect table overlap check ([#964](https://github.com/abap2xlsx/abap2xlsx/pull/964) by sandraros)
- Reader called twice loses formatting ([#965](https://github.com/abap2xlsx/abap2xlsx/pull/965) by sandraros)
- Fix apack manifest 7.15.0 ([#975](https://github.com/abap2xlsx/abap2xlsx/pull/975) by sandraros)
- Fix set_cell overflow big value type int8 ([#979](https://github.com/abap2xlsx/abap2xlsx/pull/979) by sandraros)
- Fix FAQ link to TestMacro.xlsm ([#987](https://github.com/abap2xlsx/abap2xlsx/pull/987) by sandraros)
- SET_CELL use output length for conversion exits ([#982](https://github.com/abap2xlsx/abap2xlsx/pull/982) by sandraros)
- SET_CELL_FORMULA sets formula in wrong cell ([#961](https://github.com/abap2xlsx/abap2xlsx/pull/961) by sandraros)
- remove leftover int8 declaration ( fix #1007 ) ([#1008](https://github.com/abap2xlsx/abap2xlsx/pull/1008) by AndreaBorgia-Abo)
- Fix #1011 exception ZCX_EXCEL is not caught ([#1016](https://github.com/abap2xlsx/abap2xlsx/pull/1016) by gregorwolf)
- fixed column freeze error ([#1042](https://github.com/abap2xlsx/abap2xlsx/pull/1042) by bigld)
- endless loop in bind_table ([#1044](https://github.com/abap2xlsx/abap2xlsx/pull/1044) by sandraros)
- ZABAPGIT_STANDALONE instead of ZABAPGIT_FULL ([#1047](https://github.com/abap2xlsx/abap2xlsx/pull/1047) by sandraros)
- adopt default style when setting format for date / time ([#1025](https://github.com/abap2xlsx/abap2xlsx/pull/1025) by AndreaBorgia-Abo)
- enable 255 cell header with table binding ([#1051](https://github.com/abap2xlsx/abap2xlsx/pull/1051) by bigld)
