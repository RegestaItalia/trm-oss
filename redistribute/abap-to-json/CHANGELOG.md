# Changelog

Changes of ABAP to JSON, taken from its [version history](https://github.com/SAP/abap-to-json/blob/v21/docs/history.md), which also has the earlier versions. The wording is the authors'.

## 21.0.0 - 2025-06-02

Upstream release `v21`, patch level 21 of `/UI2/CL_JSON` (SAP Note [3568088](https://launchpad.support.sap.com/#/notes/3568088)).

### Fixed

- The wrong elementary type is used when generating data for REF TO data (TIMESTAMP instead of string)
- Attribute names created from table key values are not escaped/unescaped when using the ASSOC_ARRAYS option.
- Additional performance optimization for deserializing long strings with escaped characters. Because of the use of CALL TRANSFORMATION id for JSON, it requires kernel updates for SAP_BASIS 7.02 and 7.31 (SAP Notes 1648418 and 1650141).
