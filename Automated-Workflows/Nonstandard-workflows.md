# README for `colenda_workflow_scripts`

## Non-standard automated workflows

This workflow borrows from the AutomatedWorkflows::Kaplan workflow.  It is intended for processing objects such as Marian Anderson Collection objects that are staged for automatic processing on sceti-completed or scanstore-rescue shares.

---

### Step 1

Access the manifest and copy it into the `colenda_web` Docker container.

Initialize the repos with the Kaplan workflow:

```ruby
a = AutomatedWorkflows::Kaplan::Csv.generate_repos('$CSV')
```

Where `$CSV` is the CSV manifest copied into the Docker container.

NOTE: If there are ark IDs in the `unique_identifier` column of the manifest, spot-check to ensure that these arks are the ones being used to create the repositories in the Colenda admin interface.

---

### Step 2

If needed, fix the endpoints associated with each newly-minted repo.  Each repo has an attribute accessor called `endpoint`.  This is an array of Endpoint Ruby objects modeled in bulwark.  The `source` attribute of each endpoint should be adjusted to point to the correct fileshare in the Docker container, mounted within `/fs`.

Transform the path to be correct.  First exit the console and inspect the filesystem to ensure the correct path substitution.

Create a Ruby script to run in the `colenda_web` Docker container for en masse transformation.  

* [Example script for source substitution from Kaplan to scanstore-rescue](../examples/ruby/change_endpoints_base.rb)

Note: By default, the `assets` endpoint type for Kaplan is configured to look in a subdirectory called `data` in each object's source path.  This should be removed for non-Kaplan items during this process.

* [Example script for "data" directory removal for non-Kaplan items](../examples/ruby/change_endpoints_assets.rb)

Execute the script:

```bash
bundle exec rails runner $SCRIPT
```

Where `$SCRIPT` is the name of the Ruby script in the container to be executed within a Rails context.

---

### Step 3

Reset the `problems` attribute for each endpoint to an empty hash.  Save each endpoint and its parent repo.

* [Example syntax in lines 8 through 10 of this script](../examples/ruby/change_endpoints_assets.rb)

---

### Step 4

Reopen a Rails console, fetch the array of ark IDs as `a` array.  Example:

```ruby
a = Repo.where(:id => $ID_START..$ID_END).pluck(:unique_identifier)
```

Recommended: record these arks in a flat text file, formatted as Fedora identifiers, for generating the [IIIF manifest post-harvest](https://github.com/upenn-libraries/marmite_harvest) after ingest.

---

### Step 5

Initialize the AutomatedWorkflow agent -

```ruby
agent = AutomatedWorkflows::Agent.new(AutomatedWorkflows::Kaplan,a, "/fs/scanstore_rescue", :steps_to_skip => ['ingest'])
```

Note: the third argument is the root endpoint mapped into the container that the agent uses to orchestrate processing.  Ensure this is configured based on the value of the "share" column in the CSV manifest.  In the example above, this corresponds to the `scanstore-rescue` share value.

Standard share values in the manifests correspond to the following values for filesystem paths mapped into the `colenda_web` container:

|Share value|Path in container|
|-|-|
|scanstore-rescue|/fs/scanstore_rescue|
|kaplan|/fs/automate_kaplan|
|managed-masters|/fs/automate|
|sceti-completed|/fs/automate_pap|
|sceti-completed-2|/fs/automate_sceti_completed_2/Temporary_sceti-completed|

---

### Step 6

Kick off the workflow -

```ruby
agent.proceed
```

You should see output something like the following:

```bash

  git config --global user.name "Your Name"

  to set your account's default identity.
  Omit --global to set the identity only in this repository.

  fatal: unable to auto-detect email address (got 'root@8671d7e77307.(none)')
    Endpoint Load (0.5ms)  SELECT  `endpoints`.* FROM `endpoints` WHERE `endpoints`.`repo_id` = 16418 AND `endpoints`.`content_type` = 'metadata' LIMIT 1
  Partial transfer due to error
  Counting objects: 34, done.
  Delta compression using up to 8 threads.
  Compressing objects: 100% (28/28), done.
  Writing objects: 100% (34/34), 2.99 KiB | 0 bytes/s, done.
  Total 34 (delta 9), reused 0 (delta 0)
  To /fs/pub/data/UPENNLIB_[Concert_program_[1943-02-18]]_ark81431p37m0409c.git
     eeda802..67b390f  git-annex -> git-annex
     a0c3cbc..9680553  master -> master
    Endpoint Load (0.7ms)  SELECT  `endpoints`.* FROM `endpoints` WHERE `endpoints`.`repo_id` = 16418 AND `endpoints`.`content_type` = 'assets' LIMIT 1
  ...
```

When you hit the image assets derivative generation step (step 4 in Colenda admin), you should see output something like the following for each image:

```bash
...
identify: Wrong data type 3 for "PixelXDimension"; tag ignored. `TIFFReadCustomDirectory' @ warning/tiff.c/TIFFWarnings/881.
identify: Wrong data type 3 for "PixelYDimension"; tag ignored. `TIFFReadCustomDirectory' @ warning/tiff.c/TIFFWarnings/881.
identify: Incompatible type for "FileSource"; tag ignored. `TIFFFetchNormalTag' @ warning/tiff.c/TIFFWarnings/881.
identify: Incompatible type for "SceneType"; tag ignored. `TIFFFetchNormalTag' @ warning/tiff.c/TIFFWarnings/881.
identify: Unknown field with tag 42033 (0xa431) encountered. `TIFFReadCustomDirectory' @ warning/tiff.c/TIFFWarnings/881.
mogrify: Wrong data type 3 for "PixelXDimension"; tag ignored. `TIFFReadCustomDirectory' @ warning/tiff.c/TIFFWarnings/881.
mogrify: Wrong data type 3 for "PixelYDimension"; tag ignored. `TIFFReadCustomDirectory' @ warning/tiff.c/TIFFWarnings/881.
mogrify: Incompatible type for "FileSource"; tag ignored. `TIFFFetchNormalTag' @ warning/tiff.c/TIFFWarnings/881.
mogrify: Incompatible type for "SceneType"; tag ignored. `TIFFFetchNormalTag' @ warning/tiff.c/TIFFWarnings/881.
mogrify: Unknown field with tag 42033 (0xa431) encountered. `TIFFReadCustomDirectory' @ warning/tiff.c/TIFFWarnings/881.
...
```

---

## Additional resources

* [Automated workflows in Colenda - official documentation](https://gitlab.library.upenn.edu/katherly/workflows_documentation/blob/master/colenda/automated_workflow.md)
* [Generating IIIF manifests with `marmite_harvest`](https://github.com/upenn-libraries/marmite_harvest)
