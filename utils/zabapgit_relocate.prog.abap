REPORT zabapgit_relocate LINE-SIZE 200.
*----------------------------------------------------------------------*
* Moves a local package tree ($ABAPGIT) to a transportable one
* (ZABAPGIT) and records packages and objects in a workbench request.
*
* - every package keeps name (only the root prefix changes), description
*   and position in the hierarchy; the new root has no parent, because a
*   transportable package cannot stay below $TMP
* - each object is committed on its own: after an error the program can
*   be started again and continues with what is still in the old tree
* - the emptied source packages are not deleted
*----------------------------------------------------------------------*

TYPES: BEGIN OF ty_package,
         source     TYPE tdevc-devclass,
         target     TYPE tdevc-devclass,
         parent     TYPE tdevc-parentcl,
         ctext      TYPE tdevct-ctext,
         masterlang TYPE tadir-masterlang,
         author     TYPE tdevc-as4user,
         component  TYPE tdevc-component,
         exists     TYPE c LENGTH 1,
         objects    TYPE i,
       END OF ty_package.

TYPES: BEGIN OF ty_object,
         pgmid    TYPE tadir-pgmid,
         object   TYPE tadir-object,
         obj_name TYPE tadir-obj_name,
         devclass TYPE tadir-devclass,
       END OF ty_object.

DATA: gt_packages TYPE STANDARD TABLE OF ty_package WITH DEFAULT KEY,
      gt_objects  TYPE STANDARD TABLE OF ty_object WITH DEFAULT KEY,
      gv_errors   TYPE i,
      gv_created  TYPE i,
      gv_moved    TYPE i.

PARAMETERS: p_source TYPE tdevc-devclass DEFAULT '$ABAPGIT' OBLIGATORY,
            p_target TYPE tdevc-devclass DEFAULT 'ZABAPGIT' OBLIGATORY,
            p_trkorr TYPE e070-trkorr OBLIGATORY,
            p_layer  TYPE tdevc-pdevclass DEFAULT 'ZA4H' OBLIGATORY,
            p_dlvun  TYPE tdevc-dlvunit DEFAULT 'HOME' OBLIGATORY,
            p_test   AS CHECKBOX DEFAULT 'X'.

START-OF-SELECTION.
  PERFORM check_request.
  IF gv_errors = 0.
    PERFORM read_packages.
  ENDIF.
  IF gv_errors = 0.
    PERFORM read_objects.
    PERFORM check_targets.
    " relocated by an earlier run: not needed in the request again
    DELETE gt_packages WHERE exists = 'X' AND objects = 0
                         AND source <> p_source.
  ENDIF.
  IF gv_errors > 0.
    WRITE: / 'Checks failed, nothing was changed.' COLOR COL_NEGATIVE.
  ELSEIF p_test = 'X'.
    PERFORM show_plan.
  ELSE.
    PERFORM create_packages.
    IF gv_errors = 0.
      PERFORM move_objects.
    ENDIF.
    PERFORM verify.
  ENDIF.

*&---------------------------------------------------------------------*
*& The request must be a modifiable workbench request
*&---------------------------------------------------------------------*
FORM check_request.
  DATA: lv_function TYPE e070-trfunction,
        lv_status   TYPE e070-trstatus.

  SELECT SINGLE trfunction trstatus FROM e070
    INTO (lv_function, lv_status)
    WHERE trkorr = p_trkorr.
  IF sy-subrc <> 0.
    PERFORM log_error USING p_trkorr 'Request does not exist'.
  ELSEIF lv_function <> 'K'.
    PERFORM log_error USING p_trkorr 'Not a workbench request'.
  ELSEIF lv_status <> 'D'.
    PERFORM log_error USING p_trkorr 'Request is not modifiable'.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*& Source tree, parents always before their subpackages
