CLASS lhc_upload_i DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      keys REQUEST requested_authorizations FOR upload_i RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      REQUEST requested_authorizations FOR upload_i RESULT result.
    METHODS processupload FOR MODIFY
       keys FOR ACTION upload_i~processupload RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      keys REQUEST requested_features FOR upload_i RESULT result.

ENDCLASS.

CLASS lhc_upload_i IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD ProcessUpload.
    DATA: lt_matprice_create  TYPE TABLE FOR CREATE zma_r_matprice\\matprice_i,
          lt_uploadlog_create TYPE TABLE FOR CREATE zma_r_upload\_UploadLog,
          lt_excel_rows       TYPE STANDARD TABLE OF ty_excel_row WITH EMPTY KEY.
*Read the selected rows using the keys
    READ ENTITIES OF zma_r_upload IN LOCAL MODE
      ENTITY Upload_I
      FIELDS ( FileName MimeType FileContent )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_uploads)
      FAILED DATA(lt_fail).
*Loop at all the selected rows
    LOOP AT lt_uploads INTO DATA(ls_upload).
      DATA(lv_success_rows) = 0.
      DATA(lv_error_rows)   = 0.
      DATA(lv_total_rows) = 0.
      DATA(lv_error_flg) = abap_false.
      CLEAR: lt_matprice_create, lt_uploadlog_create, lt_excel_rows.
*Get the file binary content
      DATA(lo_document) = xco_cp_xlsx=>document->for_file_content( iv_file_content = ls_upload-FileContent ).
      DATA(lo_read_access) = lo_document->read_access( ).    					   "Get the read access to this doc
      DATA(lo_workbook) = lo_read_access->get_workbook( ).   					   "Gets the workbook of this document.
      DATA(lo_worksheet) = lo_workbook->worksheet->for_name( iv_name = 'Sheet1' ). "Gets the work sheet of the given name 'Sheet1'.

      IF lo_worksheet->exists( ) = abap_false.
        lv_error_flg = abap_true.
        APPEND VALUE #(
          %tky = ls_upload-%tky
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-information
            text     = 'Worksheet Sheet1 is missing. Invalid file.'
          )
        ) TO reported-upload_i.
      ELSE.
*Create a pattern to read columns A to D starting from row 2
        DATA(lo_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
                          )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
                          )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'D' )
                          )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 2 )
                          )->get_pattern( ).
*using the pattern created, read the excel file into internal table lt_excel_rows
        lo_worksheet->select( lo_pattern )->row_stream(
                      )->operation->write_to( REF #( lt_excel_rows )
                      )->set_value_transformation( xco_cp_xlsx_read_access=>value_transformation->string_value
                      )->if_xco_xlsx_ra_operation~execute( ).
*      ENDIF.
        IF lv_error_flg = abap_false
           AND lt_excel_rows IS INITIAL.

          lv_error_flg = abap_true.
          APPEND VALUE #(
            %tky = ls_upload-%tky
            %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-information
              text = 'Excel file is empty. No data found.'
            )
          ) TO reported-upload_i.

        ELSE.

          lv_total_rows = lines( lt_excel_rows ).
