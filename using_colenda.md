## Using Colenda

***NOTE - THIS DOCUMENTATION IS OUTDATED AND DEPRECATED IN FAVOR OF NEW DOCUMENTATION UNDER CONSTRUCTION, 11/2019***

Once a git repo has been created in the Colenda web interface, you are ready to start using it to put content on Ceph.

### Cloning a remote

To begin using this remote for the first time, run the following command from the terminal:
```bash
git clone ssh://$SERVERNAME:$PORT/fs/pub/data/Test_Repo.git
cd Test_Repo
./.repoadmin/bin/init.sh

```

Your local clone of the git repo is now ready to use.  

### Checking files into Ceph

Once the content that you wish to add is in the assets subdirectory in the local git repository, use the following command to add the content to the git repository:
```bash
cd Test_Repo
git annex add data/assets/*.tif
```
You should see the following output from this command:
```bash
add ljs_255_wk1_body0001.tif ok
add ljs_255_wk1_body0002.tif ok
(recording state in git...)
```
NOTE: In this example, we're adding all of the files ending with the extension `.tif` inside of the `data/assets` subdirectory.

Once content is added to the git repository, we finalize the changes by using the `git commit` command as follows:
```bash
git commit -a -m "Added tifs for Test_Repo"
```
You should see the following output from this command:
```bash
[master xxx] Added tifs for Test_Repo
 2 files changed, 2 insertions(+)
 create mode 120000 data/assets/ljs_255_wk1_body0001.tif
 create mode 120000 data/assets/ljs_255_wk1_body0002.tif
```
NOTE: The phrase `"Added tifs for Test_Repo"` in the example is the commit message, a short message describing the files you are adding in the `git annex add` command.

Finally, we issue two commands to copy the files from our git repository to the remote, and to Ceph:

Enter the following command to push the changes to Colenda:
```bash
git push origin master git-annex
```

You will be prompted for the `gitannex` password.  Once you have entered it, you should see something similar to the following output from this command:
```bash
Counting objects: 41, done.
Delta compression using up to 4 threads.
Compressing objects: 100% (34/34), done.
Writing objects: 100% (41/41), 3.63 KiB | 0 bytes/s, done.
Total 41 (delta 17), reused 1 (delta 0)
To ssh://$SERVERNAME:$PORT/fs/pub/data/Test_Repo.git
   737db6f..7982964  git-annex -> git-annex
   3bc7996..3fea499  master -> master
```
Finally, we copy the tifs to Ceph with the following command:
```bash
git annex copy data/assets/*.tif --to ceph01
```

You should see output similar to the following from this command:
```bash
copy data/assets/ljs_255_wk1_body0001.tif (checking ceph01...) (to ceph01...)
copy data/assets/ljs_255_wk1_body0002.tif (checking ceph01...) (to ceph01...)
ok                      
(recording state in git...)
```
NOTE: Files are transferred to git over the network.  Many large files may take some time.

### Copying files down from Ceph

To copy files down from Ceph onto your workstation, issue the following command:
```bash
cd Test_Repo
git annex get data/assets/ljs_255_wk1_body0002.tif
```
Once you've issued this command, you should see the following output:
```
get data/assets/ljs_255_wk1_body0002.tif (from ceph01...)
(checksum...) ok        
(recording state in git...)
```
In the example above, the single tif at `data/assets/ljs_255_wk1_body0002.tif` within the `Test_Repo` git repository is fetched from Ceph.  The get command pulls data over the network, so it is important to select specific files when requesting data from Ceph rather than everything in a directory for efficiency of workflow.

### Other useful commands to know

`git log` - Display all git commit messages for the repo, from newest to oldest.

`git annex list` - Visually display where files in the repository are currently located.  

In the example below, all of the files listed are in Ceph, as indicated by the `X`, and the file `data/assets/ljs501_wk1_front0004.tif` is on Ceph and the local git repository.  The file `ljs489_wk1_body0001.tif` is present in the local git repository but not on Ceph.

```bash
here
|origin
||ceph01
|||web
||||bittorrent
|||||
__X__ .derivs/.keep
__X__ .repoadmin/fs_semantics
__X__ README.md
__X__ data/assets/ljs201_test_ref_1.tif
__X__ data/assets/ljs201_wk1_body0001.tif
__X__ data/assets/ljs201_wk1_body0002.tif
X____ data/assets/ljs489_wk1_body0001.tif
X_X__ data/assets/ljs501_wk1_front0004.tif
__X__ data/assets/ljs_255_wk1_body0001.tif
__X__ data/assets/ljs_255_wk1_body0002.tif
```
NOTE: Only files that have been added to the git repository using the `git annex add` and `git commit` commands as detailed above will be reflected in this list.  If you have files present in the git repo that do not show up here, they have likely not yet been added/committed.
