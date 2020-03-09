# Processing batches

Batches can be processed for Fedora ingest after they have **successfully** completed steps 1 through 4.  

## IMPORTANT: Restarting Fedora and Solr

See [A note before getting started with Ingest Only](https://github.com/upenn-libraries/bulwark/wiki/Automated-workflows#a-note-before-getting-started-with-ingest-only) for this crucial step.

## Processing batches

Batches can be processed with the following syntax, executed from the Rails console or through a Ruby script (or extended within the application).

1. Select the array of ark IDs for the batch to be processed:

```bash
$ a = Batch.find($BATCH_ID).queue_list
```

Where `$BATCH_ID` is the auto-generated ID of the batch to be processed (discoverable in the Batch dashboard in Colenda).

2. Instantiate the IngestOnly workflow agent, supplying it with the array of IDs as the second argument (`a` in the example below):

```bash
$ agent = AutomatedWorkflows::Agent.new(AutomatedWorkflows::IngestOnly, a, '', :steps_to_skip => AutomatedWorkflows.config[:ingest_only][:steps_to_skip])

```

3. Kick off the workflow:

```bash
$ agent.proceed
```

4. When the batch has been successfully processed, it can be completed by calling the `wrapup` function on the batch.  This adds metadata to the batch object in the application to indicate its completion, and sends an email to the email address associated with the batch, that it has been proceed.  This can be accomplished with syntax as follows:

```bash
$ b = Batch.find($BATCH_ID)
$ b.wrapup
```

Where `$BATCH_ID` is the auto-generated ID of the batch to be processed (discoverable in the Batch dashboard in Colenda).
