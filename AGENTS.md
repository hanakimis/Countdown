# Agent Instructions

## TestFlight uploads

After every TestFlight upload, create an annotated tag `testflight/<CFBundleVersion>` on the commit that was built, and push it. A dashboard reads these tags to tell which branch each build came from.

The tag message is one line: `Countdown <marketing version> build <build> from <branch>`, plus ` (uncommitted changes)` if the working tree was dirty at build time.

1. **Before the build starts**, note these three, so a checkout change during the build can't mislabel it:
   ```bash
   git rev-parse HEAD              # the commit to tag
   git branch --show-current       # the branch (if empty, write "detached HEAD")
   git status --porcelain          # any output means uncommitted changes
   ```
2. **After the upload succeeds**, with those values filled in:
   ```bash
   git tag -a testflight/<build> -m "Countdown <version> build <build> from <branch>" <commit>
   git push origin refs/tags/testflight/<build>
   ```

Never move or force an existing tag. If creating or pushing the tag fails, say so; the upload still stands.