*Validate rows and update logs
          CLEAR lt_matprice_create.
          LOOP AT lt_excel_rows INTO DATA(ls_excel_row).
            IF ls_excel_row-material IS INITIAL "Validate rows has data
               OR ls_excel_row-plant IS INITIAL
               OR ls_excel_row-price IS INITIAL
               OR ls_excel_row-currency IS INITIAL.
              lv_error_rows += 1.
              APPEND VALUE #(
                %tky = ls_upload-%tky
                %target = VALUE #(
                  ( %cid      = |LOG_{ sy-tabix }|
                    RowNumber = sy-tabix + 1 "Excel data starts at row 2, while the internal table starts at index 1 hence +1
                    Material  = ls_excel_row-material
                    Plant     = ls_excel_row-plant
*                Price     = CONV #( ls_excel_row-price )
                    Currency  = ls_excel_row-currency
                    Status    = 'ERROR'
                    Message   = 'One or more mandatory fields are missing'
                     %control = VALUE #(
                                        RowNumber = if_abap_behv=>mk-on
                                        Material  = if_abap_behv=>mk-on
                                        Plant     = if_abap_behv=>mk-on
                                        Currency  = if_abap_behv=>mk-on
                                        Status    = if_abap_behv=>mk-on
                                        Message   = if_abap_behv=>mk-on
                                      )
                  )
                )
              ) TO lt_uploadlog_create.

              CONTINUE.
            ENDIF.

            TRY. "validate price is numeric
                DATA(lv_price) = CONV zmat_matprice-price( ls_excel_row-price ).
              CATCH cx_sy_conversion_no_number
                    cx_sy_conversion_overflow.
                lv_error_rows += 1.
                APPEND VALUE #(
                  %tky = ls_upload-%tky
                  %target = VALUE #(
                    ( %cid      = |LOG_{ sy-tabix }|
                      RowNumber = sy-tabix + 1 "Excel data starts at row 2, while the internal table starts at index 1 hence +1
                      Material  = ls_excel_row-material
                      Plant     = ls_excel_row-plant
                      Currency  = ls_excel_row-currency
                      Status    = 'ERROR'
                      Message   = 'Invalid price value'
                       %control = VALUE #(
                                            RowNumber = if_abap_behv=>mk-on
                                            Material  = if_abap_behv=>mk-on
                                            Plant     = if_abap_behv=>mk-on
                                            Currency  = if_abap_behv=>mk-on
                                            Status    = if_abap_behv=>mk-on
                                            Message   = if_abap_behv=>mk-on
                                          )
                    )
                  )
                ) TO lt_uploadlog_create.

                CONTINUE.
            ENDTRY.
            APPEND VALUE #( %cid     = |ROW_{ sy-tabix }|
                            Material = ls_excel_row-material
                            Plant    = ls_excel_row-plant
                            Price    = lv_price
                            Currency = ls_excel_row-currency
                            %control = VALUE #(
                                                Material = if_abap_behv=>mk-on
                                                Plant    = if_abap_behv=>mk-on
                                                Price    = if_abap_behv=>mk-on
                                                Currency = if_abap_behv=>mk-on
                                               )
                            ) TO lt_matprice_create.
          ENDLOOP.

          IF lt_matprice_create IS NOT INITIAL.
*Update table using RAP BO
            MODIFY ENTITIES OF zma_r_matprice
              ENTITY matprice_i
              CREATE FROM lt_matprice_create
              MAPPED DATA(lt_mapped)
              FAILED DATA(lt_failed)
              REPORTED DATA(lt_reported).

            lv_success_rows = lines( lt_matprice_create )
                              - lines( lt_failed-matprice_i ).

            lv_error_rows += lines( lt_failed-matprice_i ).

            LOOP AT lt_matprice_create INTO DATA(ls_matprice_create).
              IF NOT line_exists( lt_failed-matprice_i[ KEY cid COMPONENTS
                                                        %cid = ls_matprice_create-%cid ] ).
                CONTINUE.
              ENDIF.

              DATA(lv_create_message) = 'Material Price creation failed.'.

              DATA(ls_matprice_reported) = VALUE #( lt_reported-matprice_i[ KEY cid COMPONENTS
                                                                            %cid = ls_matprice_create-%cid ] OPTIONAL
              ).

              IF ls_matprice_reported-%msg IS BOUND.
                lv_create_message = ls_matprice_reported-%msg->if_message~get_text( ).
              ENDIF.

              APPEND VALUE #(
                %tky = ls_upload-%tky
                %target = VALUE #(
                  (
                    %cid      = |LOG_CREATE_{ sy-tabix }|
                    RowNumber = ls_matprice_create-%cid+4
                    Material  = ls_matprice_create-Material
                    Plant     = ls_matprice_create-Plant
                    Price     = ls_matprice_create-Price
                    Currency  = ls_matprice_create-Currency
                    Status    = 'ERROR'
                    Message   = lv_create_message

                    %control = VALUE #(
                      RowNumber = if_abap_behv=>mk-on
                      Material  = if_abap_behv=>mk-on
                      Plant     = if_abap_behv=>mk-on
                      Price     = if_abap_behv=>mk-on
                      Currency  = if_abap_behv=>mk-on
                      Status    = if_abap_behv=>mk-on
                      Message   = if_abap_behv=>mk-on
                    )
                  )
                )
              ) TO lt_uploadlog_create.

            ENDLOOP.
          ENDIF.
