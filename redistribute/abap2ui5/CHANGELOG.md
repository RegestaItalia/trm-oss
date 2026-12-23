# Changelog

Changes of abap2UI5, taken from its [changelog.txt](https://github.com/abap2UI5/abap2UI5/blob/main/changelog.txt), which also has the earlier versions. The wording is the authors'.

## 1.153.0 - 2026-12-21

### Removed

- BREAKING: windowed tables are gone (window_bind_tab( ) and its types) - bind the rows on screen with _bind( ) and page in the app

### Changed

- check_hide_error_details reaches the frontend: a plain error dialog with Retry first and no developer tools; Retry is the primary action of every error dialog
- Routing: the app state is KEEP routing (`#/app/<CLASS>/<DRAFT>`), a link of the former format starts the app fresh; an embedded app without ownsPage no longer sends the host page's URL; a renamed installation gets a UI5 namespace of its own
- Performance: a bound SORTED/HASHED table of flat rows is serialized directly, fewer scans in model roundtrips, less JavaScript for bulk edits, clipboard copies and restored filters, about 17 KB less frontend on every page
- Deprecated, removed in a later release: z2ui5_cl_ui5_test ([#3185](https://github.com/abap2UI5/abap2UI5/issues/3185)), z2ui5.cc.ExcelBridge and NativeBridgeScan ([#3201](https://github.com/abap2UI5/abap2UI5/issues/3201)), the outbound HTTP client of z2ui5_cl_ui5_util_http ([#3202](https://github.com/abap2UI5/abap2UI5/issues/3202))

### Added

- Releases: every release is three tags - X.Y.Z, X.Y.Z-702 for 7.02 to 7.4x and, new, X.Y.Z-cloud for ABAP Cloud
- Content density: cs_event-set_content_density switches the page to cozy; z2ui5_if_ui5_monitor carries the request and response bodies; @abap2ui5/node-runtime adds registerClass( ) and outside( )
- Claude Code and Copilot plugin: /abap2ui5:show, /abap2ui5:from-mockup, /abap2ui5:debug, /abap2ui5:migrate and recorded flows

### Fixed

- Binding: row edits of a SORTED table keep the order, invalid dates and times and too long texts are refused (t_model_skipped), values behind a bound reference reach the browser; apps with a typed data reference run on a system again
- Roundtrip: a stateful session survives nav_app_call( ) and a failed stateful roundtrip is rolled back; fixes for FileUploader, message boxes, urlhelper, keyboard shortcuts, Ctrl+C on unbound tables and a click during a view rebuild
