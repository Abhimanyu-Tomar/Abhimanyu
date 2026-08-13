@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Lookup Inbound Delivery by Carton ID'
@Metadata.ignorePropagatedAnnotations: true
@OData.publish: true
@ObjectModel.usageType.serviceQuality: #X
@ObjectModel.usageType.sizeCategory: #S
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
/* Lookup API: Carton ID --> Inbound Delivery + PO/Ship Date
   ----------------------------------------------------------------
   Step 1: VEKP where EXIDV2 = CartonId --> VENUM
   Step 2: VEPO where VENUM = VENUM --> VBELN, MATNR, WERKS, LGORT, CUOBJ
   Step 3: LIPS where VBELN/MATNR/CUOBJ --> ERDAT (Actual Ship Date), VGBEL (PO/STO)
   OData example:
     ?$filter=CartonId eq '<carton_from_payload>'
*/
define view entity ZLOG_CDS_I_CARTON_TO_IBD
  as select from vekp as hu
    inner join   vepo as pack
      on pack.venum = hu.venum
    left outer join lips as item
      on  item.vbeln = pack.vbeln
      and item.matnr = pack.matnr
      and item.cuobj = pack.cuobj
{
  key hu.exidv2     as CartonId,
  key hu.venum      as HandlingUnitNumber,
  key pack.vepos    as HuItem,
      pack.vbeln    as InboundDelivery,
      pack.posnr    as DeliveryItem,
      pack.matnr    as Product,
      pack.werks    as Plant,
      pack.lgort    as StorageLocation,
      pack.vemng    as PackedQuantity,
      pack.vemeh    as UnitOfMeasure,
      pack.cuobj    as ObjectId,
      item.erdat    as ActualShipDate,
      item.vgbel    as PurchaseOrder,
      item.vgpos    as PurchaseOrderItem
}
where hu.exidv2 is not initial
