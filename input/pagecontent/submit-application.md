### Request

```
POST [base]/Claim/$submit
Content-Type: application/fhir+json
```

Defined by [Submit Special Authority Application](OperationDefinition-sa-claim-submit.html). The request body is an
[SA Submission Bundle](StructureDefinition-sa-submission-bundle.html) of type `collection`, posted directly (not wrapped
in `Parameters`):

```
Bundle (collection)
├── Claim                    use = preauthorization
├── QuestionnaireResponse    referenced from Claim.supportingInfo (standard Applications only)
├── Patient                  NHI identifier
├── Practitioner             Applicant
└── Practitioner             Referrer (optional)
```

`$submit` is used rather than a plain `POST /Claim` because the unit of submission is the Bundle. A Special Authority
Application is only meaningful with its patient and practitioner context (and, for a standard Application, its
questionnaire), and these are accepted or rejected atomically. All references between entries SHALL resolve within the Bundle.

Examples:

* [standard Application - initial](Bundle-sa-example-submission-standard-initial.html),
  [with a referrer](Bundle-sa-example-submission-standard-referrer.html) and
  [renewal](Bundle-sa-example-submission-standard-renewal.html) (form SA2525)
* [standard Application requesting a waiver](Bundle-sa-example-submission-standard-waiver.html) (form SA2525)
* non-standard Applications: [RISK](Bundle-sa-example-submission-risk.html),
  [NPPA](Bundle-sa-example-submission-nppa.html) and
  [exemption](Bundle-sa-example-submission-eb-exemption.html)

### The Application (Claim)

* `use` is `preauthorization`, `type` is `pharmacy`, `status` is `active`, `priority` is `normal`.
* `patient` references the SA Patient.
* `provider` references the **Applicant** - the same Practitioner as `QuestionnaireResponse.author`, where there is one.
* For a **standard** Application, `supportingInfo` contains exactly one entry with category `questionnaire-response`
  referencing the QuestionnaireResponse. A **non-standard** Application (one with a `subType`) is not assessed against a
  form and has no QuestionnaireResponse. For a non-standard Application:
  * the application date is the date part of `Claim.created`;
  * the submitter's own reference, if any, is carried in `clientReference` on the
    [submission-context](StructureDefinition-submission-context.html) extension;
  * a waiver cannot be requested, and there is no referrer.
* `identifier` is **absent** on submission. The Application Number is allocated by the service.
* A `supportingInfo` entry with category `application-type` MAY be supplied, with `code` `INITIAL` or `RENEWAL` from
  the [SA Application Type](ValueSet-sa-application-type.html) value set. Any other value is rejected. Where it is
  absent, the service determines whether the Application is an initial application or a renewal from the patient's
  existing Approvals.
* `insurance` is mandatory in FHIR R4 and is populated with a single logical reference whose display is
  `Pharmaceutical Schedule`. It carries no other meaning.
* `subType` identifies the **pre-approval type** of a non-standard Application (one not assessed against a
  Pharmaceutical Schedule form), from the [SA Approval Type](ValueSet-sa-approval-type.html) value set, e.g. `EXCP`
  (NPPA), `TEMPLETON` (panel) or `HOSP`. It is absent for standard Special Authority Applications, whose type is
  determined by the form.
