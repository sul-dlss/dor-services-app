# Stanford Digital Repository (SDR)

SDR takes in, preserves, and provides access to Stanford Libraries' digital content. DSA is its system of record.

## Areas of SDR

**Deposit**:
What a depositor does to get content and metadata into SDR, using a deposit application. Deposit includes registering objects and opening and closing versions, which kick off accessioning.

**Depositor**:
The person or system that deposits content into SDR.

**Deposit application**:
An application that depositors use to deposit, such as H3, the ETD app, pre-assembly, the web archiving registrar, or sdr-api.

**Repository**:
The part of SDR that is the system of record for objects: registration, versioning, accessioning, and Preservation.

**Preservation**:
Keeping every version of an object in durable, audited, replicated storage.

**Public access**:
The part of SDR, managed by the access team, that shows published objects to the public: PURL pages, stacks, and web archive replay.
_Avoid_: Access (for the area; Access means who can view and download)

**External system**:
A system outside SDR that SDR reads from or publishes to, such as the catalog, DOI registration, or a public discovery system.

## Objects

**Object**:
Anything with a druid in the Repository: a DRO, a collection, or an admin policy.
_Avoid_: Repository object, digital object, Fedora object

**DRO**:
An object that holds content (files and their structure) plus description. Applications use their own names for DROs: H3 calls them works, and Argo-B3 divides them into items, agreements, and virtual objects.
_Avoid_: Item, work (outside the application that uses them)

**Agreement**:
A DRO holding a deposit agreement that admin policies refer to.

**Collection**:
An object that groups DROs. A DRO can be a member of zero or more collections; a collection cannot be a member of another collection.

**Admin policy**:
An object that governs other objects, supplying their default access and rights, the collections offered when registering them, and the roles that say who can manage them. Every object, including an admin policy, is governed by exactly one admin policy.
_Avoid_: APO (fine in conversation, but spell it out in docs)

**Ur Admin Policy**:
The admin policy that governs itself, the other top-level admin policies, and most admin policies created outside Hydrus. A few other admin policies also govern admin policies, such as the Hydrus Ur Admin Policy, the SDR Graveyard Admin Policy, and the Stanford University Libraries - University Archives admin policy.
_Avoid_: Uber-APO, ur APO

**Hydrus Ur Admin Policy**:
The admin policy that governs the admin policies of objects deposited through Hydrus, SDR's original self-deposit application, in which each collection had its own admin policy. It also directly governs the works and collections deposited through H2 and H3, and so governs most admin policies.

**SDR Graveyard Admin Policy**:
The admin policy that governs decommissioned objects.
_Avoid_: Graveyard APO

**Druid**:
The identifier SDR assigns to every object, such as `druid:bc123df4567`. A druid is never reused: once minted, it is never minted again, even if no object was created with it or its object was purged.

**Source ID**:
The depositor's own identifier for an object, unique within SDR, in the form `namespace:value`. Required for DROs; optional for collections.

**FOLIO instance HRID**:
The identifier of the FOLIO catalog record an object is linked to, from which its description can be refreshed, such as `a12345`.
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
SDR's data model for describing objects; the shared language between SDR codebases.

**Descriptive metadata**:
Information describing the resource itself, such as its titles, contributors, events such as creation and publication, form and genre, languages, subjects, notes, identifiers, and related resources.
_Avoid_: Description (fine in conversation), MODS

**Structural metadata**:
How a DRO's files are organized, or which DROs a virtual object lists, plus the collections it belongs to.

**Technical metadata**:
Metadata derived by analyzing a DRO's files, such as format, size, and image dimensions. Stored by technical-metadata-service, not in the object's Cocina.

## Versions

**Version**:
A numbered state of an object. Every change to an object happens in a new version.

**Open version**:
A version that can still be changed. An object has at most one open version.

**Closed version**:
A version that can no longer be changed. Closing a version normally starts accessioning.

**Head version**:
An object's newest version, whether open or closed.

**Discard**:
Throwing away an open version, returning the object to its last closed version. An object's first version cannot be discarded, though the object can be purged.

