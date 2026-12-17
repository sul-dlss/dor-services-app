# Stanford Digital Repository (SDR)

SDR takes in, preserves, and provides access to Stanford University Libraries' digital content. DSA is the system of record for most metadata; Preservation is the system of record for most files.

## Areas of SDR

**Deposit**:
What a depositor does to get content and metadata into SDR, using a deposit application. Deposit includes registering objects and opening and closing versions, which kick off accessioning.

**Depositor**:
The person or system that deposits content into SDR.

**Deposit application**:
An application that depositors use to deposit, such as H3, the ETD app, Argo-B3, pre-assembly, the web archiving registrar, or sdr-api.

**Accessioning and Preservation**:
The part of SDR that is the system of record for objects: registration, versioning, accessioning, and Preservation.
_Avoid_: Repository (imprecise), DOR (former name)

**Preservation**:
Keeping every version of an object in durable, audited, replicated storage. Preservation is the system of record for most files.

**Public access**:
The part of SDR that shows published objects to the public: PURL pages, embeds, stacks, and web archive replay.
_Avoid_: Access (for the area; Access means who can view and download)

**External system**:
A system outside SDR that SDR reads from or publishes to, such as FOLIO, DOI registration, or a public discovery system.

## Objects

**Object**:
Anything with a druid in SDR: a DRO, a collection, or an APO.
_Avoid_: Repository object, digital object, Fedora object

**Digital Repository Object**:
An object that holds content plus descriptive metadata; abbreviated DRO. Applications use their own names for DROs: H3 calls them works, and Argo-B3 divides them into items, agreements, and virtual objects.
_Avoid_: Item, work (outside the application that uses them)

**Content**:
The files a DRO holds and how they are organized, as distinct from its metadata. Only DROs have content; collections and APOs have only metadata.

**Agreement**:
A DRO holding a deposit agreement that APOs refer to.

**Collection**:
An object that groups DROs. A DRO can be a member of zero or more collections; a collection cannot be a member of another collection.

**APO**:
An object that governs other objects, supplying their default access and rights, the collections offered when registering them, and the roles that say who can manage them. Every object, including an APO, is governed by exactly one APO. Also called an admin policy or administrative policy object.

**Ur APO**:
The APO that governs itself, the other top-level APOs, and most APOs created outside Hydrus. A few other APOs also govern APOs, such as the Hydrus Ur APO, the SDR Graveyard APO, and the Stanford University Libraries - University Archives APO.
_Avoid_: Uber-APO

**Hydrus Ur APO**:
The APO that governs the APOs of objects deposited through Hydrus, SDR's original self-deposit application, in which each collection had its own APO. It also directly governs the works and collections deposited through H2 and H3, and so governs most APOs.

**SDR Graveyard APO**:
The APO that governs decommissioned objects.

**Druid**:
The identifier SDR assigns to every object, such as `druid:bc123df4567`. A druid is never reused: once minted, it is never minted again, even if no object was created with it or its object was purged.

**Source ID**:
The depositor's own identifier for an object, unique within SDR, in the form `namespace:value`. Required for DROs; optional for collections.

