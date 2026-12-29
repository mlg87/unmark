# Website

Unmark's website is <https://unmark.masoncod.es/>. Its source is `sites/unmark` in [`mlg87/masoncodes-sites`](https://github.com/mlg87/masoncodes-sites), and that repository's [`docs/hosting.md`](https://github.com/mlg87/masoncodes-sites/blob/main/docs/hosting.md) describes how it is hosted and published.

The Site workflow here, [`.github/workflows/site.yml`](../.github/workflows/site.yml), republishes it. The Release workflow dispatches it after each release, so the download button names the new version. To run it by hand:

```sh
gh workflow run site.yml --ref main
```