**User version**:
A public, citable number that points to one version, reached at a version address. Only versions that user versions point to are public. A user version can be moved to another closed version, normally a newer one, which changes what the public sees under that number. An object without user versions shows its latest closed version as version 1.

**Withdrawn**:
A user version hidden from the public. A withdrawn user version can be restored, unless it is permanently withdrawn. The head user version cannot be withdrawn.

**Permanently withdrawn**:
A user version that is withdrawn and can never be restored. When a version of a dark object is closed, all its user versions except the newest become permanently withdrawn, because going dark removes their files from stacks.

## Workflows

**Workflow**:
A named, ordered set of processes run for one version of an object, such as accessioning.

**Process**:
One step in a workflow, carried out by a robot or a person. A process is waiting, queued, started, retrying, completed, skipped, or in error.
_Avoid_: Step, workflow step

**Robot**:
A worker that carries out a process automatically.

**Lane**:
The priority at which a workflow's processes run: low, default, or high.

**Lifecycle milestone**:
A point in an object's life marked by completing a particular process, such as registered, opened, submitted, published, deposited, accessioned.

**Submitted**:
The lifecycle milestone at which accessioning of a version has begun. Once an object's first version is submitted, the object can no longer be purged (enforced by Argo and Argo-B3, not DSA).

**Accessioned**:
The lifecycle milestone at which accessioning of a version is complete.

**Deposited**:
The lifecycle milestone at which Preservation has stored a version. Despite its name, it marks a step in accessioning, not deposit.

**Current error**:
A Process in error in the latest version of its workflow. It stops being current once the Process is retried, skipped or completed, or the workflow is started for a newer version.

**Error date**:
When an object's most recent current error happened. An object with no current errors has no error date.

## Life of an object

**Registration**:
Creating an object and assigning its druid. Part of deposit.

**Minting**:
Issuing a druid that has never been issued before. Part of registration.

**Accessioning**:
Moving a version's content through SDR so that it is stored, described, analyzed, and made available for access.
_Avoid_: Ingest

**Preservation ingest**:
The part of accessioning in which Preservation stores a new version as a Moab. It ends at the deposited milestone.
_Avoid_: Ingest (unqualified)

**Publish**:
Sending a version's public metadata, and its public files, to public access.

**Shelve**:
Putting a DRO's public files in stacks. Shelving happens as part of publishing, except for web archive crawls, which are shelved separately to the web archiving stacks.

**Stacks**:
The storage that public access delivers files from. Web archives have their own web archiving stacks.

**PURL**:
An object's permanent public address and identifier, such as `purl.stanford.edu/bc123df4567`.

**Version address**:
The public address of one user version of an object, such as `purl.stanford.edu/bc123df4567/version/2`.
_Avoid_: PURL (for a version's address)

**PURL page**:
The public landing page found at an object's PURL.
_Avoid_: PURL (for the page)

**Public metadata**:
The published record of an object: the public form of its metadata, as sent to public access.
_Avoid_: PURL (for the record)

**Release tag**:
A statement that an object should, or should not, appear in a particular public discovery system or the PURL sitemap.
_Avoid_: Release (unqualified)

**Public discovery system**:
A public search interface outside SDR, such as SearchWorks or EarthWorks, where release tags decide which objects appear.
_Avoid_: Discovery system (unqualified; Argo and Argo-B3 are staff discovery)

**Access**:
Who can see a DRO's PURL page and public metadata (view), and who can get its files (download).

**Dark**:
Access under which nothing about an object is public: its PURL shows only a "not available" notice, and none of its files are shelved. An object can go dark and later become public again.

**Citation-only**:
Access under which a DRO's PURL page and public metadata are public but its files are not.

**Embargo**:
A date before which a DRO has one access and after which it gets another, normally less restrictive, access.

**Embargo release**:
Lifting an embargo once its date has passed, giving the DRO its post-embargo access.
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
A staff-assigned label on an object, such as `Project : Foo`, used for grouping and reporting.

**Event**:
A record of something that happened to an object, kept as its history.
