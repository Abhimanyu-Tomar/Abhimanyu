@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Aggregate HU Dim/Weight by EXIDV2'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #X
@ObjectModel.usageType.sizeCategory: #S
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
/* Step 2: For a given EXIDV2, sum dimensions/weights of all internal HUs
   Length  = SUM(VEKP-LAENG)
   Width   = SUM(VEKP-BREIT)
   Height  = SUM(VEKP-HOEHE)
   Weight  = SUM(VEKP-NTGEW)
   Tare    = SUM(VEKP-TARAG)
   Unit    = VEKP-MEABM / GEWEI (pass-thru)
*/
define view entity ZLOG_CDS_I_HU_AGG_BY_EXIDV2
  as select from vekp
{
  key exidv2 as ExternalHuId,

      @Semantics.quantity.unitOfMeasure: 'DimensionUnit'
      sum( laeng ) as LengthMeasure,

      @Semantics.quantity.unitOfMeasure: 'DimensionUnit'
      sum( breit ) as WidthMeasure,

      @Semantics.quantity.unitOfMeasure: 'DimensionUnit'
      sum( hoehe ) as HeightMeasure,

      max( meabm ) as DimensionUnit,

      @Semantics.quantity.unitOfMeasure: 'WeightUnit'
      sum( ntgew ) as GrossWeight,

      @Semantics.quantity.unitOfMeasure: 'WeightUnit'
      sum( tarag ) as TareWeightMeasure,

      max( gewei ) as WeightUnit,

      count(*)     as HuCount
}
where exidv2 is not initial
group by
  exidv2