*&---------------------------------------------------------------------*
FORM read_packages.
  DATA: lt_children  TYPE STANDARD TABLE OF tdevc-devclass WITH DEFAULT KEY,
        lv_child     TYPE tdevc-devclass,
        lv_no_parent TYPE tdevc-parentcl,
        ls_package   TYPE ty_package,
        ls_parent    TYPE ty_package,
        lv_index     TYPE i.

  PERFORM read_package USING p_source lv_no_parent CHANGING ls_package.
  IF gv_errors > 0.
    RETURN.
  ENDIF.
  APPEND ls_package TO gt_packages.

  lv_index = 1.
  DO.
    READ TABLE gt_packages INTO ls_parent INDEX lv_index.
    IF sy-subrc <> 0.
      EXIT.
    ENDIF.
    CLEAR lt_children.
    SELECT devclass FROM tdevc INTO TABLE lt_children
      WHERE parentcl = ls_parent-source.
    SORT lt_children.
    LOOP AT lt_children INTO lv_child.
      READ TABLE gt_packages TRANSPORTING NO FIELDS
        WITH KEY source = lv_child.
      IF sy-subrc = 0.
        PERFORM log_error USING lv_child 'Cycle in the package hierarchy'.
        RETURN.
      ENDIF.
      PERFORM read_package USING lv_child ls_parent-target
                           CHANGING ls_package.
      APPEND ls_package TO gt_packages.
    ENDLOOP.
    lv_index = lv_index + 1.
  ENDDO.
ENDFORM.

*&---------------------------------------------------------------------*
*& Attributes of one source package and its new name
*&---------------------------------------------------------------------*
FORM read_package USING    iv_source  TYPE tdevc-devclass
                           iv_parent  TYPE tdevc-parentcl
                  CHANGING cs_package TYPE ty_package.
  DATA: lv_length TYPE i,
        lv_total  TYPE i,
        lv_suffix TYPE tdevc-devclass.

  CLEAR cs_package.
  cs_package-source = iv_source.
  cs_package-parent = iv_parent.

  SELECT SINGLE as4user component FROM tdevc
    INTO (cs_package-author, cs_package-component)
    WHERE devclass = iv_source.
  IF sy-subrc <> 0.
    PERFORM log_error USING iv_source 'Package does not exist'.
    RETURN.
  ENDIF.

  lv_length = strlen( p_source ).
  IF iv_source(lv_length) <> p_source.
    PERFORM log_error USING iv_source 'Name does not start with the source root'.
    RETURN.
  ENDIF.
  IF iv_source <> p_source.
    lv_suffix = iv_source+lv_length.
  ENDIF.
  lv_total = strlen( p_target ).
  lv_length = strlen( lv_suffix ).
  lv_total = lv_total + lv_length.
  IF lv_total > 30.
    PERFORM log_error USING iv_source 'New package name is too long'.
    RETURN.
  ENDIF.
  CONCATENATE p_target lv_suffix INTO cs_package-target.

  " logon language first, then English, then any language
  cs_package-masterlang = sy-langu.
  SELECT SINGLE ctext FROM tdevct INTO cs_package-ctext
    WHERE devclass = iv_source AND spras = sy-langu.
  IF sy-subrc <> 0.
    cs_package-masterlang = 'E'.
    SELECT SINGLE ctext FROM tdevct INTO cs_package-ctext
      WHERE devclass = iv_source AND spras = 'E'.
    IF sy-subrc <> 0.
      SELECT SINGLE spras ctext FROM tdevct
        INTO (cs_package-masterlang, cs_package-ctext)
        WHERE devclass = iv_source.                     "#EC CI_NOORDER
    ENDIF.
  ENDIF.
  IF cs_package-ctext IS INITIAL.
    PERFORM log_error USING iv_source 'Package has no description'.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*& Objects of all source packages
