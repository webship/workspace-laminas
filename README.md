# @webship.co/workspace-laminas

<!-- links:start -->
**Links:** [npm](https://www.npmjs.com/package/@webship.co/workspace-laminas) · [GitHub](https://github.com/webship/workspace-laminas) · [Issues](https://github.com/webship/workspace-laminas/issues) · [Releases](https://github.com/webship/workspace-laminas/releases) · [Webship Workspace](https://webship.co/docs/webship-workspace/1.0.x)
<!-- links:end -->

Laminas / Mezzio for the [Webship Workspace](https://github.com/webship/workspace) dashboard: a builder that makes a
real app of Mezzio, the PSR-15 middleware framework of the Laminas project, in containers (the official skeleton with
the laminas-view templates its installer offers, and the test app of the step pack: the login form, role-based
access, flash messages, security tokens and the album pages of the framework's tutorial), a tool that runs the
framework's own CLI and the app's Composer scripts, the default accounts in their roles, the
[Laminas step pack](https://github.com/webship/laminas-steps) wired into the workspace's testing setup, and its AI
items (two agents, a skill, a command and two prompts), each listed in the workspace folder of its kind.

The workspace is container-based (DDEV by default): a Laminas app is a row like any other, so the row menus the core
draws (start, stop, launch, clone, remove, tests) work on it unchanged. The plugin claims its apps with a file of its
own (`.ddev/config.laminas.yaml`), so the Tests menu of the row offers the plugin's test users (see
[The default accounts](#the-default-accounts)).

It is made from the reference platform plugin, `@webship.co/workspace-wordpress`, and runs its app the way the
workspace's other PHP framework plugins do: a project of type php with the framework's code in the web container.

## Install

```bash
cd ~/workspace
bash core/scripts/plugins.sh --require @webship.co/workspace-laminas --with-needs   # npm install into the dashboard
bash core/scripts/plugins.sh --activate laminas --with-needs                        # plugins.laminas in settings.yml
bash core/scripts/plugins.sh --install laminas                                      # commands, functions, args, AI items
bash core/scripts/plugins.sh --configure laminas                                    # nothing to configure: it has no settings file
```

Or the same steps with the core's command line, from the workspace: `webship-workspace plugin require laminas --with-needs`, then `plugin activate`, `plugin install` (and `plugin configure`) with the same name.

The same four steps are buttons on the dashboard's **Settings → Plugins** page. `--install` is idempotent.
`--uninstall` removes what it placed; an AI item you edited stays. `--remove laminas` then takes the package out of
the dashboard.

Everything the plugin carries lands in the folder it belongs to, when that folder is an active workspace folder:

| What | Lands in |
| --- | --- |
| `cmd-laminas-project.sh`, `cmd-tools-laminas-cli.sh` | every active sites folder: `dev/`, `test/`, `sandboxes/`, `demos/` |
| The agents `laminas-site-builder`, `laminas-tester` | `ai-agents/` |
| The skill `laminas-scenarios` | `ai-skills/` |
| The command `/laminas-test` | `ai-commands/` |
| The prompts `laminas-build-and-test`, `laminas-scenarios-for-an-area` | `ai-prompts/` |

There they are listed like any other item of the folder, and installed into Claude Code from there.

## What it needs

A workspace starts empty, so the manifest says what else this plugin needs (`needs`):

- one sites folder, for the builder and the tool: `dev`, `test`, `sandboxes`, `demos` (`dev` is the one added when none is there). The folder also carries `cmd-tools-testing.sh` and the Users tools this plugin's hooks answer to.
- `ai-agents`, `ai-skills`, `ai-commands` and `ai-prompts`: the AI folders its agents, its skill, its command and its prompts are placed in.

`--require` says so, `--activate` and `--install` stop until the workspace has them, and `--with-needs` adds what is missing first:

```bash
bash core/scripts/plugins.sh --activate laminas --with-needs   # dev and the four AI folders are required, activated and installed first
bash core/scripts/plugins.sh --install laminas
```

Everything the builder runs for an app runs in containers, through the container tool the workspace already needs:
PHP, Composer, npm (which fetches the test app from the step pack's package) and the database are the containers'.
The plugin asks for no command of its own on the machine. Its apps run on DDEV, the workspace's default runtime; the
builder does not offer the other runtimes of the workspace yet.

An app is light: a web and a database container, each capped at 1 GB, about 300 MB of memory in use, on the images
the workspace's PHP projects share.

## What the package holds

| Path | What it is |
| --- | --- |
| `commands/cmd-laminas-project.sh` | The builder, in the Build list as **Laminas / Mezzio (the middleware skeleton, with the test app)**, installed into every sites folder |
| `commands/cmd-tools-laminas-cli.sh` | The framework's own CLI and the run of an app: what the app is, a CLI command, a Composer script, the mode, its log, what it holds, the default accounts |
| `scripts/functions/fun-laminas.sh` | The bash functions behind both, sourced by bootstrap once installed; the names the core's tools look for (`set_laminas_users`, `add_laminas_users`, `cancel_laminas_users`, `testing_configure_laminas`) |
| `scripts/args/arg-laminas.sh`, `arg-laminas-cli.sh` | Their argparse; the Build form draws the builder's flags from the first |
| `testing/site.feature` | The first feature an app gets when testing is set up |
| `ai/agents/laminas-site-builder.md` | The agent that builds and maintains apps with these commands |
| `ai/agents/laminas-tester.md` | The agent that writes and runs scenarios with the Laminas step pack |
| `ai/skills/laminas-scenarios/` | The skill: the step pack's phrases by area, the traps found on a real app, three example features |
| `ai/commands/laminas-test.md` | The slash command `/laminas-test <site>`: set up, match every step, run, report |
| `ai/prompts/laminas-build-and-test.md`, `laminas-scenarios-for-an-area.md` | Two prompts: whole launch commands for a new session |
| `src/index.ts` | `register(api)`: what the assistant is told about Laminas here |
| `features/laminas.feature` | Scenarios for the dashboard's own browser suite |

The test app itself (`site/` of `@webship-js/laminas-steps`) is not copied here: the builder takes it from the step
pack's package at the release line it pins (`^2.0.0`), so the app the workspace builds is the one the pack's CI proves.
`LAMINAS_STEPS_SOURCE=<a package tarball or a checkout of the pack>` takes it from there instead.

The `workspacePlugin` block in `package.json` is the manifest the installer reads.

## What is different from a CMS

A framework ships no fixed screens, and DDEV has no project type for this one. The plugin keeps the shape of the
reference and changes only this:

| | WordPress (the reference) | Laminas / Mezzio |
| --- | --- | --- |
| Project | `--project-type=wordpress` | `--project-type=php --docroot=public`, PHP 8.4, MariaDB, nginx |
| Recognised by | The DDEV project type | The file `.ddev/config.laminas.yaml`: the skeleton release, whether the test app is in, and the plugin's claim on the project |
| Getting the code | `wp core download` | `composer create-project mezzio/mezzio-skeleton` in the web container, with the laminas-view templates of the skeleton's own installer |
| Install | `wp core install` | `--install` adds the test app of the step pack: the framework's session, flash, CSRF, authentication, authorization, form, database and paginator packages, the login, account and album pages, and their tables |
| Accounts | WP-CLI | The test app's own script in the web container, the password in a file only its owner reads (never on a command line) |
| Mode | | Production (as a live app runs); `--development` or `--mode development` for the debug page of an error |
| Removing it | `ddev delete` | The same |
| Tests menu of the row | Reads the project type | The plugin's claim: the core offers the plugin's test users (`laminas`) |

No public domain and no account anywhere: the app answers at `https://<name>.ddev.site` through the container tool's
router. Laminas and Mezzio are under the BSD-3-Clause licence.

## Users and roles

The accounts the plugin makes in the test app, the ones a scenario logs in as, each with a role of the app's
role-based authorization.

| User | Role | What they can do |
| --- | --- | --- |
| `administrator` | `administrator` | Read the album list, add, edit and delete albums |
| `editor` | `editor` | Read the list, add and edit albums |
| `viewer` | `viewer` | Read the list and the account page |

## The commands

Run them from a sites folder. `--help` is safe on both.

### Build an app

```bash
cd ~/workspace/dev
bash cmd-laminas-project.sh laminassite --install --add-users                              # the current skeleton, 3.19.0
bash cmd-laminas-project.sh laminassite --laminas-version 3.19.0 --install --add-users     # a release of the skeleton
bash cmd-laminas-project.sh laminassite --install --add-users --development                # left in development mode
bash cmd-laminas-project.sh laminasbare                                                    # the skeleton as it comes
```

| Flag | What it does |
| --- | --- |
| `--install` | The test app of the step pack: the login form (`/login`), the account page, role-based access, flash messages, security tokens and the album pages (`/album`), with their tables and twelve albums. Without it the skeleton as it comes: the welcome page and the ping address |
| `--add-users` | With `--install`: the accounts administrator, editor and viewer |
| `--laminas-version <X.Y.Z>` | The release of the skeleton, `3.19.0` (the current one) by default |
| `--development` | Leave the app in development mode (the debug page of an error) |
| `--launch` | Open the app when it is ready |

The app answers at `https://laminassite.ddev.site`. A project of the same name is deleted first, with its database.
A build takes about two minutes (Composer in the container).

### Work on an app

```bash
bash cmd-tools-laminas-cli.sh laminassite                                       # releases, address, mode, accounts
bash cmd-tools-laminas-cli.sh laminassite --laminas-cli list                    # the framework's own CLI in the web container
bash cmd-tools-laminas-cli.sh laminassite --composer-script development-status  # a Composer script of the app
bash cmd-tools-laminas-cli.sh laminassite --mode development                    # or production
bash cmd-tools-laminas-cli.sh laminassite --logs                                # the end of the web container's log
bash cmd-tools-laminas-cli.sh laminassite --counts                              # the accounts and the albums the test app holds
bash cmd-tools-laminas-cli.sh laminassite --add-users                           # the default accounts again
bash cmd-tools-laminas-cli.sh laminassite --cancel-users                        # remove them
```

A value of `--laminas-cli` that starts with a dash is joined to the flag with `=`, or the tool takes it for an option
of its own.

### The default accounts

| Account | Address | Role | Handle in the tests |
| --- | --- | --- | --- |
| `administrator` | `administrator@example.com` | administrator: add, edit, delete | `administrator` |
| `editor` | `editor@example.com` | editor: add, edit | `editor` |
| `viewer` | `viewer@example.com` | viewer: read | `viewer` |

Each account has the password of the workspace's other default lists and logs in with its user name. They are written
to the users table by the test app's own script, run in the web container; the password goes in a file only its owner
reads, which is deleted right after (never on a command line). **Cancel** removes them. They are for local apps and
for tests.

The row's Tests menu offers **Add the test users** and **Cancel the test users** for an app this plugin claims: they
run the same list as

```bash
bash cmd-tools-add-users.sh laminassite laminas       # the core's tool, with the plugin's list
bash cmd-tools-cancel-users.sh laminassite laminas
```

An app built without `--install` has not the test app: the tools say so and change nothing.

### Test an app

```bash
bash cmd-tools-testing.sh laminassite                  # webship-js, the step pack, the users registry, a first feature
bash cmd-tools-testing.sh laminassite --run            # run the suite in the container
bash cmd-tools-testing.sh laminassite --run --path tests/features/site.feature
```

`cmd-tools-testing.sh` is the workspace's own. For a Laminas app it also adds `@webship-js/laminas-steps` to
`package.json`, lists its step definitions in `cucumber.js` after webship-js's own, writes the browser messages the
app's error statuses cause (400, 401, 403, 404, 405, 422, 500), the users registry (the handles above, overridable
with `CMS_<HANDLE>_USERNAME`, `_EMAIL` and `_PASSWORD`), the tags that keep the pack's assertions that must fail and its
development lane out of a normal run, and the app's address in place of the starter's `http://localhost:8080`. It
places `tests/features/site.feature` when the project has none, and makes sure the default accounts are in an app
with the test app. Run it again and it adds what is missing and keeps what you changed.

A scenario of your own reads like this one, from the step pack's phrases (the skill `laminas-scenarios` lists them by
area):

```gherkin
Feature: The albums
  Scenario: A viewer reads the list but may not add to it
    Given I am a logged in user with the "viewer" user
    When I go to "/album"
    Then the list should have 3 pages
    And the list should have a row with "Tide and Time"
    But I should not have access to "/album/add"
```

`tests/features/site.feature` and the features of the step pack pass on an app built with `--install --add-users`.

## The AI items

`ai/` in the package holds one folder per kind, the manifest's `ai` block names each item, and `--install` places
it in the workspace folder of that kind.

| Kind | Item | Use it to |
| --- | --- | --- |
| Agent | `laminas-site-builder` | Build, maintain or remove an app with the commands above, in containers only |
| Agent | `laminas-tester` | Set the testing stack up, look at the pages in the Playwright MCP browser first, write scenarios from the pack's steps and run them; it never creates an account in a suite and never writes a platform name into a step phrase |
| Skill | `laminas-scenarios` | Write a scenario from phrases that exist: the pack's steps by area, the handles of the users registry, the traps found on a real app, and three features that pass on an app with the test app and the default accounts |
| Command | `/laminas-test <site> [feature or @tag]` | Run the suite of an app from inside a session: set up when missing, match every step, run, report what failed and why |
| Prompt | `laminas-build-and-test` | Start a session that builds an app, says what it is, sets the testing stack up and runs the first feature |
| Prompt | `laminas-scenarios-for-an-area` | Start a session that writes and runs the scenarios of one area of an app |

After `--install` each is in its folder on the dashboard. **Install** there puts an agent, a skill or a command
into Claude Code (`~/.claude/agents`, `~/.claude/skills`, `~/.claude/commands`), or from the command line:

```bash
cd ~/workspace/ai-agents   && bash cmd-tools-ai-items.sh laminas-tester --install
cd ~/workspace/ai-skills   && bash cmd-tools-ai-items.sh laminas-scenarios --install
cd ~/workspace/ai-commands && bash cmd-tools-ai-items.sh laminas-test --install
```

A prompt is not installed: it is the whole `claude …` launch command of a new session, and the dashboard's
**New screen** form lists it as a template. By hand, fill the placeholders in and run the command of the file from
the folder it names.

The items are written for any AI CLI, with Claude Code as the default shape: the frontmatter and the file layout
are Claude Code's, the body of each item is plain Markdown that names no tool or feature of one CLI, a command says
in words what its arguments are, and the text between the triple quotes of a prompt can be given to another AI CLI
as it is.

Every step phrase the items show is checked against the definitions of the step pack and of webship-js
(`tests/fixtures/step-definitions.txt`), and every command and flag against the plugin's own.

## Develop it

```bash
npm install     # builds dist/ (TypeScript)
npm run lint
npm test        # the manifest, the commands, the AI items, the functions against a scaffolded project
```

CI runs the same on Node.js 24 and 26, parses every shell script, and runs the plugin's `features/laminas.feature`
against a dashboard with this plugin installed (`webship/workspace/.github/workflows/plugin-browser-suite.yml`).

## Languages

The strings this plugin draws are in `i18n/en.json`, written from the sources by the core's extractor, and translated in `i18n/ar.json`, which the manifest's `translations` ships. On a dashboard drawn in Arabic the plugin's menus, pages and settings labels are in Arabic; an older dashboard shows the English text.

After changing a text a person reads, run `WORKSPACE_APP=<core>/core/workspace-app npm run i18n` and add its translation to each catalog: `npm test` fails on a string that is not in the catalogs.

## Sponsor

Webship-js, its step packs, Webship Workspace and its plugins are free and open source. If they help your team, please [sponsor Webship](https://webship.co/sponsor). Sponsorship keeps them working with every new release of the platforms they test.
