@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Package Dim/Weight Lookup (by Package ID)'
@Metadata.ignorePropagatedAnnotations: true
@OData.publish: true
@ObjectModel.usageType.serviceQuality: #X
@ObjectModel.usageType.sizeCategory: #S
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
/* Lookup API: TransportationOrder->ITEM (PKG) Package dimensions/weights
   ----------------------------------------------------------------
   Input from BTP: PackageId (internal HU / VEKP-EXIDV)
   Apply only when Item Category = PKG.

   Logic:
     1) VEKP where EXIDV = PackageId --> EXIDV2 (Package->ID)
     2) Aggregate all VEKP rows with same EXIDV2:
          LengthMeasure                  = SUM(LAENG)
          WidthMeasure                   = SUM(BREIT)
          HeightMeasure                  = SUM(HOEHE)
          unitCode (DimensionUnit)       = MEABM (pass-thru)
          GrossWeightTransportationQty   = SUM(NTGEW)
          TareWeightMeasure              = SUM(TARAG)

   OData example:
     /sap/opu/odata/sap/ZLOG_CDS_I_PKG_DIM_WT_CDS/ZLOG_CDS_I_PKG_DIM_WT
       ?$filter=PackageId eq '<package_from_btp>'
*/
define view entity ZLOG_CDS_I_PKG_DIM_WT
  as select from ZLOG_CDS_I_PKG_TO_EXIDV2   as pkg
    inner join   ZLOG_CDS_I_HU_AGG_BY_EXIDV2 as agg
      on agg.ExternalHuId = pkg.ExternalHuId
{
  key pkg.PackageId              as PackageId,
      pkg.ExternalHuId           as ExternalHuId,
      pkg.HandlingUnitNumber     as HandlingUnitNumber,

      @Semantics.quantity.unitOfMeasure: 'DimensionUnit'
      agg.LengthMeasure          as LengthMeasure,

      @Semantics.quantity.unitOfMeasure: 'DimensionUnit'
      agg.WidthMeasure           as WidthMeasure,

      @Semantics.quantity.unitOfMeasure: 'DimensionUnit'
      agg.HeightMeasure          as HeightMeasure,

      agg.DimensionUnit          as DimensionUnit,

      @Semantics.quantity.unitOfMeasure: 'WeightUnit'
      agg.GrossWeight            as GrossWeight,

      @Semantics.quantity.unitOfMeasure: 'WeightUnit'
      agg.TareWeightMeasure      as TareWeightMeasure,

      agg.WeightUnit             as WeightUnit,
      agg.HuCount                as HuCount
}
