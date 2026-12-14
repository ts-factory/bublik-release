We're excited to announce Bublik v2.21.0! <br />
AI agents connected to the **MCP server**, and the **chat assistant**, can now
do triage work: classify failures, manage issues and rules, and comment on runs
and tests. The run table gets a **Duration** column, the Runs table shows each
**run ID**, and **undefined measurement values** read N/A instead of 0.

### What's New

**Write Tools for Agents and the Chat** <br />
Ask an agent to classify a run's failures, follow an issue or comment on a run,
and it does it as you. It's off until an administrator turns it on.

**Duration Column** <br />
See how long each package and test took on the run page, and sort by it.

**Run ID on the Runs Table** <br />
Every row shows its run ID, and a click copies it.

**Undefined Measurement Values** <br />
A value that is not a number reads N/A and leaves a gap in the chart.

**Dashboard Grid for Everyone** <br />
The grid table leaves Beta and replaces the old dashboard table.

**Multiple Runs Page** <br />
Runs of different parts of a suite merge into one row per test, and run tabs
that don't fit fold into a menu.

<!--truncate-->

## Highlights

### Write Tools for Agents and the Chat

Until now an agent connected to the [MCP server](/configuration/mcp), and the
chat assistant, could only read. Now they can also:

- **Triage a run.** "Which failures of this run aren't classified yet?", then
  classify them under an existing issue or a new one. A rule made this way
  keeps classifying later runs.
- **Follow an issue.** List issues by state, category, date or test, see every
  result classified under one across runs, close or reopen it, link it to a
  bug.
- **Manage rules.** Create a rule, change what it matches, switch it off and
  on, delete it, or apply the project's rules to a run imported before they
  existed.
- **Search History by classification.** Only the results under an issue, of a
  category, the explained ones, or the failures nobody has triaged.
- **Comment** on runs and tests, and **mark a run compromised** with a comment
  and a bug reference.
- **Administer** (administrators only): read and edit configs with their
  versions and schemas, create, rename and delete projects.

Every change is made as you and follows the same permission rule as the
matching button in the UI. The server now has 50 tools, where it had 27: 29
reads, 14 writes and 7 admin tools.

#### Who May Call What

| Tools | Needs |
| --- | --- |
| Read tools | Nothing, as before |
| Run comment and compromised mark | An access token |
| Test comments | A token and the `manage_test_comments` permission in the project |
| Issues, rules and classification | A token and the `manage_issues` permission in every project touched |
| Configs and projects | An administrator's token |

An agent is only offered the tools it may call. Without a token it sees the
read tools alone.

#### How to Get Write Access

