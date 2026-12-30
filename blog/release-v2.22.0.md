We're excited to announce Bublik v2.22.0! <br />
The run table gets an **Untriaged** column, the dashboard, runs and history
pages **load several times faster**, and a result can be **classified from its
row**. The Runs page gets **Select All** and, in Beta, **whole important
tags**.

### What's New

**Untriaged Column** <br />
See how many unexpected results of each test nobody has classified yet.

**Faster Dashboard, Runs and History** <br />
The dashboard and history load more than 3 times faster, the Runs page more
than 4 times.

**Classify from the Result Row** <br />
Hover a failed result and classify it. The baseline is one toggle on the same
row.

**Select All Runs** <br />
Pick every run on the page in one click.

**Whole Important Tags (Beta)** <br />
The Runs table keeps each important tag on one line on a narrow screen.

**History Dates from the Legend** <br />
Change the date range without opening the search form.

**Exit TV Mode** <br />
The dashboard's TV mode has a button to leave it.

<!--truncate-->

## Highlights

### Untriaged Column

The run page showed how many results of each test were unexpected, but not how
many of them nobody has classified yet. The run table now has a column for
that:

![Untriaged column of the run table](/bublik-release/blog/img/untriaged-column.webp)

1. **Untriaged.** For each test and package, the unexpected results with no
   classification.
2. **A package's count** keeps the tests that have such results.
3. **A test's count** opens exactly those results. `Ctrl`-click, or **Expand
   results** on the root, opens them all.

Classifying a result takes it out of the count. The count is there for runs
imported before the update too, with no reimport.

The column is hidden until you pick it:

![Untriaged in the Columns menu](/bublik-release/blog/img/untriaged-columns-menu.webp)

1. Open **Columns**.
2. Pick **Untriaged**. It comes after **Abnormal**.

