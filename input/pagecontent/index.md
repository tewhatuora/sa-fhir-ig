### Introduction

This Implementation Guide defines the **Special Authority FHIR API** provided by Health New Zealand | Te Whatu Ora. It
allows Practice Management Systems (PMS) and other sector clients to:

* **submit** Special Authority Applications, and
* **enquire** on existing Special Authority Applications and Approvals.

The API validates each request against the profiles in this guide and returns its responses as FHIR resources.

<div class="dragon">
<b>Draft.</b> This guide is under active development and may change. Where FHIR R4 required a specific modelling
choice, it is explained on the <a href="design-notes.html">Modelling Notes</a> page.
</div>

### Resource model

A Special Authority Application is, in FHIR's own terms, a request for authorisation of funded goods in advance of their
supply, and is therefore modelled as a `Claim` with `use = preauthorization`. The clinical criteria and their answers are
carried as a `QuestionnaireResponse`, not as an encoded string. The outcome of an Application is a `ClaimResponse`,
which carries the Approval Number once approved. The resulting Entitlement (Approval), as it stands over time, is
enquired as a `Coverage`: `identifier` carries the Approval Number and `period` its effective and expiry dates.

Da Vinci Prior Authorization Support is used as a pattern reference only. Its US-specific terminology bindings and X12
assumptions are not adopted.

| Resource | Profile | Derived from | Role |
|---|---|---|---|
| Bundle | [SA Submission Bundle](StructureDefinition-sa-submission-bundle.html) | Bundle | Request body of `Claim/$submit` |
| Claim | [SA Claim](StructureDefinition-sa-claim.html) | Claim | The Application |
| QuestionnaireResponse | [SA QuestionnaireResponse](StructureDefinition-sa-questionnaire-response.html) | QuestionnaireResponse | Clinical criteria and answers |
| Questionnaire | [SA Questionnaire](StructureDefinition-sa-questionnaire.html) | Questionnaire | Constraints on the form canonical (not published in Phase 1) |
| Patient | [SA Patient](StructureDefinition-sa-patient.html) | NZ Base `NzPatient` | The patient (NHI) |
| Practitioner | [SA Practitioner](StructureDefinition-sa-practitioner.html) | NZ Base `NzPractitioner` | Applicant and Referrer |
| Organization | [SA Organization](StructureDefinition-sa-organization.html) | NZ Base `NzOrganization` | Submitting practice or facility |
| Bundle | [SA Response Bundle](StructureDefinition-sa-response-bundle.html) | Bundle | Response from `Claim/$submit` |
| ClaimResponse | [SA Application ClaimResponse](StructureDefinition-sa-application-claimresponse.html) | ClaimResponse | Application status and outcome |
| Coverage | [SA Entitlement Coverage](StructureDefinition-sa-entitlement-coverage.html) | Coverage | An Entitlement (Approval) |
| OperationOutcome | [SA Outcome OperationOutcome](StructureDefinition-sa-outcome-operationoutcome.html) | OperationOutcome | The single business outcome |
{:.grid}

Monetary amounts are never present on a Special Authority Application or Approval. The financial elements of `Claim`,
`ClaimResponse` and `Coverage` are constrained out rather than left unused and optional.

### API summary

| Interaction | Request |
|---|---|
| [Submit Application](submit-application.html) | `POST [base]/Claim/$submit` |
| [Retrieve a submitted Application](enquire-application.html#retrieve-a-submitted-application) | `GET [base]/Claim?identifier=...&_include=...` |
| [Retrieve Application Outcome](enquire-application.html#retrieve-application-outcome) | `GET [base]/ClaimResponse?request.identifier=...` |
| [Search Applications](enquire-application.html#search-applications) | `POST [base]/Claim/_search` |
| [Retrieve an Entitlement](enquire-approval.html#retrieve-an-entitlement) | `GET [base]/Coverage?identifier=...` |
| [Search Entitlements](enquire-approval.html#search-entitlements) | `POST [base]/Coverage/_search` |
{:.grid}

`[base]` is the environment base URL, e.g. `https://api.sa.digital.health.nz/s2s/fhir/r4` in production (see
[Environments](security.html#environments)). Search Applications and Search Entitlements use `POST _search`.

The full API is described by the [Special Authority FHIR API CapabilityStatement](CapabilityStatement-SpecialAuthorityFHIRAPICapabilityStatement.html).

### Scope

**In scope:** the FHIR profiles, extensions, search parameters and operation used by the sector facing API; the
rules a submitter must follow; and how outcomes are rendered.

**Out of scope:** the content and evaluation order of Special Authority business rules; clinical decisioning; and the
detailed mechanics of authentication and authorisation, which are summarised on
[Security, Onboarding and Auditing](security.html).

### Dependencies

{% include dependency-table.xhtml %}

### Intellectual property

{% include ip-statements.xhtml %}