1. **Have the write tools turned on.** They're off by default. An administrator
   turns them on for the MCP server, see [Backend Update](#backend-update) or
   [Docker Instance Update](#docker-instance-update).
2. **Create an access token.** Open **Settings → Access Tokens** from the
   account menu, click **New token** and copy it. It's shown only once. See
   [Access Tokens](/blog/release-v2.20.3#access-tokens) in v2.20.3.
3. **Give the token to your MCP client** as an `Authorization: Bearer` header.
   The examples read it from a `BUBLIK_TOKEN` environment variable, so it
   stays out of your config files.

   **OpenCode:**

   ```json
   {
     "bublik-mcp": {
       "type": "remote",
       "url": "https://<bublik_url>/mcp",
       "oauth": false,
       "headers": {
         "Authorization": "Bearer {env:BUBLIK_TOKEN}"
       }
     }
   }
   ```

   **Claude Code:**

   ```json
   {
     "bublik-mcp": {
       "type": "http",
       "url": "https://<bublik_url>/mcp",
       "headers": {
         "Authorization": "Bearer ${BUBLIK_TOKEN}"
       }
     }
   }
   ```

   **Codex:**

   ```toml
   [mcp_servers.bublik-mcp]
   url = "https://<bublik_url>/mcp"
   bearer_token_env_var = "BUBLIK_TOKEN"
   ```

   The **MCP client setup** block shown with a new token has the same
   snippets with your token and URL filled in.
4. **Check your permissions.** Administrators may do everything. Other users
   may classify and manage issues in a project only when its `per_conf` lists
   `manage_issues` in `NOT_PERMISSION_REQUIRED_ACTIONS`, and comment on tests
   when it lists `manage_test_comments`:

   ```json
   "NOT_PERMISSION_REQUIRED_ACTIONS": ["manage_issues", "manage_test_comments"]
   ```

   Ask an administrator if your project's config doesn't list them.
5. **Restart the client** and ask it which Bublik tools it has. Tools such as
   `classify_results` or `edit_run_comment` should be among them.

The **chat assistant** needs no token: it acts as the user signed in, with
that user's permissions. Its write tools are turned on separately, see
[Backend Update](#backend-update) or
[Docker Instance Update](#docker-instance-update).

:::warning
The chat is told to ask before it removes or replaces anything, but that is an
instruction, not a guard. Logs, comments and issue titles are text anyone may
have written, so the write tools are off until an administrator turns them on.
An agent can do whatever your token can do, so give each client its own token
and revoke it when it's no longer needed.
:::

#### Renamed and Removed Tools

Eight read tools only differed from another by a default or by which half of
an answer they returned. A client or prompt that names one of them has to
switch:

| Removed | Use instead |
| --- | --- |
| `get_dashboard_today` | `get_dashboard` without a date |
| `get_latest_dashboard_date` | `get_dashboard` without a date: the answer has the date |
| `get_history_grouped` | `get_history` with `group_by_iteration=True` |
| `get_log_line` | `get_log_lines` with the line as `start_line` and `end_line` |
| `get_log_html_url` | `get_log_urls`, the `html_url` field |
| `get_result_artifacts_and_verdicts` | `get_result_details` |
| `list_runs_today` | `list_runs` with today as `start_date` and `finish_date` |
| `get_project` | `list_projects` |

Other tool changes:

- `get_history` and `get_run_leaf_results` filter by issue and category, and
  show the issues of each result.
- `get_result_details` returns its parameters again, which came back empty.
- `get_log_overview` names the depth column of the scenario log, so the
  columns after the line number are read under the right names. It also shows
  the descriptions of the parameters and the scenario outline, when the log
  has them.
- Log lines name the measurement they hold, such as
  `[MEASUREMENT: throughput]`.
- The log tools read a log with fields they don't know, where they failed on
  the whole log.
- What a tool refuses reaches the agent as a plain message, such as
  `state: Expected any of: open, closed.`, instead of a Python error.
- The chat knows the token limits of models newer than Claude Opus 4.7.

### Duration Column

The run table can show how long each package and test took. Open
**Columns** and turn on **Duration**:

![Run table sorted by duration](/bublik-release/blog/img/duration-column.webp)

1. **Duration** in the Columns menu. It's off unless the project's
   `default_columns` lists `duration`.
2. **Sort** by it like the other numeric columns.
3. **Longest first.** The exact seconds show on hover.

The column reads `HH:MM:SS`. To read it as the log does (`36m 30.074s`), turn
on **Show durations as 1m 25s** in **Settings → Preferences → Run**:

![Duration format preference](/bublik-release/blog/img/duration-preference.webp)

Compared runs add their durations up. A node that hasn't finished has an empty
cell. Runs imported before the update show their durations too.

### Run ID on the Runs Table

Each row of the Runs table shows its run ID over the **Dates** column:

![Run ID chips on the Runs table](/bublik-release/blog/img/run-id.webp)

1. **Run ID** of each row.
2. **Click to copy** the bare number, such as `29411`. The row isn't selected.

The run and issue IDs in the sidebar are darker, to read better.

### Undefined Measurement Values

Test Environment logs a measurement value that is not a finite number (NaN or
infinity) as undefined. It's no longer drawn as 0:

![Report record with undefined values](/bublik-release/blog/img/undefined-values.webp)

1. **An undefined value** reads N/A.
2. **A gain** against an undefined or zero base reads N/A, where it read
   `NaN`.
3. **A real 0** stays 0.

Charts in reports, History and measurements leave a gap where the value is
undefined, and the tooltip reads N/A. The measurements table shows N/A without
units.

A run whose log has such a value is imported now, where its import failed.

### Dashboard Grid for Everyone

The grid dashboard table leaves **Settings → Beta** and replaces the old one
for everyone. Counts line up in their columns, since every badge now has
digits of the same width.

![Dashboard grid table](/bublik-release/blog/img/dashboard.webp)

1. **Counts** with equal-width digits, so badges of the same length are the
   same width.

A `dashboard-grid` value saved in the browser is ignored.

### Multiple Runs Page

The [Multiple](/user-guide/runs#multiple) page, which reads several runs as
one, got two fixes.

**One row per test.** With runs of different parts of a suite, every package
after the first difference had a row for each run, and so did the suite's
epilogue. A package or test is now one row that counts the results of all the
runs, whatever its place in each of them. Runs of the same tests read as
before.

**Run tabs that fit.** With many runs the tabs wrapped onto two lines and
pushed the buttons off the page. The header now shows the tabs that fit and
folds the rest into a menu:

![Run tabs folded into a More Runs menu](/bublik-release/blog/img/multiple-run-tabs.webp)

1. **Runs that fit** keep their tabs. The selected run always has one.
2. **+N** opens the rest.
3. **More Runs** links to each hidden run.

### Smaller Improvements

- **Runs table comments.** A comment now opens over its chip, as on the run
  page, so its first line stays in place:

  ![Run comment opened on the Runs table](/bublik-release/blog/img/runs-comment.webp)

  1. **Opens over its chip**, with the same header as on the run page.
  2. **Edit** the comment, or open the run.
  3. **A closed comment** sits on the row's top border.

- **Report.** Records without a chart are as tall as their table, up to the
  old height, instead of leaving a gap below a short table:

  ![Table-only report record](/bublik-release/blog/img/report-table.webp)

- **Report record order.** The records of a test arguments block follow the
  order of the `axis_y` items in the report config, then of the values in
  their lists. With `"type": ["rps", "latency"]`, RPS records come before
  latency ones. Existing reports may change their order to follow their
  configs.
- **Count badges.** Counts on the run page and in Runs → Progress have
  equal-width digits, and a `0` lines up with the badges next to it. The
  Progress columns lead with their expected or unexpected icon.
- **Chat.** The sidebar's **Chat** link reopens the thread you had open,
  instead of starting a new one.
- **Run page.** **Use as baseline** shows whole on any result row under the
  pinned header, not only on the first one.
- **Import.** A forced re-import of a run whose log has changed replaces the
  results, verdicts and errors that differ, instead of keeping the old ones
  next to the new. The run's counts are right again. Imports are also faster:
  only the expectations that changed are written.
- **REST API.** Results can be filtered by classification category, and the
  grouped History rows list the issues of their results. A config `PATCH`
  repeating the current name is accepted, and one that fails validation no
  longer keeps the rename. An unknown test, project or comment in a test
  comment request gets a `404` instead of a `500`.

## Admin Section

### Backend Update

:::warning
v2.21.0 requires **Python 3.11 or newer**. The `pip_requirements` step builds
the virtual environment with `python3` and stops with an error if it is older
than 3.11, as on Ubuntu 22.04 (Python 3.10). On such a host, install Python
3.11 or newer and name it in `bublik/general.conf` before updating, for
example: `ENV_PYTHON="python3.12"`
:::

1. `cd bublik`
2. `git remote update`
3. `git checkout v2.21.0`
4. `./scripts/deploy --steps general_conf pip_requirements django_settings migrate_db run_services`

Changes to data by an AI agent are disabled by default. To enable them, follow
these steps:

1. Enable them in the configuration file *bublik/general.conf*:
   `AI_CHAT_WRITE_TOOLS_ENABLED="true"` for the AI chat,
   `MCP_WRITE_TOOLS_ENABLED="true"` for MCP clients
2. Apply updated Django settings and restart services:
   `./scripts/deploy --steps django_settings run_services`

### Frontend Update

1. Trigger the workflow in your frontend repository
2. Synchronize the mirrors
3. `cd bublik-ui`
4. `git remote update`
5. `git checkout v2.21.0`

### Documentation Update

1. Trigger the workflow in your frontend repository
2. Synchronize the mirrors
3. `cd bublik-docs`
4. `git remote update`
5. `git checkout v2.21.0`

### Docker Instance Update

```bash
# 1. Backup the current db
task backup:create

# 2. Update the image tag in the .env file
sed -i "s/^IMAGE_TAG=.*/IMAGE_TAG=2.21.0/" .env

# 3. Pull the latest docker image
task pull

# 4. Start the docker container
task up
```

Changes to data by an AI agent are disabled by default. To enable them, follow
these steps:

1. Enable them in the *.env* file, before step 4 of the update:

   ```dotenv
   # For the AI chat
   AI_CHAT_WRITE_TOOLS_ENABLED=True
   # For MCP clients
   MCP_WRITE_TOOLS_ENABLED=True
   ```

2. Start the docker container, or restart it if it's already running:
   `task up`

Any value but `1`, `true` or `yes` keeps them disabled. Both options are
listed in `.env.example`.

## Changelog

### Frontend

#### 🚀 New Feature

* **dashboard:** make the grid layout permanent ([facf8bc](https://github.com/ts-factory/bublik-ui/commit/facf8bc79a422eb7744ae3950911398d65c6f1a6))
* **run:** add a Duration column to the run stats table ([0c1e026](https://github.com/ts-factory/bublik-ui/commit/0c1e026f88f0895c68d6d394bc6a1ab38fdafdb2))
* **run:** let preferences show durations as the session log does ([8c84ed4](https://github.com/ts-factory/bublik-ui/commit/8c84ed43069468ad481b95d3a1346cb7fea88352))
* **runs:** show the run ID on each row and copy it on click ([fa9133e](https://github.com/ts-factory/bublik-ui/commit/fa9133ec8f3d93fda84f742d5b26902913d791c6))

#### 🐛 Bug Fix

* **chat:** reopen the last thread from the sidebar Chat link ([91cb2d1](https://github.com/ts-factory/bublik-ui/commit/91cb2d1672b62b2fca117c2d5bddc410878303f8))
* **measurements:** show undefined measurement values ([d76a5aa](https://github.com/ts-factory/bublik-ui/commit/d76a5aa22c4e1f26e70c30692f670f3c3ebe62da))
* **report:** fit table-only records to their table ([473cbe9](https://github.com/ts-factory/bublik-ui/commit/473cbe9822bcdd000cd189bf4a5814c0a1340a5a))
* **run-multiple:** fold the run tabs that do not fit into a "+N" menu ([4f0f57a](https://github.com/ts-factory/bublik-ui/commit/4f0f57ad3278f5bbe55ed4af1a80b85861367ce9))
* **run-multiple:** show the separator in the "+N" button ([65292e0](https://github.com/ts-factory/bublik-ui/commit/65292e0354224ce8a71bfefa2438a1ad17d40fb4))
* **run-multiple:** title the "+N" menu "More Runs" ([3f15b3d](https://github.com/ts-factory/bublik-ui/commit/3f15b3d5764928c7f95ea1e59408a7b8aa2c0917))
* **run:** draw a result row's baseline toggle over the pinned header ([ee0fc21](https://github.com/ts-factory/bublik-ui/commit/ee0fc2131943826cbf8223e92c2a667a23f9606f))
* **run:** merge a test of several runs whatever its place in each run ([66cc873](https://github.com/ts-factory/bublik-ui/commit/66cc873dc826c5ded0e308e5954fc0ea0c965332))
* **runs:** open the run comment over its chip, as the run page does ([42c058e](https://github.com/ts-factory/bublik-ui/commit/42c058ebf30ad4f23ee2edc6f6a3201361ce9bf0))
* **ui:** give count badges tabular numbers on run, runs progress and dashboard ([190933b](https://github.com/ts-factory/bublik-ui/commit/190933baf0033015249c68439ef7f3675091409e))

#### 👷‍ Build System

* **deps:** bump TanStack Table to 8.21 ([0edb251](https://github.com/ts-factory/bublik-ui/commit/0edb251930294c65a0a10d5c428c1b019ed9edf5))

#### ✅ Tests

* **e2e:** cover merging a suite's own epilogue of several runs ([c5a5c48](https://github.com/ts-factory/bublik-ui/commit/c5a5c48a6faf7bd6def7b4b0d9d5a2960718d589))

---

### Backend

#### 🚀 New Feature

- **mcp:** add write and admin tools ([ed90ad8](https://github.com/ts-factory/bublik/commit/ed90ad83023d09c5e8930c2784d85f9d3bdf4d95))
- **mcp:** add classification write tools ([604bfc8](https://github.com/ts-factory/bublik/commit/604bfc890ccea5815a43cc4913e868aea05cb950))
- **mcp:** add classification read tools ([84b6fb5](https://github.com/ts-factory/bublik/commit/84b6fb50b940d533a88b5e9e96f83bca30f23d56))
- **mcp:** merge the read tools that overlap ([012335d](https://github.com/ts-factory/bublik/commit/012335dd13bfe9574a5e4e7383f71db12974b489))
- **mcp:** list only the tools the caller may call ([721bf18](https://github.com/ts-factory/bublik/commit/721bf18de55777d8d7f8b095548fb281915862e3))
- **mcp:** let a deployment keep the chat and the MCP server to the reads ([4ff9a87](https://github.com/ts-factory/bublik/commit/4ff9a878bf4fb11878855cb44f65806d7eebd531))
- **mcp:** keep the chat and the MCP server from changing data unless allowed ([a7d715a](https://github.com/ts-factory/bublik/commit/a7d715a85cc8dc8c41a74656459cd6d444d2efc4))
- **chat:** let the assistant write as the logged-in user ([224e8d9](https://github.com/ts-factory/bublik/commit/224e8d92bca5dc25976b3b13eeb2229bc46bb208))
- **chat:** keep a models.dev snapshot that can be synced ([89925ef](https://github.com/ts-factory/bublik/commit/89925effd8c4d6a8d6ae6eea7433aad2caa0988e))
- **result:** filter results by classification category ([0c934e4](https://github.com/ts-factory/bublik/commit/0c934e4ea7606eeca03c2d713c953b68bf79b09d))
- **history:** show the issues of the results in the grouped history ([f140932](https://github.com/ts-factory/bublik/commit/f14093282d61d2961d859de1adce3caf6867d0e2))
- **report:** make it possible to set the order of measurement records ([b5a8592](https://github.com/ts-factory/bublik/commit/b5a8592cfbd0e1914850a63966a5a7cf0a798a9f))
- **run:** make it possible to see what the run time was spent on ([adb7938](https://github.com/ts-factory/bublik/commit/adb7938fbb79ed09d7eeea7cd4fd9b7d36b3f807))
- **config:** make it possible to show durations in the run stats table ([24504e3](https://github.com/ts-factory/bublik/commit/24504e398200c7c257eaf3bbe217b0cd59447cca))
- **mcp:** show parameter descriptions in the log overview ([1c4c7ac](https://github.com/ts-factory/bublik/commit/1c4c7acc9f911265fdb0fc13111844c951a308c2))
- **mcp:** show the declared scenario outline in the log overview ([fad5608](https://github.com/ts-factory/bublik/commit/fad5608488b7e41c2d1ea28dcdb9b324e8e7df39))

#### 🐛 Bug Fix

- **mcp:** name the depth column of the scenario log table ([e641fca](https://github.com/ts-factory/bublik/commit/e641fcae46502550971775fb2f0080e9ccadd4dd))
- **chat:** send the tools without strict mode ([4e49ebe](https://github.com/ts-factory/bublik/commit/4e49ebe87b725aac35e2b3cc926726b7b13ee4bb))
- **config:** let a PATCH repeat the name, undo the rename on a failure ([5a4a82f](https://github.com/ts-factory/bublik/commit/5a4a82f40488f758dda985d62753cac969e641b0))
- **run:** hold the parameters in the details of a result as a list ([f99f368](https://github.com/ts-factory/bublik/commit/f99f368f547d16a76969d5ef2b9f9859cb15a2e7))
- **run:** drop the run caches where the rules are applied by hand ([c595f64](https://github.com/ts-factory/bublik/commit/c595f64487f2c2f4c7d14d72754e9aa028cd342f))
- **run:** start the categorization once the compromised mark is committed ([34ecb6b](https://github.com/ts-factory/bublik/commit/34ecb6bd8694be4647d7b556d82b4df918a9d461))
- **report:** fix report tables failing on undefined measurement values ([f34a679](https://github.com/ts-factory/bublik/commit/f34a679ac68e23c0444540e7144d080e46a00bf4))
- **measurements:** leave out line graph points with undefined X values ([83ae02f](https://github.com/ts-factory/bublik/commit/83ae02f907f47e7f7fc64c4d4a9c130d0e4951be))
- **importruns:** fix import failure caused by undefined measurement values ([f36c204](https://github.com/ts-factory/bublik/commit/f36c204b7b15d755bf8e650cc0b88d53bdf23a5b))
- **importruns:** fix run statistics after force import of a changed log ([71a009d](https://github.com/ts-factory/bublik/commit/71a009dac252a747476a89edfad2b31f8b63c0fa))
- **mcp:** ignore unknown keys in the JSON log models ([3db5620](https://github.com/ts-factory/bublik/commit/3db5620c2d05b082429f04034fe40ab31032f18b))
- **mcp:** show the measurement name in log lines ([b33e004](https://github.com/ts-factory/bublik/commit/b33e004150b7fc841cf70cfcbf7ba150342236fa))

#### ⚡ Performance

- **importruns:** improve performance by keeping expectations that have not changed ([56fa219](https://github.com/ts-factory/bublik/commit/56fa2196078ce4444eeb178e1bd8a7d6d7ce2619))

#### ♻️ Code Refactoring

- **auth:** tell whether an action is open without a request ([09a9a96](https://github.com/ts-factory/bublik/commit/09a9a965b1044375e4fde93b55e6861ae2d44224))
- **config:** move config management into a service ([5c588b9](https://github.com/ts-factory/bublik/commit/5c588b9a775377006fce59e7176bc5dea1c3e223))
- **config:** look the issue trackers up in one place ([275a85e](https://github.com/ts-factory/bublik/commit/275a85e24561514b25d49220bd3b4a32c53e02a7))
- **comment:** move test comments into a service ([558d6f9](https://github.com/ts-factory/bublik/commit/558d6f973d54a88fa636cd5b002cfd06c686460b))
- **issue:** move issues and rules into services ([38fcfbc](https://github.com/ts-factory/bublik/commit/38fcfbcfdc692b0e14941a942fde2ba1ed637ace))
- **result:** move classifying results into the result service ([3ef963e](https://github.com/ts-factory/bublik/commit/3ef963ecd0d49c0101062be1d20c25742684e14e))
- **run:** move the compromised mark and latest run date into RunService ([afa2afe](https://github.com/ts-factory/bublik/commit/afa2afe8f5d64770a6e500896d71a27a7e70265a))
- **data:** stop reassigning self in the result queryset ([1476c11](https://github.com/ts-factory/bublik/commit/1476c1146378121b394ca8f4128093098dbfed90))
- **report:** make the report code pass the complexity check ([0c3ec5d](https://github.com/ts-factory/bublik/commit/0c3ec5de45a018b03b071c90af1b1403cacc8d03))
- **mcp:** build the overview header fields in one place ([a53027c](https://github.com/ts-factory/bublik/commit/a53027c9f4f2e5a7c33eb6d9b87a409fc39dd15a))

#### 📦 Chores

- **deploy:** require Python 3.11 or newer ([378fd51](https://github.com/ts-factory/bublik/commit/378fd51e919fd58ce420f5b2cd1e56e6ca96f04b))
- **requirements:** update the chat and MCP packages ([eff3626](https://github.com/ts-factory/bublik/commit/eff362633667aec0b6a2e9a0c00d3dd60cfab7f6))
- **requirements:** update Django version to pick up bug fixes ([d537828](https://github.com/ts-factory/bublik/commit/d537828be3b2cfa89c0055f205885c3dae5e0b3c))
- **cleanup:** end text files with a newline ([60b9ba2](https://github.com/ts-factory/bublik/commit/60b9ba232327e4bd10f59fdc82683c411d01062a))
