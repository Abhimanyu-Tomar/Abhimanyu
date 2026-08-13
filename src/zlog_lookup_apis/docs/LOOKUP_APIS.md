# ZLOG Lookup APIs (CDS + OData)

Package of CDS lookup APIs for BTP / `TransportationOrderGenericRequest_In` integration.

## Overview — Lookup APIs

| # | CDS View | Purpose | Input | Output |
|---|----------|---------|-------|--------|
| 1 | `ZLOG_CDS_I_FREIGHT_UNIT` | Freight Unit by Inbound Delivery | IBD / TM keys via TVARVC filters | `FreightUnit`, loading & destination locations |
| 2 | `ZLOG_CDS_I_DEST_BY_PLANT` | Destination type by Plant | Last 4 of Consignee (= Plant) | `DestinationType` = X-Store / DC |
| 3 | `ZLOG_CDS_I_CARTON_TO_IBD` | Inbound Delivery by Carton ID | `CartonId` (EXIDV2) | IBD, product, ship date, PO/STO |
| 4 | `ZLOG_CDS_I_PKG_DIM_WT` | Package dim/weight by Package ID | `PackageId` (VEKP-EXIDV), PKG items only | `EXIDV2` + summed LAENG/BREIT/HOEHE/NTGEW/TARAG |

Helper / alternate:

- `ZLOG_CDS_I_DEST_BY_CONSIGNEE` — same as #2 but accepts full Consignee ID and derives plant with `right( ConsigneeId, 4 )`
- `ZLOG_CDS_I_PKG_TO_EXIDV2` / `ZLOG_CDS_I_HU_AGG_BY_EXIDV2` — building blocks for API 4
- `ZLOG_CDS_I_TVARVC_FU` / `ZLOG_CDS_I_TVARVC_DEST` — TVARVC config helpers

---

## Lookup API 2 — Consignee / Plant → Destination (X-Store vs DC)

### Business logic

1. BTP sends Consignee ID; **only last 4 characters** are the plant code.  
   Example: `DC_CA10` → Plant = `CA10`
2. Read `T001W` where `WERKS = PlantCode`, pick `VLFKZ`
3. Map category:
   - `VLFKZ = A` → **X-Store**
   - `VLFKZ = B` → **DC (Logistica)**

### Recommended call (BTP already truncates to plant)

```http
GET /sap/opu/odata/sap/ZLOG_CDS_I_DEST_BY_PLANT_CDS/ZLOG_CDS_I_DEST_BY_PLANT?$filter=PlantCode eq 'CA10'
```

Response fields:

| Field | Description |
|-------|-------------|
| `PlantCode` | WERKS |
| `PlantCategory` | VLFKZ (A/B) |
| `DestinationType` | `X-Store` or `DC` |
| `DestinationDescription` | `X-Store` or `DC (Logistica)` |

### Alternate — pass full Consignee ID

```abap
" Parameterized CDS
select * from ZLOG_CDS_I_DEST_BY_CONSIGNEE( p_consignee = 'DC_CA10' )
  into table @data(lt_dest).
```

If `right( )` is not supported on your release, replace with:

```abap
substring( $parameters.p_consignee, length( $parameters.p_consignee ) - 3, 4 )
```

---

## Lookup API 1 — Freight Unit

Same pattern as your existing view: TM tables `/scmtms/d_tordrf`, `/scmtms/d_torrot`, `/scmtms/d_torstp` + `ZLOG_CDS_I_TVARVC_FU`.

Maintain TVARVC parameters:

| TVARVC Name | Used for |
|-------------|----------|
| `ZLOG_FU_DOCTYPE_BT` | `drf.btd_tco` |
| `ZLOG_FU_TOR_CAT` | `rot.tor_cat` |
| `ZLOG_FU_STOP_ROLE` | destination stop role |
| `ZLOG_FU_STOP_SEQ_POS` | destination stop sequence |
| `ZLOG_FU_LOAD_ROLE` | loading stop role |
| `ZLOG_FU_LOAD_SEQ_POS` | loading stop sequence |

---

## Lookup API 3 — Carton ID → Inbound Delivery

| Step | Table | Filter | Pick |
|------|-------|--------|------|
| 1 | `VEKP` | `EXIDV2 = CartonId` | `VENUM` |
| 2 | `VEPO` | `VENUM` | `VBELN`, `MATNR`, `WERKS`, `LGORT`, `CUOBJ` |
| 3 | `LIPS` | `VBELN` + `MATNR` + `CUOBJ` | `ERDAT`, `VGBEL` |

```http
GET .../ZLOG_CDS_I_CARTON_TO_IBD_CDS/ZLOG_CDS_I_CARTON_TO_IBD?$filter=CartonId eq '<id>'
```

---

## ADT activation checklist

1. Create package (e.g. `ZLOG_LOOKUP_APIS`)
2. Create DDLS objects from `src/zlog_lookup_apis/ddls/`
3. Activate TVARVC helpers first, then dependent views
4. For `@OData.publish: true` views: run **/IWFND/MAINT_SERVICE** (or use Service Binding on `ZLOG_UI_LOOKUP_APIS`)
5. Assign system alias, activate ICF nodes, grant auth
6. Smoke-test from BTP / Gateway client

### Service definition

File: `srvd/zlog_ui_lookup_apis.srvd.asdlas`  
Bind as OData V2 or V4 (`ZLOG_UI_LOOKUP_APIS_O2` / `_O4`).

---

## BTP mapping snippet (Consignee)

```text
ConsigneeId (from payload)  -->  PlantCode = right(ConsigneeId, 4)
PlantCode                   -->  GET DestinationByPlant
DestinationType             -->  map to DC vs XStore destination in outbound
```
