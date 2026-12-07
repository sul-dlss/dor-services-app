# SDR codebases

Reference map of the codebases that make up the Stanford Digital Repository (SDR), grouped by role. All repos are under `github.com/sul-dlss` unless noted. Source list: [access-update-scripts `projects.yml`](https://github.com/sul-dlss/access-update-scripts/blob/main/infrastructure/projects.yml).

Out of scope here: Rialto apps, sul_pub, Sinopia (and its `LD4P/rdf2marc`), DLME (`dlme-airflow`, `dlme-transform`).

## Deposit

Ways content and metadata get into SDR. They all end up calling DSA (directly or through sdr-api) to register objects, start accessioning, and open or close versions.

### Applications

| Repo | What it is |
|---|---|
| `hungry-hungry-hippo` (H3) | Self-deposit web app for scholarly content (works and collections). Uses DataCite, ORCID, Globus, and the MaIS person API. |
| `heracles-etd` | Deposit app for Electronic Theses and Dissertations. Receives student and committee data from PeopleSoft and sends catalog records to FOLIO. |
| `pre-assembly` | Staff app that stages batches of files and metadata, registers and accessions them, and runs discovery reports. Supports Globus transfers and speech-to-text. |
| `sdr-api` | Public HTTP API for programmatic deposit (Cocina JSON plus file upload), sitting in front of DSA. |
| `was-registrar-app` | Web archiving: organizes crawls (from Archive-It via WASAPI, or self-crawled) and starts their registration and accessioning. |
| `google-books` | Brings Google Books scans into SDR through sdr-api. |
| `modsulator-app-rails` | Converts spreadsheets to MODS/Cocina. Argo uses it for bulk descriptive metadata upload. |

### Client libraries

| Repo | What it is |
|---|---|
| `sdr-client` | Ruby client and CLI for sdr-api. |
| `wasapi_client` | Client for Archive-It WASAPI (used for web archive downloads). |

## Accessioning and Preservation

The system of record for objects (DSA for most metadata, Preservation for most files), plus accessioning.

### Applications

| Repo | What it is |
|---|---|
| `dor-services-app` (DSA) | The core SDR API: druid minting (it absorbed `suri-rails`), Cocina object store, versioning, workflows (it absorbed `workflow-server-rails`), events, indexing to Argo's Solr (it absorbed `dor-indexing-app`), release, and publishing to purl-fetcher. Also talks to FOLIO (including barcode lookups), DataCite, Goobi, and ORCID/MaIS. |
| `argo` | Staff admin and discovery UI for SDR objects: search, edit metadata, bulk actions, workflow and version management. |
| `argo-b3` | "Build Back Better" rewrite of Argo, in progress. |
| `common-accessioning` | Robots (lyber-core/Sidekiq) for the accessioning workflows: assembly, technical metadata, shelving, publishing, preservation handoff, OCR, speech-to-text captioning. |
| `gis-robot-suite` | Robots for GIS accessioning (extracting geo metadata, generating descriptive metadata and derivatives). |
| `was_robot_suite` | Robots for web archive accessioning and dissemination (WARC indexing, CDXJ, seed thumbnails). |
| `technical-metadata-service` | Extracts and stores technical metadata for deposited files. |
| `speech-to-text` | Python: Whisper transcription on AWS Batch, started by common-accessioning (pre-assembly batches can request it). |
| `robot-console` | Sidekiq web console showing robot status. |
| `preservation_robots` | Robots that create and update Moabs on preservation storage and register them with Preservation Catalog. |
| `preservation_catalog` (PresCat) | Tracks, audits (checksum/fixity), and replicates preserved Moab versions to cloud endpoints. |
| `infrastructure-integration-test` | Capybara end-to-end tests run against the deployed stage/QA SDR stack. |
| `sdr-deploy` | Tooling to deploy SDR applications together. |

### Client libraries and shared gems

| Repo | What it is |
|---|---|
| `cocina-models` | The Cocina data model (Ruby classes, JSON schema, OpenAPI). Shared by almost every SDR codebase. |
| `cocina_display` | Helpers for rendering Cocina metadata (titles, names, dates, and so on). Used by DSA (indexing), Argo, purl, and purl-fetcher. |
| `dor-services-client` | Ruby client for the DSA API, including its workflow endpoints. |
| `dor-event-client` | Ruby client for creating DSA events. |
| `preservation-client` | Ruby client for the Preservation Catalog API. |
| `lyber-core` | Robot framework that all `*-robot-suite`/accessioning robots build on. |
| `assembly-objectfile` | File operations for accessioning (file types, checksums, mimetypes). |
| `assembly-image` | Creates JP2 image derivatives. |
| `moab-versioning` | Reads and writes Moab versioned storage (manifests, version diffs). |
| `druid-tools` | Druid parsing and druid-tree paths. |
| `sdr_view_components` | Shared ViewComponents/UI for SDR web apps. |
| `json_schemer-rails` | Rails integration for `json_schemer` (request validation against OpenAPI). |
| `voids` | Form objects (fork of Blanks), used by argo-b3. |
| `dlss-capistrano` | Shared Capistrano deployment tasks, used by nearly every SDR app. |

## Public access

Public access to published objects. Managed by the access team; the other areas are managed by the infrastructure team.

### Applications

| Repo | What it is |
|---|---|
| `purl-fetcher` | API that receives published objects from SDR (Cocina, files to shelve, release tags) and announces changes to downstream indexers (SearchWorks, EarthWorks) over Kafka. |
| `purl` | PURL pages for published objects (`purl.stanford.edu/<druid>`). |
| `sul-embed` | oEmbed service providing embeddable viewers for published objects, used by PURL pages and other web pages. |
| `stacks` | Public file, image (IIIF), and media delivery for shelved content. |
| `sdr-metrics-api` | Tracks and queries public usage metrics (views, downloads) for published SDR objects. |
| `was-pywb` | Configuration for Stanford's pywb (Wayback) replay of web archives. |

### Client libraries

| Repo | What it is |
|---|---|
| `purl_fetcher-client` | Ruby client for purl-fetcher, used by DSA, common-accessioning, and Argo. |

## External (not part of SDR, but SDR talks to it)

### External services

| Service | What it is | Client repo | Used by |
|---|---|---|---|
| FOLIO | Stanford's library catalog (ILS); source of catalog metadata and MARC records. | `folio_client` | DSA (catalog metadata refresh, MARC), Argo, argo-b3, heracles-etd, google-books |
| DataCite | DOI registration agency; SDR mints and updates DOIs for deposited works. | `datacite-ruby` (gem `datacite`) | DSA, hungry-hungry-hippo |
| ORCID | Registry of researcher identifiers; used to look up and validate contributor ORCID iDs. | `orcid_client` (gem `sul_orcid_client`) | DSA (via client); hungry-hungry-hippo (direct HTTP to the public ORCID API) |
| MaIS ORCID API | Stanford Middleware and Integration Services API mapping Stanford people to their ORCID iDs. | `mais_orcid_client` | DSA |
| MaIS Person API | Stanford Middleware and Integration Services API for Stanford person data (names, affiliations). | `mais_person_client` | hungry-hungry-hippo |
| Globus | Large file transfer service; depositors upload big files through Globus endpoints. | `globus_client` | hungry-hungry-hippo, pre-assembly, argo-b3; purl-fetcher (no client) hardlinks selected objects' files into a Globus-shared directory |
| Archive-It (WASAPI) | Internet Archive's web archiving service; WASAPI is its API for downloading crawled WARC files. | `wasapi_client` | was-registrar-app |
| Symphony | Stanford's former ILS, replaced by FOLIO; its catkeys survive as legacy catalog links on objects. | none | Nothing calls it; legacy catkeys remain in cocina-models and DSA indexing |
| Goobi | Digitization workflow system; SDR registers objects with it so they can be scanned and processed. | none | DSA (`goobi-notify` robot) |
| PeopleSoft | Stanford's student information system; sends dissertation and thesis records to the ETD system and receives submission status back. | none | heracles-etd |
| Google Books (GRIN) | Google's library digitization partnership; GRIN is the interface for retrieving scanned volumes. | none | google-books |
| AWS | Amazon cloud services: Batch, S3 and SQS run speech-to-text, and S3 holds cloud replication copies for Preservation. | none (AWS SDK) | common-accessioning, speech-to-text, preservation_catalog |

## Retired or superseded

| Repo | Replaced by |
|---|---|
| `workflow-server-rails` (archived) | Workflow endpoints in DSA |
| `suri-rails` | Druid minting in DSA |
| `dor-indexing-app` | Indexing in DSA |
| `dor-workflow-client` (archived) | `dor-services-client` workflow methods |
| `hydrus` (archived) | `happy-heron` (H2), later `hungry-hungry-hippo` (H3) |
| `happy-heron` (H2) | `hungry-hungry-hippo` (H3) |
| `hydra_etd` (archived) | `heracles-etd` |
| `wasapi-downloader` (archived, Java) | `wasapi_client` / was-registrar-app |