**FOLIO instance HRID**:
The identifier of the FOLIO instance an object is linked to, from which its descriptive metadata can be refreshed, such as `a12345`.
_Avoid_: Catkey (Symphony's former identifier), HRID (unqualified), catalog record ID

**Barcode**:
The identifier on the physical library volume an object was digitized from.

**DOI**:
A persistent identifier registered with DataCite for citing an object, derived from its druid.

**Virtual object**:
A DRO whose structure lists other DROs in order. It typically has no files of its own.

**Constituent**:
A DRO listed in a virtual object's structure. A DRO is a *constituent of* every virtual object whose current (head) version lists it, including one with an open, not-yet-accessioned version.

**Cocina**:
SDR's data model for describing objects; the shared language between SDR codebases. An object's Cocina is divided into access, administrative, descriptive, identification, structural, and geographic metadata; which sections are present depends on the kind of object. Cocina is validated against a JSON schema plus additional validators written in code, in cocina-models and in DSA.

**Access metadata**:
The part of a DRO's or collection's Cocina recording its access, plus related rights: embargo (DROs only), copyright, use and reproduction statement, and license. An APO holds the defaults in its administrative metadata instead. Not to be confused with descriptive access.

**Administrative metadata**:
The part of an object's Cocina naming the APO that governs it. An APO's administrative metadata also holds what it supplies to the objects it governs: default access and rights, registration workflows, collections offered when registering, its agreement, and roles. Administrative tags are separate and are stored outside Cocina.

**Descriptive metadata**:
Information describing the resource itself, such as its titles, contributors, events such as creation and publication, form and genre, languages, subjects, notes, identifiers, and related resources. Cocina stores it in an object's `description`; other systems, such as FOLIO, also hold descriptive metadata, and an object's can be refreshed from its FOLIO record.
_Avoid_: Description (except for the Cocina `description` section), MODS

**Descriptive access**:
The part of an object's descriptive metadata about where and how to get the resource: its URLs, physical and digital locations, repositories, and access contacts. Distinct from access metadata, which records who can view and download the object in SDR.
_Avoid_: Access (unqualified), access metadata

**Identification metadata**:
The part of a DRO's or collection's Cocina holding identifiers other than its druid: source ID and catalog links (FOLIO instance HRIDs), plus barcode and DOI for DROs.

**Structural metadata**:
How a DRO's files are organized, or which DROs a virtual object lists, plus the collections it belongs to.

**Technical metadata**:
Metadata derived by analyzing a DRO's files, such as format, size, and image dimensions. Stored by technical-metadata-service, not in the object's Cocina.

## Versions

**Version**:
A numbered state of an object. Every change to an object happens in a new version. Also called a system version or object version.

**Open version**:
A version in which the content and Cocina metadata can still be changed. An object has at most one open version. Also called a draft.

**Closed version**:
A version in which the content and Cocina metadata can no longer be changed. Closing a version normally starts accessioning.

**Head version**:
An object's newest version, whether open or closed.

**Discard**:
Throwing away an open version, returning the object to its last closed version. An object's first version cannot be discarded, though the object can be purged.

**Public version**:
A public, citable number that points to one version, reached at a versioned URL. Only versions that a public version points to can be seen by the public. A public version can be moved to another closed version, normally a newer one, which changes what the public sees under that number. An object without public versions shows its latest closed version as version 1. The code calls it a "user version".
_Avoid_: User version (outside code)

**Withdrawn**:
A public version hidden from view. A withdrawn public version can be restored, unless it is permanently withdrawn. The head public version cannot be withdrawn.

**Permanently withdrawn**:
A public version that is withdrawn and can never be restored. When a version of a dark object is closed, all its public versions except the newest become permanently withdrawn, because going dark unshelves their files.

## Workflows

**Workflow**:
A named set of processes run for one version of an object, such as accessioning. The processes form a directed acyclic graph through their prerequisites: a step is queued once the steps for all its prerequisites are completed or skipped, so independent steps can run in parallel. Steps for processes marked `skipQueue` are never queued; they wait until completed by a person or another system.

**Workflow template**:
The definition of a workflow: its name and its processes, with each process's prerequisites, lifecycle milestone, and starting status. Templates are JSON files in `config/workflows/`; creating a workflow for a version of an object adds a step for each process in its template.

**Process**:
One of the parts of a workflow, such as `shelve` or `publish`, carried out by a robot, a person, or another system (such as Preservation signaling that it has stored a version).
_Avoid_: Step (for the part itself)

**Step**:
An instance of a process for a specific version of an object. A step is waiting, queued, started, retrying, completed, skipped, or in error. The code calls it a "workflow step".

**Robot**:
A worker that takes a process's steps from a queue and carries them out asynchronously.

**Lane**:
The priority at which a workflow's steps run: low, default, or high.

**Lifecycle milestone**:
A point in an object's life marked by completing or skipping the step for a particular process, such as registered, opened, submitted, published, deposited, accessioned. The code calls it a "lifecycle" (the `lifecycle` field in a workflow template and on a workflow step).

**Submitted**:
The lifecycle milestone at which accessioning of a version has begun. Once an object's first version is submitted, the object can no longer be purged (enforced by Argo and Argo-B3, not DSA).

**Accessioned**:
The lifecycle milestone at which accessioning of a version is complete.

**Deposited**:
The lifecycle milestone at which Preservation has stored a version on premises, before it is replicated to cloud storage. Despite its name, it marks a point in accessioning, not deposit.

**Current error**:
A step in error in the latest version of its workflow. It stops being current once the step is retried, skipped or completed, or the workflow is started for a newer version.

**Error date**:
When an object's most recent current error happened. An object with no current errors has no error date.

## Life of an object

**Registration**:
Creating an object and assigning its druid. Part of deposit.

**Minting**:
Issuing a druid that has never been issued before. Part of registration.

**Accessioning**:
Moving a version's content and metadata through SDR so that it is stored, described, analyzed, and made available for access.
_Avoid_: Ingest

**Preservation ingest**:
The part of accessioning in which Preservation stores a new version as a Moab in on-premises storage. Once complete, the version has reached the deposited milestone; replication to cloud storage happens afterward.
_Avoid_: Ingest (unqualified)

**Publish**:
Sending a version's public metadata, and its public files, to public access.

**Shelve**:
Putting a DRO's public files where stacks serves them from. Shelving happens as part of publishing, except for web archive crawls, which are shelved separately to the web archiving stacks.

**Stacks**:
The public access application that serves shelved files to the public, including images (through IIIF) and media.

**Web archiving stacks**:
The storage that web archive crawls are shelved to. It only stores them; web archive replay serves them.

**PURL**:
An object's permanent public address and identifier, such as `https://purl.stanford.edu/bc123df4567`.

**Versioned URL**:
The URL of one public version of an object, such as `https://purl.stanford.edu/bc123df4567/version/2`. It resolves to a PURL version page.
_Avoid_: PURL (for a version's URL), version address

**PURL page**:
The public landing page found at an object's PURL.
_Avoid_: PURL (for the page)

**Embed**:
A viewer for a published object's files that can be placed in other web pages through oEmbed; PURL pages use it too. Served by sul-embed.

**PURL version page**:
The public page for one public version of an object, found at its versioned URL.

**Public metadata**:
The published record of an object: the public form of its metadata, as sent to public access.
_Avoid_: PURL (for the record)

**Release tag**:
A statement that an object should, or should not, appear in a particular release target.
_Avoid_: Release (unqualified)

**Release target**:
A place a release tag can name for an object to appear in: a public discovery system, such as SearchWorks or EarthWorks, or the PURL sitemap. The code stores it in the release tag's `to` field.

**Public discovery system**:
A public search interface outside SDR, such as SearchWorks or EarthWorks, where release tags decide which objects appear.
_Avoid_: Discovery system (unqualified; Argo and Argo-B3 are staff discovery)

**Access**:
Who can see a DRO's PURL page and public metadata (view), and who can get its files (download).

**Dark**:
Access under which nothing about an object is public: its PURL shows only a "not available" notice, and none of its files are shelved. An object can go dark and later become public again.

**Citation-only**:
Access under which a DRO's PURL page and public metadata are public but its files are not, except that a thumbnail image may be shown.

**Embargo**:
A date before which a DRO has one access and after which it gets another, normally less restrictive, access.

**Embargo release**:
Lifting an embargo once its date has passed, giving the DRO its post-embargo access. A new version is created when an embargo is released.
_Avoid_: Release (unqualified)

**Decommission**:
Retiring an object that should no longer be in SDR while keeping its record. Once accessioning of an object's first version has begun, the object is never deleted, only decommissioned (enforced by Argo and Argo-B3, not DSA).
_Avoid_: Delete

**Purge**:
Deleting an object before accessioning of its first version has begun (enforced by Argo and Argo-B3, not DSA).

**Staging**:
The intermediate file system where files deposited through H3 or Argo-B3 wait between deposit and the workspace. Pre-assembly content comes from the assembly file system instead, and sdr-api writes deposits directly to the workspace.

**Workspace**:
The file system where accessioning reads and writes an object's files while it works on a version.
_Avoid_: Staging (a separate file system)

**Moab**:
The versioned storage format in which Preservation keeps every version of an object.

**Administrative tag**:
A label on an object, used for grouping and reporting, made of two or more parts separated by ` : `, such as `Project : Foo`. Most are assigned by staff, but some are assigned automatically, such as the project tag DSA adds when a registration request names a project. Also called an admin tag; "tag" alone usually means an administrative tag.

The first part names the tag's type:
- **Project tag** (`Project : …`): the project an object belongs to.
- **Registered-by tag** (`Registered By : …`): who registered the object.
- **Ticket tag** (`Ticket : …`): a ticket the object is associated with.
- **Other tags**, such as `Process : Content Type : …` or `DPG : Workflow : …`, carry information for particular processes or systems.

**Event**:
A record of something that happened to an object, kept as its history.
