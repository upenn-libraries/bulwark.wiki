## Ingest Only

Ingest only workflows do not require manifests.  The array of unique identifiers should be acquired in the Ruby console and assigned to the proper variable for the AutomatedWorkflow agent to operate on the selected objects.

Example:

```ruby
a = Repo.where(:id => 6823..6998).pluck(:unique_identifier)
```
