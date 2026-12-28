# Media and temporary-source backup

This branch preserves the selected ignored recordings, top-level videos, and non-disposable files from the project's `.tmp` directory as they existed during storage cleanup. `temporary-source/` corresponds to the original `.tmp/` directory. Large assets are stored with Git LFS; fetch them with `git lfs pull` after checkout.

This archive intentionally excludes comparison PNG renders under `.tmp/real`, intermediate AVI and RGB render captures, logs, caches, Python bytecode, and generated dependency environments. Those exclusions are not covered by this branch. `TEMP-SYMLINKS.txt` records symbolic links that were not followed; `<project-root>` denotes the original pewpew project directory. The project's tracked code and its uncommitted changes are saved separately on `backup/storage-20261228-current`.
