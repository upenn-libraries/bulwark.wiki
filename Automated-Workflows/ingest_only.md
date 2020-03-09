## Ingest Only

The Ingest Only workflow operates on objects that have already been processed from content packages, and only ingests and indexes these Colenda representations to Fedora/Solr/Colenda's front-end. An empty string should be passed as this workflow's content package endpoint.

See [the Automated workflows in Colenda](../automated_workflows.md) for more context on the example below.

Example:
```ruby
agent = AutomatedWorkflows::Agent.new(AutomatedWorkflows::IngestOnly,
                            a, '',
                            :steps_to_skip => AutomatedWorkflows.config[:ingest_only][:steps_to_skip])

```
