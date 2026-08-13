@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'TVARVC Config for Freight Unit Lookup'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
  serviceQuality: #X,
  sizeCategory: #S,
  dataClass: #MIXED
}
/* Maintain TVARVC parameters used by ZLOG_CDS_I_FREIGHT_UNIT.
   Adjust NAME filters / field mapping to match your system config.
   Typical keys (example):
     ZLOG_FU_DOCTYPE_BT, ZLOG_FU_TOR_CAT,
     ZLOG_FU_STOP_ROLE, ZLOG_FU_STOP_SEQ_POS,
     ZLOG_FU_LOAD_ROLE, ZLOG_FU_LOAD_SEQ_POS
*/
define view entity ZLOG_CDS_I_TVARVC_FU
  as select from tvarvc as a
    left outer join tvarvc as b on b.name = 'ZLOG_FU_TOR_CAT' and b.type = 'P'
    left outer join tvarvc as c on c.name = 'ZLOG_FU_STOP_ROLE' and c.type = 'P'
    left outer join tvarvc as d on d.name = 'ZLOG_FU_STOP_SEQ_POS' and d.type = 'P'
    left outer join tvarvc as e on e.name = 'ZLOG_FU_LOAD_ROLE' and e.type = 'P'
    left outer join tvarvc as f on f.name = 'ZLOG_FU_LOAD_SEQ_POS' and f.type = 'P'
{
  key a.low  as DoctypeBt,
      b.low  as TorCat,
      c.low  as StopRole,
      d.low  as StopSeqPos,
      e.low  as LoadRole,
      f.low  as LoadSeqPos
}
where a.name = 'ZLOG_FU_DOCTYPE_BT'
  and a.type = 'P'
