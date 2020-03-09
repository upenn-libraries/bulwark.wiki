## Print at Penn content packages

Print at Penn content packages are structured nearly identically to [ManagedMasters content packages](managed_masters.md).  The difference is that they are stored on the `sceti-completed` share, and are not all stored under one directory there.  Content packages are generated in-place on sceti-  

For more information on this and on the format of the `MM_Metadata.xlsx` file, consult [Jessie Dummer](https://www.library.upenn.edu/people/staff/jessica-dummer) in Special Collections.

Example:

```bash
n105/
    MM_Metadata.xlsx
    sha1manifest.txt    
    sha256manifest.txt
    data/
        printcoll8_box18_n105_body0001.tif
        printcoll8_box18_n105_body0002.tif
        printcoll8_box18_n105_body0003.tif
        printcoll8_box18_n105_body0004.tif
        printcoll8_box18_n105_body0005.tif
        printcoll8_box18_n105_body0006.tif
        printcoll8_box18_n105_body0007.tif
        printcoll8_box18_n105_body0008.tif
        printcoll8_box18_n105_body0009.tif
        printcoll8_box18_n105_body0010.tif
```
