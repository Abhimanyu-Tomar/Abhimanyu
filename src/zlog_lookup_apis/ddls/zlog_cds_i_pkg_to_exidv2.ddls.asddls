@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Package ID to EXIDV2 (VEKP)'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #X
@ObjectModel.usageType.sizeCategory: #S
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
/* Step 1: Package (internal HU) from BTP / TOR ITEM (category PKG)
   VEKP where EXIDV = PackageId --> EXIDV2
*/
define view entity ZLOG_CDS_I_PKG_TO_EXIDV2
  as select from vekp
{
  key exidv  as PackageId,
      exidv2 as ExternalHuId,
      venum  as HandlingUnitNumber,
      meabm  as DimensionUnit,
      gewei  as WeightUnit
}
where exidv  is not initial
  and exidv2 is not initial