*Create child LOG records for this upload
          IF lt_uploadlog_create IS NOT INITIAL.

            " Read existing upload logs
            READ ENTITIES OF zma_r_upload IN LOCAL MODE
              ENTITY Upload_I BY \_UploadLog
              ALL FIELDS
              WITH VALUE #(
                ( %tky = ls_upload-%tky )
              )
              RESULT DATA(lt_old_logs).

            " Delete old logs only when new logs exist
            IF lt_old_logs IS NOT INITIAL.
              MODIFY ENTITIES OF zma_r_upload IN LOCAL MODE
                ENTITY UploadLog_I
                DELETE FROM VALUE #(
                  FOR ls_old_log IN lt_old_logs
                  ( %tky = ls_old_log-%tky )
                )
                FAILED DATA(lt_old_logs_failed)
                REPORTED DATA(lt_old_logs_reported).

            ENDIF.

            MODIFY ENTITIES OF zma_r_upload IN LOCAL MODE
              ENTITY Upload_I
              CREATE BY \_UploadLog
              FROM lt_uploadlog_create
              MAPPED DATA(lt_log_mapped)
              FAILED DATA(lt_log_failed)
              REPORTED DATA(lt_log_reported).
          ENDIF.
        ENDIF.
      ENDIF.

*Update the logs
      MODIFY ENTITIES OF zma_r_upload IN LOCAL MODE
        ENTITY Upload_I
        UPDATE FIELDS (
          Status
          TotalRows
          SuccessRows
          ErrorRows
        )
        WITH VALUE #(
          (
            %tky        = ls_upload-%tky
            Status      = COND #(
                            WHEN lv_error_flg = abap_true
                            THEN 'FAILED'
                            WHEN lv_error_rows = 0
                            THEN 'COMPLETED'
                            ELSE 'COMPLETED_WITH_ERROR'
                          )
            TotalRows   = lv_total_rows
            SuccessRows = lv_success_rows
            ErrorRows   = lv_error_rows
          )
        )
        FAILED DATA(lt_upload_update_failed)
        REPORTED DATA(lt_upload_update_reported).
    ENDLOOP.

*Read the updated values and fill result itab to display refreshed data
    READ ENTITIES OF zma_r_upload IN LOCAL MODE
      ENTITY Upload_I
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_updated_uploads).

    result = VALUE #( FOR ls_updated_upload IN lt_updated_uploads
                      ( %tky   = ls_updated_upload-%tky
                        %param = ls_updated_upload )
                    ).

  ENDMETHOD.

  METHOD get_instance_features.

    READ ENTITIES OF zma_r_upload IN LOCAL MODE
      ENTITY Upload_I
      FIELDS ( FileContent Status )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_uploads).

    result = VALUE #(
      FOR ls_upload IN lt_uploads
      (
        %tky = ls_upload-%tky
        %field-FileName =
          COND #(
            WHEN ls_upload-Status = 'COMPLETED'
            THEN if_abap_behv=>fc-f-read_only
            ELSE if_abap_behv=>fc-f-unrestricted
          )

        %field-MimeType =
          COND #(
            WHEN ls_upload-Status = 'COMPLETED'
            THEN if_abap_behv=>fc-f-read_only
            ELSE if_abap_behv=>fc-f-unrestricted
          )

        %field-FileContent =
          COND #(
            WHEN ls_upload-Status = 'COMPLETED'
            THEN if_abap_behv=>fc-f-read_only
            ELSE if_abap_behv=>fc-f-unrestricted
          )

        %action-ProcessUpload =
          COND #(
            WHEN ls_upload-Status = 'COMPLETED'
            OR ls_upload-FileContent IS INITIAL
            THEN if_abap_behv=>fc-o-disabled
            ELSE if_abap_behv=>fc-o-enabled
          )
 %update =
  COND #(
    WHEN ls_upload-Status = 'COMPLETED'
    THEN if_abap_behv=>fc-o-disabled
    ELSE if_abap_behv=>fc-o-enabled
  )
)
).

  ENDMETHOD.

ENDCLASS.