* `item` is supplied **only** for non-standard Applications that request specific pharmaceuticals, such as NPPA, RISK and
  panel approval Applications (see [Coverage](#coverage)).
* `billablePeriod` carries the requested effective date (`start`) and expiry date (`end`). It is supplied **only** for
  non-standard Applications whose period is set by the submitter, such as exemptions; standard Applications SHALL NOT
  supply it. Omit `end` for an Approval with no expiry. The approved dates are returned in the response and may differ
  from those requested.
* Further `supportingInfo` entries carry optional information about the Application, mostly for non-standard
  Applications. Each may appear once and is identified by its `category`:

  | Category | Content | Used for |
  |---|---|---|
  | `application-type` | `code`: `INITIAL` or `RENEWAL` (optional; see above) | Any Application |
  | `application-reason` | `valueString`: why the Application is being made | e.g. RISK Applications |
  | `comment` | `valueString`: free-text comment | Any Application, e.g. the clinical justification for an NPPA Application |
  | `request-for-waiver` | `valueBoolean`: `true` where the applicant requests a waiver of the form's clinical criteria; treated as `false` when absent | Standard Applications |
  | `waiver-supporting-information` | `valueString`: supporting information for the waiver request | Waiver requests (`request-for-waiver` = `true`) |
  | `waiver-clinical-rationale` | `valueString`: clinical rationale for the waiver request | Waiver requests (`request-for-waiver` = `true`) |
  | `no-signature-present` | `valueBoolean`: `true` where the Application has no signature, `false` where it is signed | Any Application |
  | `exemption` | `code`: the exemption type, from [SA Exemption Type](ValueSet-sa-exemption-type.html); `valueString`: an optional reason | Exemption Applications |
  {:.grid}

* `prescription` MAY identify the prescription a RISK Application relates to. It is an identifier-only reference
  (`type` = `MedicationRequest`) whose `identifier.system` identifies the prescription identifier type, e.g.
  [SA PTDS Prescription Id](NamingSystem-sa-ptds-prescription-id.html). The prescription itself is not included.
* The `application-reason` and `exemption` entries, `prescription`, `item` and `billablePeriod` are for
  non-standard Applications only. A standard Application SHALL NOT supply any of them (invariant `sa-claim-4`), and
  a non-standard Application SHALL supply at least one of them (invariant `sa-claim-2`).
* `careTeam` MAY identify the pharmacy nominated to dispense. It has a single entry (`sequence` = 1) whose `provider`
  is an identifier-only reference (`type` = `Organization`) carrying the pharmacy claimant number as a `secondary`
  identifier in the [SA Pharmacy Claimant Number](NamingSystem-sa-pharmacy-claimant-number.html) system. No
  Organization resource is included. Where the Application is approved, the same identifier is carried on the
  Entitlement as `approval-detail.provider`.

### Clinical criteria and answers (QuestionnaireResponse)

Standard Applications only.


* `questionnaire` identifies the form and its version as `{form canonical}|{form version}`. See
  [Form and Criterion Identity](form-identity.html). FHIR-native clients **SHALL** version-pin this canonical.
* `subject` references the Patient; `author` references the **Applicant**; `authored` MAY give the date
  the practitioner completed the form; where it is absent, the application date is the date part of `Claim.created`.
* `status` is always `completed`.
* `identifier` MAY carry the submitter's own reference, used for support and duplicate investigation.
* Each answered criterion is an `item` whose `linkId` is the five character, zero padded `criterionIdentifier` and whose
  single `answer` is `valueBoolean` or `valueString`. Any other answer datatype is rejected.
* `item.text` (criterion name) is stored but never used to identify an answer.
* Items with no answer are ignored. Nested `item` structures are flattened, since `criterionIdentifier` is unique across
  the whole form.

The API does **not** check that every criterion has been answered, and does not validate `criterionIdentifier` against
the form definition - both are assessed by the service. An incomplete Application is valid against these profiles and is
declined on assessment if information is insufficient.

### Applicant and Referrer

There are only ever two practitioner roles. The role is carried by which element refers to the Practitioner, not by a
role code:

| Role | Referenced from | Required identifiers |
|---|---|---|
| Applicant | `QuestionnaireResponse.author` and `Claim.provider` | Registration (authority in `system`, number in `value`). HPI CPN optional. |
| Referrer | `QuestionnaireResponse` extension [referring-practitioner](StructureDefinition-referring-practitioner.html) (0..1) | Registration only. No CPN is held. |
{:.grid}

The Applicant's CPN is taken from the validated access token in preference to the payload. Where a CPN is present in the
payload and disagrees with the token, the submission is rejected.

An email address MAY be supplied for the Applicant in `Practitioner.telecom`, with `system` = `email`.

The Referrer is **asserted by the Applicant**. It is never authenticated or verified, and the service does not establish that
the named Referrer agreed to the referral.

### Patient

The Patient is profiled from NZ Base `NzPatient`. The NHI is mandatory, and exactly one `name` and exactly one
`address` SHALL be supplied. Suburb is carried only in the NZ Base [suburb](http://hl7.org.nz/fhir/StructureDefinition/suburb) extension on
`Address`; the API does not fall back to `district` or parse `line`. Suburb is not mandatory, because NHI addresses are
not always validated (no fixed abode, overseas and unknown addresses). `NzAddress` building name, domicile code and
geocode are accepted but dropped.

### Coverage

Coverage is **not** supplied for a standard Special Authority Application. The form declares the pharmaceuticals it
covers, and coverage is derived from the resolved form at decision time and recorded on the Approval. This prevents a
later schedule change silently altering the scope of an existing approval.

For NPPA and panel approval Applications, where no form declares coverage, the requested pharmaceuticals are carried in
`Claim.item.productOrService.coding`, identified by NZMT CTPP ID (`http://nzmt.org.nz`, preferred) and/or Pharmacode,
with `display` populated for support purposes. See the [NPPA example](Bundle-sa-example-submission-nppa.html) and the [RISK example](Bundle-sa-example-submission-risk.html).

### Submission context

The authenticated requester identity is **never** taken from the FHIR payload. It is taken from the validated access token
and the validated signed Request-Context header.

### Response

The response is an [SA Response Bundle](StructureDefinition-sa-response-bundle.html) of type `collection` containing an
[SA Application ClaimResponse](StructureDefinition-sa-application-claimresponse.html), an
[SA Outcome OperationOutcome](StructureDefinition-sa-outcome-operationoutcome.html) where there is a reason to report, and
the resources the ClaimResponse references. See [Validation and Outcomes](validation-and-outcomes.html).

Examples, each the response to the submission example of the same name:

* [standard Application approved](Bundle-sa-example-response-standard-initial.html)
* [standard Application declined because a conflicting Approval exists](Bundle-sa-example-response-standard-referrer.html)
* [renewal approved](Bundle-sa-example-response-standard-renewal.html)
* [waiver request pending review](Bundle-sa-example-response-standard-waiver.html)
* [RISK Application approved](Bundle-sa-example-response-risk.html)
* [NPPA Application pending review](Bundle-sa-example-response-nppa.html)
* [exemption Application approved, with no expiry](Bundle-sa-example-response-eb-exemption.html)

### Resubmission

The service assesses fail fast and returns one outcome per submission. A prescriber who corrects one problem and
resubmits will receive an assessment of the corrected Application.
