@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for Freight Unit'
@Metadata.ignorePropagatedAnnotations: true
@OData.publish: true
@ObjectModel.usageType.serviceQuality: #X
@ObjectModel.usageType.sizeCategory: #S
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
define view entity ZLOG_CDS_I_FREIGHT_UNIT
  as select from /scmtms/d_tordrf     as drf
    inner join   /scmtms/d_torrot     as rot  on drf.parent_key = rot.db_key
    inner join   /scmtms/d_torstp     as stp  on stp.parent_key = rot.db_key
    inner join   /scmtms/d_torstp     as stp2 on stp2.parent_key = rot.db_key
    cross join   ZLOG_CDS_I_TVARVC_FU as tvar
{
  key drf.btd_id     as InboundDelivery,
      rot.tor_id     as FreightUnit,
      rot.db_key     as DBKey,
      drf.parent_key as ParentKey,
      stp.log_locid  as DestinationLocation,
      stp2.log_locid as LoadingLocation
}
where
      drf.btd_tco       = tvar.DoctypeBt
  and rot.tor_cat       = tvar.TorCat
  and stp.stop_role     = tvar.StopRole
  and stp.stop_seq_pos  = tvar.StopSeqPos
  and stp2.stop_role    = tvar.LoadRole
  and stp2.stop_seq_pos = tvar.LoadSeqPos