*&---------------------------------------------------------------------*
FORM read_objects.
  DATA: lt_tables  TYPE STANDARD TABLE OF ty_object WITH DEFAULT KEY,
        ls_object  TYPE ty_object,
        ls_package TYPE ty_package,
        lv_pattern TYPE tadir-obj_name,
        lv_enqu    TYPE dd25l-viewname,
        lv_name    TYPE tadir-obj_name,
        lv_index   TYPE i,
        lv_count   TYPE i.
  FIELD-SYMBOLS <ls_package> TYPE ty_package.

  LOOP AT gt_packages ASSIGNING <ls_package>.
    lv_index = lines( gt_objects ).
    SELECT pgmid object obj_name devclass FROM tadir
      APPENDING TABLE gt_objects
      WHERE devclass = <ls_package>-source
        AND pgmid    = 'R3TR'
        AND object  <> 'DEVC'.
    lv_count = lines( gt_objects ).
    <ls_package>-objects = lv_count - lv_index.
  ENDLOOP.

  " abapGit generates its tables in $TMP, outside of its package tree: the
  " ones named like the target root go to the root package
  CONCATENATE p_target '%' INTO lv_pattern.
  SELECT pgmid object obj_name devclass FROM tadir
    INTO TABLE lt_tables
    WHERE pgmid    = 'R3TR'
      AND object   = 'TABL'
      AND devclass = '$TMP'
      AND obj_name LIKE lv_pattern.
  LOOP AT lt_tables INTO ls_object.
    APPEND ls_object TO gt_objects.
    WRITE: / 'From $TMP to the root package:', ls_object-object, ls_object-obj_name.
  ENDLOOP.

  " lock objects of all relocated tables, also of the ones moved before
  LOOP AT gt_objects INTO ls_object WHERE object = 'TABL'.
    READ TABLE lt_tables TRANSPORTING NO FIELDS
      WITH KEY obj_name = ls_object-obj_name.
    IF sy-subrc <> 0.
      APPEND ls_object TO lt_tables.
    ENDIF.
  ENDLOOP.
  LOOP AT gt_packages INTO ls_package.
    SELECT pgmid object obj_name devclass FROM tadir
      APPENDING TABLE lt_tables
      WHERE devclass = ls_package-target
        AND pgmid    = 'R3TR'
        AND object   = 'TABL'.
  ENDLOOP.
  LOOP AT lt_tables INTO ls_object.
    SELECT viewname FROM dd25l INTO lv_enqu
      WHERE as4local = 'A'
        AND aggtype  = 'E'
        AND roottab  = ls_object-obj_name.
      lv_name = lv_enqu.
      SELECT SINGLE pgmid object obj_name devclass FROM tadir
        INTO ls_object
        WHERE pgmid    = 'R3TR'
          AND object   = 'ENQU'
          AND obj_name = lv_name
          AND devclass = '$TMP'.
      IF sy-subrc = 0.
        APPEND ls_object TO gt_objects.
        WRITE: / 'From $TMP to the root package:', ls_object-object, ls_object-obj_name.
      ENDIF.
    ENDSELECT.
  ENDLOOP.
ENDFORM.

*&---------------------------------------------------------------------*
*& A target package that is already there must fit in the hierarchy
*&---------------------------------------------------------------------*
FORM check_targets.
  DATA: lv_parent TYPE tdevc-parentcl,
        lv_layer  TYPE tdevc-pdevclass.
  FIELD-SYMBOLS <ls_package> TYPE ty_package.

  LOOP AT gt_packages ASSIGNING <ls_package>.
    SELECT SINGLE parentcl pdevclass FROM tdevc
      INTO (lv_parent, lv_layer)
      WHERE devclass = <ls_package>-target.
    IF sy-subrc = 0.
      <ls_package>-exists = 'X'.
      IF lv_parent <> <ls_package>-parent.
        PERFORM log_error USING <ls_package>-target 'Exists with another parent'.
      ENDIF.
      IF lv_layer <> p_layer.
        PERFORM log_error USING <ls_package>-target 'Exists with another transport layer'.
      ENDIF.
    ENDIF.
  ENDLOOP.
ENDFORM.

*&---------------------------------------------------------------------*
*& Test run
*&---------------------------------------------------------------------*
FORM show_plan.
  DATA: ls_package TYPE ty_package,
        lv_lines   TYPE i.

  WRITE: / 'TEST RUN, nothing was changed.' COLOR COL_TOTAL.
  WRITE: / 'Request:', p_trkorr.
  lv_lines = lines( gt_packages ).
  WRITE: / 'Packages:', lv_lines.
  lv_lines = lines( gt_objects ).
  WRITE: / 'Objects: ', lv_lines.
  SKIP.
  WRITE: / 'Source' COLOR COL_HEADING, 32 'Target' COLOR COL_HEADING,
           63 'Parent' COLOR COL_HEADING, 94 'Objects' COLOR COL_HEADING,
           106 'New' COLOR COL_HEADING, 111 'Description' COLOR COL_HEADING.
  LOOP AT gt_packages INTO ls_package.
    WRITE: / ls_package-source, 32 ls_package-target,
             63 ls_package-parent, 94 ls_package-objects.
    IF ls_package-exists = space.
      WRITE 106 'yes'.
    ELSE.
      WRITE 106 'no'.
    ENDIF.
    WRITE 111 ls_package-ctext.
  ENDLOOP.
