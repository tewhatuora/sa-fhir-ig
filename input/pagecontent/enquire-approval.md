An Entitlement (Approval) is enquired **independently** of the Application that created it; no Application Number
needs to be known. Entitlements are returned as [SA Entitlement Coverage](StructureDefinition-sa-entitlement-coverage.html)
resources.

A Special Authority Approval has two views in this API. The [SA Application ClaimResponse](StructureDefinition-sa-application-claimresponse.html)
reports the outcome of an Application, including the Approval Number once approved. The `Coverage` described here is the
resulting Entitlement from the approval as it stands now, including any later cancellation, revocation or update.

### How an Entitlement is represented

| FHIR element | Meaning |
|---|---|
| `identifier` | Approval Number |
| `period.start` / `.end` | Effective and expiry dates. A lifetime Approval has a far-future expiry date; there is no sentinel value. |
| `beneficiary` | The patient (resolved from the NHI) |
| `meta.lastUpdated` | When this Entitlement version was created |
| [approval-detail](StructureDefinition-approval-detail.html) | Approval type, **status** (ACTIVE / CANCELLED / REVOKED), originating Application Number, requestor (prescriber HPI CPN), provider (pharmacy), form number and version |
| [approval-coverage](StructureDefinition-approval-coverage.html) | Coverage - **only** for NPPA and panel Approvals |
| `status` | `active` or `cancelled`, derived from `approval-detail.status`. Mandatory in FHIR R4. |
| `payor` | Display only. Mandatory in FHIR R4. |
{:.grid}

**Status.** `Coverage.status` is bound to the financial resource status value set and cannot express the Special
Authority statuses. It is populated as `active` for ACTIVE and `cancelled` for CANCELLED and REVOKED, but
`approval-detail.status` is authoritative: read it to tell a cancelled Approval from a revoked one.

**Coverage.** A standard CHEM/RISK Approval's coverage is derivable from `approval-detail.formNumber` and `formVersion`
against the schedule, so it is not returned. NPPA and panel Approvals have no schedule form, so their coverage is carried
explicitly.

**Freshness.** The Coverage is built from the current Entitlement record on every enquiry. It is not a replay of the
ClaimResponse returned at submission, because cancellation, revocation and update all create new Entitlement versions.

Examples: [CHEM Entitlement](Coverage-sa-example-entitlement-chem.html),
[NPPA Entitlement with coverage and provider](Coverage-sa-example-entitlement-nppa.html).

### Retrieve an Entitlement

```
GET [base]/Coverage?identifier=https://fhir-ig.digital.health.nz/special-authority/ns/approval-number|{approvalNumber}
```

### Search Entitlements

Search Entitlements uses the FHIR **`POST [base]/Coverage/_search`** form, with the search parameters in a form-encoded
body.

```
POST [base]/Coverage/_search
Content-Type: application/x-www-form-urlencoded
Accept: application/fhir+json

patient.identifier=https://standards.digital.health.nz/ns/nhi-id|{nhi}
&approval-status=ACTIVE
&period=2026-09-18
```

| Filter | FHIR parameter | Example |
|---|---|---|
| Approval Number | `identifier` | `identifier=https://fhir-ig.digital.health.nz/special-authority/ns/approval-number\|26SA0004567` |
| NHI | `patient.identifier` | `patient.identifier=https://standards.digital.health.nz/ns/nhi-id\|ZZZ0016` |
| Prescriber by CPN | [requestor](SearchParameter-coverage-requestor.html) | `requestor=https://standards.digital.health.nz/ns/hpi-person-id\|99ZZZZ` |
| Prescriber by registration | [requestor](SearchParameter-coverage-requestor.html) | `requestor=https://standards.digital.health.nz/ns/medical-council-id\|12345` |
| Pharmacy | [provider](SearchParameter-coverage-provider.html) | `provider=https://fhir-ig.digital.health.nz/special-authority/ns/pharmacy-claimant-number\|1234` |
| Approval status | [approval-status](SearchParameter-approval-status.html) | `approval-status=ACTIVE` |
| Valid on date | [period](SearchParameter-coverage-period.html) | `period=2026-09-18` |
| Expiring between | [period-end](SearchParameter-coverage-period-end.html) | `period-end=ge2026-10-01&period-end=le2026-12-31` |
| Version state | [version-state](SearchParameter-version-state.html) | `version-state=ALL` |
{:.grid}

Rules:

* A search SHALL supply at least one identifying criterion: the Approval Number (`identifier`), the NHI
  (`patient.identifier`), a prescriber identifier (`requestor`) or a pharmacy identifier (`provider`). The other filters
  narrow a result set rather than define one. A search supplying none of these is rejected.
* Identifier searches SHALL be system-qualified. Use `ACTIVE`, `CANCELLED` or `REVOKED` for `approval-status`, and
  `LATEST`, `PREVIOUS` or `ALL` for `version-state`.
* `period` and `period-end` are **mutually exclusive**. Supplying both is rejected.
* `period` matches Entitlements whose `period` **contains** the date. FHIR R4 defines no such search parameter on
  `Coverage`, which is why it is a custom parameter.
* A registration identifier is a search input only. Entitlements are held against the prescriber's HPI CPN, so the API
  resolves the registration identifier to a CPN first. If the registration resolves to no practitioner, an empty search
  result is returned. If the lookup cannot be completed, an error is returned rather than an empty result.

### Entitlement versions

Entitlement versions are **not** FHIR resource versions. `meta.versionId` is not populated and `vread` / `_history`
are not supported. By default (`version-state=LATEST`) only the latest version of each Entitlement is returned. With
`version-state=ALL`, each version is returned as a **distinct** Coverage sharing the same Approval Number, ordered by
`meta.lastUpdated`. `PREVIOUS` returns superseded versions only. A specific historical version cannot be retrieved
directly.

Example: [all versions of an Entitlement for a patient](Bundle-sa-example-entitlement-search-all-versions.html).

### Worked examples

Each example is the form-encoded body of `POST [base]/Coverage/_search`.

| Purpose | Search body |
|---|---|
| All (current and historical) Entitlements for a patient | `patient.identifier={nhi-system}\|{nhi}&version-state=ALL` |
| Current Entitlements for a patient valid today | `patient.identifier={nhi-system}\|{nhi}&period=2026-11-30` |
| Current Entitlements for a pharmacy | `provider={claimant-number-system}\|{providerId}` |
| Current Entitlements by prescriber | `requestor={hpi-cpn-system}\|{cpn}` |
| All Entitlements by prescriber | `requestor={hpi-cpn-system}\|{cpn}&version-state=ALL` |
| Active Entitlements expiring this quarter, by registration | `requestor={registration-system}\|{number}&period-end=ge2026-10-01&period-end=le2026-12-31&approval-status=ACTIVE` |
{:.grid}
