---
title: Release Archives
---

# Release Archives

The UI and the documentation are built once per release and attached to the
GitHub release of their repository. A deployment downloads the archive and
unpacks it, so a server holds one version, and no build tools are needed on it.

| What          | Release of                                                              | Files                                                         |
| ------------- | ----------------------------------------------------------------------- | ------------------------------------------------------------- |
| UI            | [bublik-ui](https://github.com/ts-factory/bublik-ui/releases)           | `bublik-ui.tar.gz`, `bublik-ui-sourcemaps.tar.gz`, `*.sha256` |
| Documentation | [bublik-release](https://github.com/ts-factory/bublik-release/releases) | `bublik-docs.tar.gz`, `bublik-docs.tar.gz.sha256`             |

Each archive holds one directory, `bublik-ui/` or `bublik-docs/`, with a
`VERSION` file inside. The source maps of the UI come separately to keep the
download small: unpack them into the same place to have them next to the
files.

The file names carry no version, so both addresses work:

```
https://github.com/ts-factory/bublik-ui/releases/latest/download/bublik-ui.tar.gz
https://github.com/ts-factory/bublik-ui/releases/download/v2.21.0/bublik-ui.tar.gz
```

## Deploying

The deploy script of the backend has a step for each archive. A step
downloads the archive, checks its checksum and puts the build in place of
`bublik-ui/` or `bublik-docs/` in the Bublik home directory:

```bash
./scripts/deploy --steps ui_release docs_release
```

The latest release is taken. To take another one, name its tag:

```bash
BUBLIK_UI_VERSION=v2.21.0 BUBLIK_DOCS_VERSION=v2.21.0 \
  ./scripts/deploy --steps ui_release docs_release
```

The Docker images are built from the sources of the same tags and need no
archive.

### Moving a server that has Git clones

Servers deployed before the archives keep `bublik-ui/` and `bublik-docs/` as
clones of the `bublik-frontend` and `bublik-docs` repositories. After updating
the backend, replace them and render the configs that point at them:

```bash
./scripts/deploy --steps ui_release docs_release django_settings \
                         nginx_conf run_side_servers run_services
```

## One Build for Every URL Prefix

A build does not know the URL prefix of the deployment it will be served at
(`/bublik`, `/bublik/test`, none at all). Each one leaves a mark where the
prefix belongs, and the server fills it in as it serves the files.

**UI.** The files refer to each other with relative paths, and `index.html`
carries the path of the app in one tag:

```html
<base href="/v2/" />
```

That is right for a deployment at the site root. For any other, nginx replaces
the tag as it serves `index.html`:

```nginx
location /bublik/v2/ {
    alias /opt/bublik/bublik-ui/;
    try_files $uri /bublik/v2/index.html;
    sub_filter '<base href="/v2/" />' '<base href="/bublik/v2/" />';
    sub_filter_once on;
}
```

**Documentation.** Docusaurus writes the path of a site into its pages, so the
site is built for `/__bublik_url_prefix__/docs/`. Bublik puts the URL prefix in
place of `/__bublik_url_prefix__` in the pages it serves. To host the site as
plain files instead, replace it once after unpacking:

```bash
grep -rlZ __bublik_url_prefix__ bublik-docs \
  | xargs -0 sed -i 's|/__bublik_url_prefix__|/bublik|g'
```

Use an empty replacement for a site root.
