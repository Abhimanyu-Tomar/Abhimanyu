@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Lookup Destination by Consignee ID'
@Metadata.ignorePropagatedAnnotations: true
@OData.publish: true
@ObjectModel.usageType.serviceQuality: #X
@ObjectModel.usageType.sizeCategory: #S
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
/* Lookup API: Consignee ID --> Destination (X-Store / DC)
   ----------------------------------------------------------------
   Step 1 (BTP or this view):
     Only last 4 characters of Consignee ID are used as Plant Code
     Example: Consignee = DC_CA10  -->  PlantCode = CA10
   Step 2:
     PlantCode -> T001W-WERKS, read VLFKZ
     VLFKZ = A --> X-Store
     VLFKZ = B --> DC (Logistica)
   Call with parameter (ADT / OData function import style via param):
     p_consignee = 'DC_CA10'
*/
define view entity ZLOG_CDS_I_DEST_BY_CONSIGNEE
  with parameters
    p_consignee : abap.char(40)
  as select from t001w as plant
{
  key plant.werks                                              as PlantCode,
      $parameters.p_consignee                                   as ConsigneeId,
      right( $parameters.p_consignee, 4 )                       as DerivedPlantCode,
      plant.name1                                              as PlantName,
      plant.vlfkz                                              as PlantCategory,
      case plant.vlfkz
        when 'A' then 'X-Store'
        when 'B' then 'DC'
        else ''
      end                                                      as DestinationType,
      case plant.vlfkz
        when 'A' then 'X-Store'
        when 'B' then 'DC (Logistica)'
        else 'UNKNOWN'
      end                                                      as DestinationDescription
}
where plant.werks = right( $parameters.p_consignee, 4 )