ENDFORM.

*&---------------------------------------------------------------------*
*& Creates the target tree. The first error stops it: the subpackages
*& need their parent
*&---------------------------------------------------------------------*
FORM create_packages.
  DATA: ls_package TYPE ty_package,
        lv_name    TYPE tadir-obj_name,
        lv_ok      TYPE c LENGTH 1.

  LOOP AT gt_packages INTO ls_package.
    PERFORM progress USING 'Creating package' ls_package-target.
    IF ls_package-exists = space.
      PERFORM create_package USING ls_package CHANGING lv_ok.
    ELSE.
      " left by an earlier run: make sure that it is in the request
      lv_name = ls_package-target.
      PERFORM record USING 'DEVC' lv_name ls_package-target CHANGING lv_ok.
    ENDIF.
    IF lv_ok = space.
      ROLLBACK WORK.
      RETURN.
    ENDIF.
    COMMIT WORK AND WAIT.
    IF ls_package-exists = space.
      gv_created = gv_created + 1.
    ENDIF.
  ENDLOOP.
ENDFORM.

*&---------------------------------------------------------------------*
FORM create_package USING    is_package TYPE ty_package
                    CHANGING cv_ok      TYPE c.
  DATA: ls_data    TYPE scompkdtln,
        li_package TYPE REF TO if_package,
        lv_message TYPE string.

  CLEAR cv_ok.
  ls_data-devclass   = is_package-target.
  ls_data-ctext      = is_package-ctext.
  ls_data-parentcl   = is_package-parent.
  ls_data-component  = is_package-component.
  ls_data-as4user    = is_package-author.
  ls_data-masterlang = is_package-masterlang.
  ls_data-language   = is_package-masterlang.
  ls_data-dlvunit    = p_dlvun.
  ls_data-pdevclass  = p_layer.
  ls_data-korrflag   = 'X'.

  CALL METHOD cl_package_factory=>create_new_package
    EXPORTING
      i_reuse_deleted_object = 'X'
      i_suppress_dialog      = 'X'
    IMPORTING
      e_package              = li_package
    CHANGING
      c_package_data         = ls_data
    EXCEPTIONS
      OTHERS                 = 1.
  IF sy-subrc <> 0.
    PERFORM system_message CHANGING lv_message.
    PERFORM log_error USING is_package-target lv_message.
    RETURN.
  ENDIF.

  CALL METHOD li_package->save
    EXPORTING
      i_transport_request = p_trkorr
      i_suppress_dialog   = 'X'
    EXCEPTIONS
      OTHERS              = 1.
  IF sy-subrc <> 0.
    PERFORM system_message CHANGING lv_message.
    PERFORM log_error USING is_package-target lv_message.
    " otherwise the unsaved package stays in the memory of the session
    CALL METHOD li_package->delete
      EXCEPTIONS
        OTHERS = 0.
    RETURN.
  ENDIF.

  " releases the lock of the package
  CALL METHOD li_package->set_changeable
    EXPORTING
      i_changeable      = space
      i_suppress_dialog = 'X'
    EXCEPTIONS
      OTHERS            = 0.
  cv_ok = 'X'.
ENDFORM.

