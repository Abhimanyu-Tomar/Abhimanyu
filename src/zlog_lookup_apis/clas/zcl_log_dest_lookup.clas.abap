*&---------------------------------------------------------------------*
*& Sample consumer for Destination lookup by Consignee / Plant
*&---------------------------------------------------------------------*
*& Use from BTP mapping or ABAP enrichment before TM TOR request.
*&---------------------------------------------------------------------*
CLASS zcl_log_dest_lookup DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_destination,
             consignee_id             TYPE char40,
             plant_code               TYPE werks_d,
             plant_category           TYPE vlfkz,
             destination_type         TYPE char10,
             destination_description  TYPE char40,
           END OF ty_destination.

    "! Derive plant = last 4 chars of consignee and resolve destination
    CLASS-METHODS get_destination_by_consignee
      IMPORTING iv_consignee       TYPE clike
      RETURNING VALUE(rs_result)   TYPE ty_destination.

    "! Resolve destination when plant is already known (BTP truncated)
    CLASS-METHODS get_destination_by_plant
      IMPORTING iv_plant           TYPE werks_d
      RETURNING VALUE(rs_result)   TYPE ty_destination.

  PROTECTED SECTION.
  PRIVATE SECTION.
    CLASS-METHODS map_vlfkz
      IMPORTING iv_vlfkz           TYPE vlfkz
      EXPORTING ev_type            TYPE char10
                ev_description     TYPE char40.
ENDCLASS.

CLASS zcl_log_dest_lookup IMPLEMENTATION.

  METHOD get_destination_by_consignee.
    DATA(lv_consignee) = CONV char40( iv_consignee ).
    DATA(lv_plant) = CONV werks_d( substring( val = condense( lv_consignee )
                                              off = strlen( condense( lv_consignee ) ) - 4
                                              len = 4 ) ).

    rs_result = get_destination_by_plant( lv_plant ).
    rs_result-consignee_id = lv_consignee.
  ENDMETHOD.

  METHOD get_destination_by_plant.
    rs_result-plant_code = iv_plant.

    SELECT SINGLE werks, vlfkz
      FROM zlog_cds_i_dest_by_plant
      WHERE plantcode = @iv_plant
      INTO (@rs_result-plant_code, @rs_result-plant_category).

    IF sy-subrc <> 0.
      CLEAR rs_result-destination_type.
      rs_result-destination_description = 'UNKNOWN'.
      RETURN.
    ENDIF.

    map_vlfkz(
      EXPORTING iv_vlfkz       = rs_result-plant_category
      IMPORTING ev_type        = rs_result-destination_type
                ev_description = rs_result-destination_description ).
  ENDMETHOD.

  METHOD map_vlfkz.
    CASE iv_vlfkz.
      WHEN 'A'.
        ev_type = 'X-Store'.
        ev_description = 'X-Store'.
      WHEN 'B'.
        ev_type = 'DC'.
        ev_description = 'DC (Logistica)'.
      WHEN OTHERS.
        CLEAR ev_type.
        ev_description = 'UNKNOWN'.
    ENDCASE.
  ENDMETHOD.

ENDCLASS.
