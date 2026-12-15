# Mythos website

The Mythos website is available at https://kayeark.github.io/mythos/.

## Local development

The website source is in `website/template.html`. Palette data are generated from the package files.

To rebuild the website, run the following from the repository root:

```bash
python3 tools/build-website.py
```

To preview it locally:

```bash
open website/index.html
```

The R package reference and vignettes are generated using pkgdown.

The website can be deployed through the GitHub Pages workflow.