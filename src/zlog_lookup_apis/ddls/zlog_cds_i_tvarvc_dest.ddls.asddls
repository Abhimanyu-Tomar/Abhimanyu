@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'TVARVC Config for Destination Lookup'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
  serviceQuality: #X,
  sizeCategory: #S,
  dataClass: #MIXED
}
/* Configuration table for destination type mapping (VLFKZ -> Destination).
   Maintain entries in TVARVC (or replace with your Z-config table):
     ZLOG_DEST_VLFKZ_A = A  (X-Store)
     ZLOG_DEST_VLFKZ_B = B  (DC / Logistica)
*/
define view entity ZLOG_CDS_I_TVARVC_DEST
  as select from tvarvc
{
  key name  as Name,
      type  as Type,
      numb  as Numb,
      low   as Low,
      high  as High
}
where name = 'ZLOG_DEST_VLFKZ_A'
   or name = 'ZLOG_DEST_VLFKZ_B'
