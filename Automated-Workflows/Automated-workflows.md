# Automated workflows in Colenda

The [Colenda](https://colenda.library.upenn.edu/) software (hereafter referred to by its product name, Bulwark) has an automated workflow library built into the software.  The code for this can be found in the application's modules directory, under `lib/automated_workflows`.  

## Requirements

For all workflows except the Ingest Only workflow, the following is required for each object:

* Content packages for each object to be processed, structured according to the workflow and made available at the external filesystem location specified in the manifest
### Content packages

  * [Ingest Only](Ingest-only-workflow)
  * [Kaplan (Generic PQC)](Kaplan-workflow)
  * [Managed Masters (OPenn)](Managed-Masters-workflow)
  * [Print at Penn](Print-at-Penn-workflow)
  * [Non-standard automated workflows](Nonstandard-workflows)


* A CSV manifest with information for each object to be processed, one object described per row
  * [Example CSV manifests](examples/sample_manifests)

## Types of automated workflows

### OPenn

This automated workflow was developed to ingest materials from Penn in Hand using as [CSV manifests](sample_manifests/penn_in_hand.csv) for queuing objects to go into the repository.  It can be used to ingest any materials that are arranged on ManagedMasters in the same structure as the `0001` and `0002` collection materials on OPenn are.  

#### Manifest columns

* `id`	- The integer value of the collection identifier in OPenn.
  * Optional (in OPenn spreadsheets by default, not used by Colenda)
  * Example: `2`
* `path` - The path on OPenn to the object folder
  * Optional (in OPenn spreadsheets by default, not used by Colenda)
  * Example: `0002/mscodex1470`
* base_dir	- The base directory on OPenn and ManagedMasters of the object folder
  * Required
  * Example: `mscodex1470`
* `updated`	- Timestamp for the object's last update on ManagedMasters
  * Optional (if none is provided, the time of object creation in Bulwark will be used)
  * Example: `9/29/15 12:46:00 AM`
* `icount` - The number of TIFs associated with the object
  * Optional (recommended to prioritize objects by order of size for processing in Colenda)
  * Example: `124`

#### A note about OPenn CSV filenames

OPenn CSV manifests must adhere to the OPenn CSV filenaming convention of `$COLLECTION_$FILE` where `$COLLECTION` equals the numeric collection identifier in OPenn, such as `0001` or `0002`, and `$FILE` equals something else (this value does not matter for this process, only the prefix and the `_` separator).  This is due to an initial assumption when this module was written, that Colenda should automatically harvest OPenn collection spreadsheets directly from OPenn for use as manifests, and these would be predictably named.  This process has been altered since then for scale.

### Print at Penn

This automated workflow was developed to ingest materials from Print at Penn.  Its [CSV manifests](sample_manifests/print_at_penn.csv) are nearly identical to the OPenn-style manifests.

#### Manifest columns

* `share` - The storage share on local hardware (such as scanstore) on which the object is stored
  * Required
  * Example: `sceti-completed`
* `path` - The rest of the path on the share to the image assets and ManagedMasters spreadsheet for the objects
  * Required
  * Example: `/One_Off_Printed/FurnessPlaybills/printcoll8_box18/n105`
* `unique_identifier`	- The unique [ark identifier](https://ezid.cdlib.org/learn/#04) for the object, if one has been minted before the object is picked up by the automated workflow process
  * Optional (if omitted, a unique identifier will be minted for the object in the automated workflow process in Bulwark)
  * Example: `ark:/99999/f4321b0x`
* `timestamp`	- The time at which the Colenda content package was generated outside of the repository, used to populate the time of the object's creation in Bulwark
  * Optional (if none is provided, the time of object creation in Bulwark will be used)
  * Example: `7010572	3/9/18 16:46`
* `directive_name` - The non-opaque, meaningful name used to refer to the object outside of the repository, in workflows such as catalogging and imaging
  * Required
  * Example: `printcoll8_box18_n105`
* `status` - Indicator for which steps in the automated workflow process (repo initialization through ingestion to the front-end) should be skipped for the object
  * Optional (if none is provided, full end-to-end ingest process is assumed)
  * Example: `ingest`

### Kaplan

This automated workflow was developed to ingest materials from the Kaplan Collection, including legacy and newly-processed materials.

#### Manifest columns

* `share` - The storage share on ManagedMasters on which the object is stored
  * Required
  * Example: `kaplan`
* `path` - The rest of the path on the share to the image assets and PQC metadata spreadsheet
  * Required
  * Example: `ark+=81431=p32b7q`
* `unique_identifier`
  * Required (for Kaplan materials only, as these objects require a link between the [Collectify](http://www.collectify.com/) identifier in Mr. Kaplan's local database and the stable, unique identifier in Colenda for each object)
  * Example: `ark:/81431/p32b7q`
* `timestamp` - The time at which the Colenda content package was generated outside of the repository, used to populate the time of the object's creation in Bulwark
  * Optional (if none is provided, the time of object creation in Bulwark will be used)
  * Example: `1/12/18 11:07`
* `directive_name` - The non-opaque, meaningful name used to refer to the object outside of the repository, derived from the title in the object's descriptive metadata
  * Required
  * Example: `Receipt; L. H. Hershfield and Co.; Helena, MT; 1868 March 23;`
* `status` - Indicator for which steps in the automated workflow process (repo initialization through ingestion to the front-end) should be skipped for the object
  * Optional (if none is provided, full end-to-end ingest process is assumed)
  * Example: `fetch_metadata,extract,xml`

### Ingest Only

This workflow only performs the final step in the Colenda ingestion process, that is ingesting the content into Fedora, indexing in Solr, and making the object available for display in Blacklight.  

#### Manifest columns

Because the objects are already in Colenda by the time they can be ingested to Fedora, this workflow does not take a CSV manifest, but rather an array of IDs.  See the ["ingest only note"](../examples/sample_manifests/ingest_only) in the sample manifests directory for more information.

#### A note before getting started with Ingest Only

Before ingesting a batch of items to Fedorausing this workflow, make sure that Fedora has been restarted within the last 6 hours or so, otherwise the ingest is likely to error out and possibly corrupt the Fedora datastore.  If you're not sure about the status of this, log into the Fedora server (`colenda-back.library.upenn.int`) and restart the Fedora and Solr Docker containers using the [docker-compose stop](https://docs.docker.com/compose/reference/stop/) and [docker-compose up -d](https://docs.docker.com/compose/reference/up/).  It should come back up very quickly. If it does not, or is very slow to stop and start, this is likely a VMWare issue, and [Grover McKenzie](https://www.library.upenn.edu/people/staff/grover-mckenzie) in LTS should be consulted.

## Running workflows

Once you have a manifest, you can load the Bulwark representations into the repository, initialize an AutomatedWorkflow agent, and kick off the automated workflow process.

All objects in the manifest, one per row, will be processed by the AutomatedWorkflow agent.  The following examples work very well in a Rails console running inside the `colenda_web_1` Docker container, however they can also be scripted in the Bulwark code base and executed with `rails runner`, depending on user preference.

## Examples

Code examples for executing the four workflows follows, with additional information about each step in the code comments.

### OPenn

```ruby
#####
#
# Create Colenda representations of objects in the manifest
#
# If an object with the same directive name already exists
# in the repository, return that object's unique identifier
# rather than mint a new one
#
# Returns the unique identifiers minted/returned in the
# process, as an array of strings
#
#####
objects = AutomatedWorkflows::OPenn::Csv.generate_repos('0002_colenda.csv')

#####
#
# Initialize the AutomatedWorkflow agent, assigning it a
# workflow type, an array of object unique identifiers to
# process, the configured endpoint where the content
# packages can be found outside of Colenda, and optionally
# an array of steps to skip in the process
#
#####
agent = AutomatedWorkflows::Agent.new(AutomatedWorkflows::OPenn,
                                      objects,
                                      AutomatedWorkflows::OPenn::Csv.config.endpoint,
                                      :steps_to_skip => ['ingest'])
#####
#
# Start the workflow
#
#####
agent.proceed
```

---

### Print at Penn

```ruby
#####
#
# Create Colenda representations of objects in the manifest
#
# If an object with the same directive name already exists
# in the repository, return that object's unique identifier
# rather than mint a new one
#
# Returns the unique identifiers minted/returned in the
# process, as an array of strings
#
#####
objects = AutomatedWorkflows::Pap::Csv.generate_repos('colenda_print_at_penn.csv')

#####
#
# Initialize the AutomatedWorkflow agent, assigning it a
# workflow type, an array of object unique identifiers to
# process, the configured endpoint where the content
# packages can be found outside of Colenda
#
# Note that the P@P workflow is configured to stop just
# before ingest to Fedora by default, so if this is the
# desired workflow, it is not necessary to populate the
# :steps_to_skip optional parameter
#
#####
agent = AutomatedWorkflows::Agent.new(AutomatedWorkflows::Pap,
                                      objects,
                                      AutomatedWorkflows::Pap::Csv.config.endpoint)

#####
#
# Start the workflow
#
#####
agent.proceed
```

---

### Kaplan

While this process is called the "Kaplan workflow," it utilizes a PQC-compliant spreadsheet for source metadata and could be repurposed for automated workflows based on objects structured as the Kaplan content packages are.  To learn how these content packages are structured, contact [Doug Emery](https://www.library.upenn.edu/people/staff/douglas-emery) in Special Collections.

```ruby
#####
#
# Create Colenda representations of objects in the manifest
#
# Kaplan objects processed through the automated workflow,
# generally speaking, require a unique identifier to be
# minted before they are considered ready for the repository.  
# See note on the unique_identifier column in the section
# above on Kaplan manifest columns for more information
#
# Returns the unique identifiers returned in the process,
# as an array of strings
#
#####
objects = AutomatedWorkflows::Kaplan::Csv.generate_repos('colenda_kaplan.csv')

#####
#
# Initialize the AutomatedWorkflow agent, assigning it a
# workflow type, an array of object unique identifiers to
# process, the configured endpoint where the content packages
# can be found outside of Colenda, and optionally an array of
# steps to skip in the process
#
#####
agent = AutomatedWorkflows::Agent.new(AutomatedWorkflows::Kaplan,
                                      objects,
                                      AutomatedWorkflows::Kaplan::Csv.config.endpoint,
                                      :steps_to_skip => ['ingest'])

#####
#
# Start the workflow
#
#####
agent.proceed
```

### Ingest Only

The Ingest Only workflow requires objects to be complete in all respects in Colenda, apart from not yet having been ingested to Fedora and indexed in Solr to appear in Colenda's front-end.  It can be used on any objects generated through any automated workflow and should be the last step in the process to consider object processing complete.

```ruby
#####
#
# Select an array of unique identifier strings for the objects
# that the automated workflow agent needs for processing
#
# Examples for single, selected, and ranged queries are below
#
#
#####

# Select a non-consecutive set of objects
selected_objects = Repo.where(:id => [1,9]).pluck(:unique_identifier)

# Select one object
object = Repo.where(:id => 6680).pluck(:unique_identifier)

# Select a range of objects
objects = Repo.where(:id => 6823..6998).pluck(:unique_identifier)

#####
#
# Initialize the AutomatedWorkflow agent, assigning it a
# workflow type, an array of object unique identifiers to
# process, an empty string for the content packages location
# as these objects have moved beyond the content package
# stage, and the configured array of steps to skip for this
# process as shown
#
#####
agent = AutomatedWorkflows::Agent.new(AutomatedWorkflows::IngestOnly,
                                      objects,
                                      '',
                                      :steps_to_skip => AutomatedWorkflows.config[:ingest_only][:steps_to_skip])

#####
#
# Start the workflow
#
#####
agent.proceed
```

### ***IMPORTANT***:

After objects are ingested, use the [`marmite_harvest`](https://github.com/upenn-libraries/marmite_harvest) script to generate the IIIF manifests in order for images to appear in the front-end of Colenda.
