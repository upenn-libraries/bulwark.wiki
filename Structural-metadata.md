# Enhancing structural metadata

This document describes workflows for recording and exposing enhanced structural metadata when available for objects in Colenda.

## Checking availability

Each repo has an attribute called `images_to_render` which serializes metadata from the associated versioned preservation XML as JSON embedded in the front-end of Colenda, which supplies data for the Universal Viewer there.

Not all objects have this data available, or recorded.  The `images_to_render` attribute is a hash, and when IIIF-compliant image data is available, it is recorded under the 'iiif' key.

Example:

```ruby
Repo.find($REPO_ID).images_to_render['iiif'].present?
```

## Updating for display

An optional Repo method in Colenda, `set_image_data`, is available to extract metadata from preservation XML. [Example object in Colenda with structural descriptive metadata in metadata sources, preserved in XML and exposed in the front-end](https://colenda.library.upenn.edu/catalog/81431-p3q59n).

The above check will pass for objects with IIIF-compliant image metadata serialized on the repo but the  `set_image_data` method will break when additional structural metadata isn't available.  The anticipated error message should be something like the following:

```bash
MetadataBuilder Load (1.2ms)  SELECT  `metadata_builders`.* FROM `metadata_builders` WHERE `metadata_builders`.`repo_id` = 15 LIMIT 1
MetadataSource Load (1.5ms)  SELECT `metadata_sources`.* FROM `metadata_sources` WHERE `metadata_sources`.`metadata_builder_id` = 15
NoMethodError: undefined method `user_defined_mappings' for nil:NilClass
from /home/app/webapp/app/models/repo.rb:385:in `set_image_data'
```

* [Example script for updating a range of repos with available structural metadata](examples/ruby/set_image_data.rb)

Regenerate the IIIF manifest after the `set_image_data` method is complete.  Example:

```bash
curl http://mdproc.library.upenn.edu:9292/records/$FEDORA_NAME/create?format=iiif_presentation
```

Where `$FEDORA_NAME` is the Fedora-formatted identifier name of the repo being processed.

### Example displays

Additional structural metadata (left-to-right, index tab):

![Left-to-right Universal Viewer display](images/ltr.png)

Additional structural metadata (right-to-left, thumbnails tab):

![Right-to-left Universal Viewer display](images/rtl.png)

Default, no additional structural metadata:

![Default Universal Viewer display](images/ljs201.png)

## Recording new metadata

Repos can have additional metadata recorded from associated metadata sources that have data in any of the following attributes in their `user_defined_mappings` attribute hash:

* page_number
* file_name
* description
* tocentry_data

To add terms for metadata extraction, [update the hash settings in the bulwark code](https://github.com/upenn-libraries/bulwark/blob/d47091008ce888b25db20bb35d0fd027164e3064/app/models/repo.rb#L387-L392).

*****IMPORTANT*****:

These checks are currently only available for metadata sources of `structural_bibid` types.  These are present in materials from [Penn in Hand](https://colenda.library.upenn.edu/?f%5Bcollection_sim%5D%5B%5D=Penn+in+Hand%3A+Selected+Manuscripts).  [Update this code in bulwark](https://github.com/upenn-libraries/bulwark/blob/d47091008ce888b25db20bb35d0fd027164e3064/app/models/repo.rb#L384) to add support for other metadata source types.

Note that not all Penn in Hand objects have yet been updated as of this writing.