*&---------------------------------------------------------------------*
*& Moves the objects one by one: an error does not stop the others
*&---------------------------------------------------------------------*
FORM move_objects.
  DATA: ls_object  TYPE ty_object,
        ls_package TYPE ty_package,
        lv_ok      TYPE c LENGTH 1.

  LOOP AT gt_objects INTO ls_object.
    READ TABLE gt_packages INTO ls_package
      WITH KEY source = ls_object-devclass.
    IF sy-subrc <> 0.
      " object of $TMP
      ls_package-target = p_target.
    ENDIF.
    PERFORM progress USING ls_object-object ls_object-obj_name.

    " the package first: CTS records nothing for an object of a local package
    PERFORM set_package USING ls_object ls_package-target CHANGING lv_ok.
    IF lv_ok = 'X'.
      PERFORM record USING ls_object-object ls_object-obj_name
                           ls_package-target
                     CHANGING lv_ok.
    ENDIF.

    IF lv_ok = 'X'.
      COMMIT WORK AND WAIT.
      gv_moved = gv_moved + 1.
    ELSE.
      ROLLBACK WORK.
      PERFORM restore_package USING ls_object.
    ENDIF.
  ENDLOOP.
ENDFORM.

*&---------------------------------------------------------------------*
FORM set_package USING    is_object   TYPE ty_object
                          iv_devclass TYPE tdevc-devclass
                 CHANGING cv_ok       TYPE c.
  DATA: lv_message TYPE string,
        lv_text    TYPE string,
        lv_no_gen  TYPE c LENGTH 1.

  CLEAR cv_ok.
  " the objects of $TMP are flagged as generated: CTS may refuse to record them
  IF is_object-devclass = '$TMP' AND iv_devclass <> '$TMP'.
    lv_no_gen = 'X'.
  ENDIF.
  CALL FUNCTION 'TR_TADIR_INTERFACE'
    EXPORTING
      wi_test_modus     = space
      wi_tadir_pgmid    = is_object-pgmid
      wi_tadir_object   = is_object-object
      wi_tadir_obj_name = is_object-obj_name
      wi_tadir_devclass = iv_devclass
      wi_remove_genflag = lv_no_gen
    EXCEPTIONS
      OTHERS            = 1.
  IF sy-subrc = 0.
    cv_ok = 'X'.
  ELSE.
    PERFORM system_message CHANGING lv_message.
    CONCATENATE is_object-object is_object-obj_name INTO lv_text
      SEPARATED BY space.
    PERFORM log_error USING lv_text lv_message.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*& Undoes a package change that was committed by a called function
*&---------------------------------------------------------------------*
FORM restore_package USING is_object TYPE ty_object.
  DATA: lv_devclass TYPE tadir-devclass,
        lv_ok       TYPE c LENGTH 1.

  SELECT SINGLE devclass FROM tadir INTO lv_devclass
    WHERE pgmid    = is_object-pgmid
      AND object   = is_object-object
      AND obj_name = is_object-obj_name.
  IF sy-subrc = 0 AND lv_devclass <> is_object-devclass.
    PERFORM set_package USING is_object is_object-devclass CHANGING lv_ok.
    IF lv_ok = 'X'.
      COMMIT WORK AND WAIT.
    ELSE.
      ROLLBACK WORK.
    ENDIF.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*& Records the whole object (R3TR) in the request
*&---------------------------------------------------------------------*
FORM record USING    iv_object   TYPE tadir-object
                     iv_obj_name TYPE tadir-obj_name
                     iv_devclass TYPE tdevc-devclass
            CHANGING cv_ok       TYPE c.
  DATA: lv_order   TYPE e070-trkorr,
        lv_message TYPE string,
        lv_text    TYPE string.

  CLEAR cv_ok.
  CONCATENATE iv_object iv_obj_name INTO lv_text SEPARATED BY space.
  CALL FUNCTION 'RS_CORR_INSERT'
    EXPORTING
      object              = iv_obj_name
      object_class        = iv_object
      global_lock         = 'X'
      devclass            = iv_devclass
      korrnum             = p_trkorr
      suppress_dialog     = 'X'
    IMPORTING
      ordernum            = lv_order
    EXCEPTIONS
      cancelled           = 1
      permission_failure  = 2
      unknown_objectclass = 3
      OTHERS              = 4.
  IF sy-subrc <> 0.
    PERFORM system_message CHANGING lv_message.
    PERFORM log_error USING lv_text lv_message.
  ELSEIF lv_order <> p_trkorr.
    CONCATENATE 'Not recorded in the request, but in:' lv_order
      INTO lv_message SEPARATED BY space.
    PERFORM log_error USING lv_text lv_message.
  ELSE.
    cv_ok = 'X'.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*& Compares the result on the database with the plan
