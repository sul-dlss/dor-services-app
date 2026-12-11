# Glossary

**Virtual object**: An item whose structure is an ordered list of other items rather than its own files.

**Constituent**: An item listed in a virtual object's structure. An item is a *constituent of* every virtual object whose current (head) version lists it, including one with an open, not-yet-accessioned version.

**Workflow template**: The definition of a workflow: its name and its Processes, with each Process's prerequisites, Milestone, and starting status. Templates are JSON files in `config/workflows/`; creating a workflow for an object version creates a workflow step for each Process in its template.

**Milestone**: A notable point in an object version's life (e.g., registered, submitted, accessioned), reached when the workflow step for a Process that carries it is completed or skipped. The code calls a Milestone a "lifecycle" (the `lifecycle` field in a Workflow template and on a workflow step).

**Current error**: A Process in error in the latest version of its workflow. It stops being current once the Process is retried, skipped or completed.

**Error date**: When an object's most recent current error happened. An object with no current errors has no error date.

**Deposit**: Getting content and metadata into SDR, whether by self-deposit, ETD submission, staff batch, web archive crawl, or API.

**Repository**: The part of SDR that is the system of record for objects: registration, versioning, accessioning, and Preservation.

**Preservation**: Keeping every version of an object in durable, audited, replicated storage.

**External system**: A system outside SDR that SDR reads from or publishes to, such as the catalog, DOI registration, or public access.
