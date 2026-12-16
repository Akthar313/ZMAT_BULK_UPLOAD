CLASS zma_dmo_class DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zma_dmo_class IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA: ls_mat     TYPE zmat_matprice,
          lv_ts_long TYPE timestampl.

    GET TIME STAMP FIELD lv_ts_long.

    ls_mat = VALUE #( material = 'MAT001' plant = '1000' price = 100 currency = 'INR'
    created_at = lv_ts_long created_by = sy-uname last_changed_at = lv_ts_long ).

    MODIFY zmat_matprice FROM @ls_mat.
    COMMIT WORK.

  ENDMETHOD.

ENDCLASS.
