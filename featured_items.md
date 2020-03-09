# Adding/changing "Featured Items" in Colenda

This document describes how to make changes to the "Featured Items" slideshow on the [homepage of Colenda](https://colenda.library.upenn.edu/).

## How to add items

1. Select the object in Colenda that you'd like to add to the slider.  [Example](https://colenda.library.upenn.edu/catalog/81431-p3r785n77).  Record the link and save the representative image that you'd like to use in the slider.  You can save the image with the "download" icon in the Universal Viewer, selecting "Whole image."

![Universal Viewer with download icon highlighted](images/sample_uv.png)

2. In your image editor of choice (suggestion [Pixlr](https://pixlr.com/x/) is free and available online), create a cropped view of the image that is `900 x 250` pixels.  This is the view that will display in the slider.  Save the image locally with the `png` file extension.

Example image (note size and filename) below:

![cropped view of a trade card](images/banner25.png)

3. Create a [YML file](https://www.tutorialspoint.com/yaml/yaml_basics.htm) with information to populate that image's entry in the slider.  

[Example](examples/sample_manifests/banner25.yml) below:

```yml
---
:id: banner25
:title: Trade card; J. Cohn, Proprietor, Paradise Store; Stockton, California, United States; undated;
:filename: banner25.png
:link: https://colenda.library.upenn.edu/catalog/81431-p3r785n77
```

The values of the YML file should be populated as follows:

* `:id` - the unique ID for the image's entry in the slider.  This can correspond to the filename.
* `:title` - the title to display over the image in the slider
* `:filename` - the name of the cropped banner image you've created, including the file extension.  Make sure this filename is **unique from all other images currently being used in the slider**.
* `:link` - The full URL to the object in Colenda that the image on the slider links to.

4. Upload the banner image file to the `/featured` directory on the `colenda01` server and its YML manifest to the `/featured/manifests` directory.  Only images referenced in manifests in the `/featured/manifests` directory will be picked up by the slider.

5. Refresh the homepage.  Images appear in alphanumeric order according to their ID, so your image will appear accordingly.  No Docker services need to be restarted for this to update.

Example of image in the slideshow:

![Colenda homepage with updated image slider reflecting the new image entry](images/homepage.png)

## How to remove items

1. Navigate to the `/featured` directory on the `colenda01` server.  

2. Remove the banner image from the `/featured` directory and its corresponding YML file from the `/featured/manifests` directory on the server.

3. Refresh the homepage.  Images appear in alphanumeric order according to their ID, so your image will be removed from its slot.  No Docker services need to be restarted for this to update.