*&---------------------------------------------------------------------*
FORM verify.
  DATA: ls_package TYPE ty_package,
        ls_object  TYPE ty_object,
        lt_entries TYPE STANDARD TABLE OF e071 WITH DEFAULT KEY,
        lv_task    TYPE e070-trkorr,
        lv_parent  TYPE tdevc-parentcl,
        lv_ctext   TYPE tdevct-ctext,
        lv_name    TYPE tadir-obj_name,
        lv_count   TYPE i,
        lv_left    TYPE i.

  SELECT trkorr FROM e070 INTO lv_task
    WHERE trkorr = p_trkorr OR strkorr = p_trkorr.
    SELECT * FROM e071 APPENDING TABLE lt_entries WHERE trkorr = lv_task.
  ENDSELECT.

  LOOP AT gt_packages INTO ls_package.
    SELECT SINGLE parentcl FROM tdevc INTO lv_parent
      WHERE devclass = ls_package-target.
    IF sy-subrc <> 0.
      PERFORM log_error USING ls_package-target 'Verify: package is missing'.
      CONTINUE.
    ENDIF.
    IF lv_parent <> ls_package-parent.
      PERFORM log_error USING ls_package-target 'Verify: wrong parent'.
    ENDIF.
    CLEAR lv_ctext.
    SELECT SINGLE ctext FROM tdevct INTO lv_ctext
      WHERE devclass = ls_package-target AND spras = ls_package-masterlang.
    IF lv_ctext <> ls_package-ctext.
      PERFORM log_error USING ls_package-target 'Verify: wrong description'.
    ENDIF.
    lv_name = ls_package-target.
    PERFORM verify_entry TABLES lt_entries USING 'DEVC' lv_name.

    SELECT COUNT(*) FROM tadir INTO lv_count
      WHERE devclass = ls_package-source AND pgmid = 'R3TR'
        AND object <> 'DEVC'.
    lv_left = lv_left + lv_count.
  ENDLOOP.

  LOOP AT gt_objects INTO ls_object.
    PERFORM verify_entry TABLES lt_entries
                         USING ls_object-object ls_object-obj_name.
  ENDLOOP.

  SKIP.
  WRITE: / 'Packages created:            ', gv_created.
  WRITE: / 'Objects moved:               ', gv_moved.
  WRITE: / 'Objects left in the old tree:', lv_left.
  WRITE: / 'Errors:                      ', gv_errors.
  IF gv_errors = 0 AND lv_left = 0.
    WRITE: / 'Relocation completed.' COLOR COL_POSITIVE.
  ELSE.
    WRITE: / 'Not complete: solve the errors and start the program again.' COLOR COL_NEGATIVE.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
FORM verify_entry TABLES it_entries  STRUCTURE e071
                  USING  iv_object   TYPE tadir-object
                         iv_obj_name TYPE tadir-obj_name.
  DATA lv_text TYPE string.

  READ TABLE it_entries TRANSPORTING NO FIELDS
    WITH KEY pgmid = 'R3TR' object = iv_object obj_name = iv_obj_name.
  IF sy-subrc <> 0.
    CONCATENATE iv_object iv_obj_name INTO lv_text SEPARATED BY space.
    PERFORM log_error USING lv_text 'Verify: not in the request'.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
FORM progress USING iv_action TYPE csequence
                    iv_name   TYPE csequence.
  DATA lv_text TYPE c LENGTH 100.

  CONCATENATE iv_action iv_name INTO lv_text SEPARATED BY space.
  CALL FUNCTION 'SAPGUI_PROGRESS_INDICATOR'
    EXPORTING
      text = lv_text.
ENDFORM.

*&---------------------------------------------------------------------*
FORM system_message CHANGING cv_message TYPE string.
  IF sy-msgid IS INITIAL.
    cv_message = 'Unknown error'.
  ELSE.
    MESSAGE ID sy-msgid TYPE 'S' NUMBER sy-msgno
      WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4 INTO cv_message.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
FORM log_error USING iv_object TYPE csequence
                     iv_text   TYPE csequence.
  gv_errors = gv_errors + 1.
  WRITE: / 'Error' COLOR COL_NEGATIVE, iv_object, iv_text.
ENDFORM.