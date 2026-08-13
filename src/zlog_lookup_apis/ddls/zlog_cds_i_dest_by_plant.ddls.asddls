@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Lookup Destination by Plant (T001W)'
@Metadata.ignorePropagatedAnnotations: true
@OData.publish: true
@ObjectModel.usageType.serviceQuality: #X
@ObjectModel.usageType.sizeCategory: #S
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
/* Lookup API for TransportationOrderGenericRequest_In / Consignee destination
   ----------------------------------------------------------------
   Input from BTP (after taking last 4 of Consignee ID):
     Consignee DC_CA10  -->  PlantCode = CA10
   Logic:
     i) Pass PlantCode to T001W where WERKS = PlantCode, pick VLFKZ
     ii) VLFKZ = A --> X-Store
         VLFKZ = B --> DC (Logistica)
   OData example:
     /sap/opu/odata/sap/ZLOG_CDS_I_DEST_BY_PLANT_CDS/ZLOG_CDS_I_DEST_BY_PLANT
       ?$filter=PlantCode eq 'CA10'
*/
define view entity ZLOG_CDS_I_DEST_BY_PLANT
  as select from t001w as plant
{
  key plant.werks  as PlantCode,
      plant.name1  as PlantName,
      plant.vlfkz  as PlantCategory,
      plant.bwkey  as ValuationArea,
      plant.vkorg  as SalesOrganization,
      plant.ekorg  as PurchasingOrganization,
      case plant.vlfkz
        when 'A' then 'X-Store'
        when 'B' then 'DC'
        else ''
      end          as DestinationType,
      case plant.vlfkz
        when 'A' then 'X-Store'
        when 'B' then 'DC (Logistica)'
        else 'UNKNOWN'
      end          as DestinationDescription
}
where plant.werks is not initial