A project can show it by default: see the [Admin Section](#backend-update).

### Faster Dashboard, Runs and History

Building the dashboard took about a dozen database queries for each run of the
day. The Runs page and the run details got the same data the same way. This
data is now got for all runs at once, so the number of queries hardly depends
on the number of runs.

Measured on an instance with 20.5M results, on a day with 28 runs:

| Page | Before | Now |
|---|---|---|
| Dashboard, 28 runs | 3950 ms | 1095 ms |
| Dashboard, statistics not cached | 11.1 s | 1.9 s |
| Runs page, 24 runs | 1611 ms | 358 ms |
| Runs page, statistics not cached | 7513 ms | 806 ms |
| History page, 25 results | 3027 ms | 877 ms |

The pages show the same data as before.

### Classify from the Result Row

On the run page and the [Multiple](/user-guide/runs#multiple) page, hovering a
result row shows two buttons on its top edge:

![Buttons of a hovered result row](/bublik-release/blog/img/result-row-trays.webp)

1. **Use as baseline.** One button that changes in place to **Baseline**, with
   **Matches dimmed** next to it. Nothing moves when you press it.
2. **Classify** opens the [Classify](/user-guide/issues#classify) form for
   this result alone. The row doesn't have to be selected. It shows on failed
   and on classified results.

### Select All Runs

The selection popover of the Runs page has **Select All**:

![Select All in the runs selection popover](/bublik-release/blog/img/runs-select-all.webp)

1. **Select All** picks every run on the current page of the table. Press it
   again to drop them.

Runs picked before stay first, so they keep their sides in Compare. To pick
more, go to the next page and press it again. A selection holds up to 200
runs.

Opening **Multiple** or **Compare** now folds the popover into its "N runs
selected" pill, where it stayed open over the next page.

### Whole Important Tags (Beta)

On a narrow screen the Runs table squeezed **Important Tags** to a word per
line:

![Runs table with broken important tags](/bublik-release/blog/img/runs-whole-tags-off.webp)

1. **A tag broken** over two lines.

Turn on **Runs: Whole Tags** in **Settings → Beta**:

![Runs table with whole important tags](/bublik-release/blog/img/runs-whole-tags-on.webp)

1. **Each important tag** on one line, one tag per row of the cell.

A long **Metadata** value wraps instead, so the room goes to **Tags**. A very
long important tag still wraps. With the flag off the table is as before.

### History Dates from the Legend

The **Date** item of the History legend is a button:

![Date range calendar opened from the History legend](/bublik-release/blog/img/history-legend-date.webp)

1. **Click the dates** to open the calendar.
2. **Presets** from 1 Week to 1 Year.

A range or a preset applies at once and returns to the first page. The other
filters stay.

### Exit TV Mode

TV mode of the dashboard could only be left with `Esc`, which someone opening
a shared TV link had no way to know:

![Exit TV mode button](/bublik-release/blog/img/dashboard-tv-exit.webp)

1. **Exit TV mode** shows when TV mode opens and on any mouse move, click or
   key press. It fades out after 3 seconds, so an unattended screen shows only
   the dashboard.

### Smaller Improvements

- **Run table.** **Reset** keeps the columns picked in the **Columns** menu
  and their order. It collapses the rows and clears the sorting and the
  filters. `Ctrl`-click on a package's count opens the results of only the
  tests counted in that column, where it opened them for every test of the
  package.
- **Sidebar.** A long run number keeps its end in view, where the digits that
  tell runs apart are. Hover to see it whole, click to copy it:

  ![Run number in the sidebar](/bublik-release/blog/img/sidebar-run-id.webp)

  1. **Click to copy** the bare run ID.

- **Issue pages.** The rules and results pages of an issue show its number,
  which is the only name of an issue with no bug key:

  ![Issue number in the header of an issue](/bublik-release/blog/img/issue-number.webp)

  1. **The number** follows the title. The tab title starts with it.

- **Log.** The objective of a test is rendered as Markdown, as parameter
  descriptions and scenario steps are:

  ![Objective of a test on the log page](/bublik-release/blog/img/log-objective.webp)

  1. **Lists, code and emphasis** show as written. Click to copy the source
     text.

  The objective comes from the server, so line breaks and non-ASCII characters
  are right for runs already imported too.

- **Verdicts.** The verdicts of a result are listed in the order of the log.
  The order could differ after a reimport.
- **Dashboard.** A day that is still loading shows the loading skeleton, where
  it read "No data". A cell with several values lists them in the order they
  were added to the run. A live run that lost its import context is shown with
  its error, not as running.
- **Runs table.** The run ID sits on the row's top border, level with the
  comment.
- **Meta filter.** Chips and suggestions stay on one line and end in `…` when
  too long. Hover shows the whole value. A suggested revision is no longer
  split into pieces, and the key hints under the list line up.
- **Expectations.** An expectation of a rare result keeps its expected result
  after the last such result is deleted or imported again with another status.
  It used to disappear from the result.
- **Configs.** Reformatting keeps the active version of a config when it
  becomes the same as another version. The active one used to be deleted, and
  the project could get other settings.

## Admin Section

### Backend Update

1. `cd bublik`
2. `git remote update`
3. `git checkout v2.22.0`
4. `./scripts/deploy --steps per_project_conf run_services`

The `per_project_conf` step drops the removed `FILES_TO_GENERATE_METADATA`
setting from the main project configs. There are no database migrations and no
new Python requirements in this release.

To show the **Untriaged** column by default, add `untriaged` to
`RUN_STATS_COLUMNS_DEFAULT` in the main config of the project.

:::note
After the update, the cached statistics of every run that was opened hold the
new `untriaged` count, and v2.21.0 fails on them. Before going back to
v2.21.0, delete the `stats` and `stats_reqs` caches of those runs:
`python manage.py run_cache delete -d stats -d stats_reqs`, with the runs
given by `-f`, `-t` or `-i`.
:::

### Frontend Update

1. Trigger the workflow in your frontend repository
2. Synchronize the mirrors
3. `cd bublik-ui`
4. `git remote update`
5. `git checkout v2.22.0`

### Documentation Update

1. Trigger the workflow in your frontend repository
2. Synchronize the mirrors
3. `cd bublik-docs`
4. `git remote update`
5. `git checkout v2.22.0`

### Docker Instance Update

```bash
# 1. Backup the current db
task backup:create

# 2. Update the image tag in the .env file
sed -i "s/^IMAGE_TAG=.*/IMAGE_TAG=2.22.0/" .env

# 3. Pull the latest docker image
task pull

# 4. Start the docker container
task up

# 5. Enter container shell
task shell

# 6. Run the commands to update the configs
python manage.py migrate_configs
python manage.py reformat_configs
python manage.py initialize_configs
```

## Changelog

### Frontend

#### 🚀 New Feature

* **run-table:** add an Untriaged column ([535492f](https://github.com/ts-factory/bublik-ui/commit/535492f9db99571b97133e8e0a83a9d6879d0cc1))
* **issues:** show the issue number on its pages ([76cf7f2](https://github.com/ts-factory/bublik-ui/commit/76cf7f2ef3f626f5dd63eeb61ad5fb152855fc37))
* **runs:** keep important tags whole, behind a Beta flag ([1ff2212](https://github.com/ts-factory/bublik-ui/commit/1ff2212a4dc1794f344eeede725de6b849336c6e))
* **result-table:** classify a result from its row's hover tray ([0c5d54b](https://github.com/ts-factory/bublik-ui/commit/0c5d54bf13f790abf638e681fc3be77627723879))
* **result-table:** make the baseline one toggle chip over the parameters ([e68d5df](https://github.com/ts-factory/bublik-ui/commit/e68d5df579a2877e7e21f74e3908e9612e413f46))
* **dashboard:** add an Exit TV mode button ([1cd4b86](https://github.com/ts-factory/bublik-ui/commit/1cd4b860bd58789dfc1e4f8e65c69c4d17d49a39))
* **runs:** select all runs on the page ([c5be9b8](https://github.com/ts-factory/bublik-ui/commit/c5be9b8cd3ad38927d7c35e1b004df7d469f5933))
* **history:** change dates from the legend ([e4ca831](https://github.com/ts-factory/bublik-ui/commit/e4ca8319adeb5df0b1fcf77f3ed7105cfc9b7c34))
* **sidebar:** keep the end of a long run number in view, copy it with a click ([6e09b82](https://github.com/ts-factory/bublik-ui/commit/6e09b82e2794c43eafdee614098f9ab4ccd56c41))

#### 🐛 Bug Fix

* **run-table:** open only the tests counted in a column on Ctrl-click ([5e639ba](https://github.com/ts-factory/bublik-ui/commit/5e639ba0fc03b640ae8049e61262315da49dbdb3))
* **run-table:** keep a row and its badge when its count falls to zero ([32e8d1d](https://github.com/ts-factory/bublik-ui/commit/32e8d1dd6d2439bf1c3923708c080474f23539c5))
* **run:** keep the picked columns on Reset ([505dce8](https://github.com/ts-factory/bublik-ui/commit/505dce8342457ba9eaf3ed3d2999726bb5e407cb))
* **dashboard:** show loading, not "No data", while a picked day loads ([19e023f](https://github.com/ts-factory/bublik-ui/commit/19e023f13b48e36b4dc1b1c045eacf1ded88d634))
* **log:** render the test objective as markdown ([2fc1ad9](https://github.com/ts-factory/bublik-ui/commit/2fc1ad93a24529bf8c72bf9ab677f3251dc98c74))
* **runs:** fold the selection popover when opening Multiple or Compare ([36ecba8](https://github.com/ts-factory/bublik-ui/commit/36ecba8665d63be445b58c6dda889245773c3582))
* **runs:** centre the run ID chip on the row's border, as the comment chip is ([dc94990](https://github.com/ts-factory/bublik-ui/commit/dc94990af916fbed130654464eae0913ab657c6e))
* **meta-filter:** keep chips, suggestions and hints on one line ([ef67677](https://github.com/ts-factory/bublik-ui/commit/ef67677ee65ed0ce9f160d56a279703cf387886a))

---

### Backend

#### 🚀 New Feature

- **run:** count untriaged results in run statistics ([5a70e54](https://github.com/ts-factory/bublik/commit/5a70e54d71ad4762e652be57c161eac0aab0b5fd))
- **result:** filter results by untriaged ([c6fec3e](https://github.com/ts-factory/bublik/commit/c6fec3e76c69d3f95ae1fb99eb94cdea72be342f))
- **result:** give the objective in the details of a result ([0dd0427](https://github.com/ts-factory/bublik/commit/0dd0427ea603887c05d8149c52ca22bf5b68458e))

#### 🐛 Bug Fix

- **dashboard:** fix conclusion of live runs that lost their import context ([54e7e37](https://github.com/ts-factory/bublik/commit/54e7e37e86336f1d543c392092689459c25c4d6d))
- **importruns:** fix server errors being taken for missing run files ([c26fee7](https://github.com/ts-factory/bublik/commit/c26fee7b05a7a42d6d08f0b1a5de05eb066860c7))
- **importruns:** fix hashes not matching saved metas after errors ([ceb421b](https://github.com/ts-factory/bublik/commit/ceb421b9050b63221ae06b90571516b14447fc3f))
- **management:** fix active config being replaced after reformatting ([de1eb62](https://github.com/ts-factory/bublik/commit/de1eb62bf14c199a0585d1cdd10c0f61e1fc6288))
- **result:** show verdicts in the order of the log ([881af16](https://github.com/ts-factory/bublik/commit/881af169e83ea5bfa88ac9844636a90cacf06712))
- **meta:** keep expectations from losing their expected results ([5163153](https://github.com/ts-factory/bublik/commit/5163153db897c7d87eb2ef01ac9d8efe055b36b7))

#### ⚡ Performance

- **dashboard:** improve performance by getting sources of all runs at once ([c647f67](https://github.com/ts-factory/bublik/commit/c647f6745b59cabf074b15355b173fd95edd7b52))
- **dashboard:** improve performance by fetching metas of all runs at once ([780b721](https://github.com/ts-factory/bublik/commit/780b721cc08842735345c0ac6556ef2c2b35a2c3))
- **run stats:** improve performance by getting states of all runs at once ([e20879d](https://github.com/ts-factory/bublik/commit/e20879df3561b759f2b0acddeeeed7ad670d76ad))
- **report:** speed up finding report configs applicable to runs ([bab4b2f](https://github.com/ts-factory/bublik/commit/bab4b2fbc70c1313237ae4aade4323fd0930145f))

#### ♻️ Code Refactoring

- **importruns:** remove outdated error-prone metadata generation ([90b6d83](https://github.com/ts-factory/bublik/commit/90b6d831ff27823e829ff8e848ece76c77dd52c1))
- **config:** remove unused setting for metadata generation files ([6d93e7b](https://github.com/ts-factory/bublik/commit/6d93e7beb24b083eee07060ac573d63ea428a8d2))
- **cache:** remove the never filled dashboard cache key ([04bc51d](https://github.com/ts-factory/bublik/commit/04bc51d2c9d11ddb645c8d05b52084e84dc835a1))
- **dashboard:** prepare API module for independent evolution ([cff0d41](https://github.com/ts-factory/bublik/commit/cff0d4114001d45d504b682c8ed5c9f1e0374d34))
- **dashboard:** introduce DTO-based service contracts ([96afe48](https://github.com/ts-factory/bublik/commit/96afe48dde43904332126a8de9b67eb57dbb5450))
- **dashboard:** drop RetrieveModelMixin from DashboardViewSet ([e7d3f72](https://github.com/ts-factory/bublik/commit/e7d3f72ea345068b2cd7856b56b6d5a7ac119253))
- **analytics:** prepare API module for independent evolution ([1caf348](https://github.com/ts-factory/bublik/commit/1caf348b8bd0d26ff3ec52731f49a89e6cf0e18d))
- **analytics:** introduce DTO-based service contracts ([a4e8dd5](https://github.com/ts-factory/bublik/commit/a4e8dd546120f8e02828f9a7c849b00b681c2566))

#### 📦 Chores

- **dashboard:** align OpenAPI schemas with actual API responses ([3f6e055](https://github.com/ts-factory/bublik/commit/3f6e055b2dfe352050c8df32fcc1d4718f61f3eb))
- **analytics:** align OpenAPI schema with actual API response ([3e490c9](https://github.com/ts-factory/bublik/commit/3e490c940562afec52b1704f7d391f328b3542f8))

---

### Docker

#### 🐛 Bug Fix

- **bootstrap:** bring the config templates up to the current formats ([90c0baa](https://github.com/ts-factory/bublik-docker/commit/90c0baa3b9b1c39c8f564d854f84aca4ed7a84ac))
- **bootstrap:** leave TLS off for the local mail server ([c4f65ca](https://github.com/ts-factory/bublik-docker/commit/c4f65cad17a8115b907fa0ca3b7b5e0b105ba2d3))
