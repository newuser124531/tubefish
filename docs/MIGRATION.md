# Public repository and private archive

The public `newuser124531/tubefish` project starts with the reviewed 0.5.5 source and release. Its initial history contains one anonymous commit. Future maintenance commits and releases accumulate normally.

The previous repository and its development history remain private as `newuser124531/tubefish-private`. Reusing the original name disables GitHub redirects to that archive. Existing private checkouts must deliberately change their remote:

```sh
git remote set-url origin https://github.com/newuser124531/tubefish-private.git
```

For public development, start a fresh checkout instead of pushing old private history:

```sh
git clone https://github.com/newuser124531/tubefish.git
```

The public release retains the exact reviewed 0.5.5 RPM. Its runtime source matches the initial public tree; release-review and migration documentation were added after the binary build. The original build source is provided separately with the release. No earlier repository history, tags or development releases are imported.
