/**
 * Laminas / Mezzio for Webship Workspace: a platform plugin.
 *
 * What the package carries is placed by the installer from the manifest: the builder and the CLI tool in the sites
 * folders, their functions and argparse under core/scripts/plugins/laminas/ (with the first feature of an app), and its
 * AI items (ai/ in this package) in the folder of their kind: the agents in AI Agents, the skill in AI Skills, the
 * command in AI Commands, the prompts in AI Prompts. The dashboard needs nothing drawn for it: the builder is in the
 * Build list because it is a cmd-*-project.sh, the row menus are the core's, the AI items are listed like any other.
 * What register() adds is what the assistant is told.
 *
 * Everything the dashboard is asked for goes through `api`; this package requires nothing from the dashboard's own
 * files, so it can be installed from npm and removed without a trace.
 */

import type { PluginApi } from '@webship.co/workspace-plugin-api';

/**
 * The plugin's name. A Laminas app is a DDEV project of type php: the plugin claims it with .ddev/config.laminas.yaml,
 * and the core's tools call its functions under laminas.
 */
export const PLATFORM = 'laminas';

/** The commands the installer places in every sites folder. */
export const COMMANDS = ['cmd-laminas-project.sh', 'cmd-tools-laminas-cli.sh'];

/** The agents the installer places in the AI Agents folder. */
export const AGENTS = ['laminas-site-builder', 'laminas-tester'];

/** The skill the installer places in the AI Skills folder (a folder each, with its SKILL.md). */
export const SKILLS = ['laminas-scenarios'];

/** The slash command the installer places in the AI Commands folder. */
export const AI_COMMANDS = ['laminas-test'];

/** The prompts the installer places in the AI Prompts folder: each a whole launch command for a new session. */
export const PROMPTS = ['laminas-build-and-test', 'laminas-scenarios-for-an-area'];

/** What the assistant is told about Laminas / Mezzio in this workspace. */
export function assistantContext(): string {
  return [
    'Laminas / Mezzio (a plugin, @webship.co/workspace-laminas): an app is built with',
    '`bash cmd-laminas-project.sh <name> --install --add-users` from a sites folder (dev, test, sandboxes, demos):',
    'the official skeleton of the PSR-15 middleware framework (mezzio/mezzio-skeleton 3.19.0 by default, with `--laminas-version`) with its laminas-view templates,',
    'in a DDEV project of type php (PHP 8.4, MariaDB, each container capped at 1 GB) at https://<name>.ddev.site, in production mode (`--development` for the debug page).',
    '`--install` adds the test app of the step pack @webship-js/laminas-steps: the login form (/login), the account page, role-based access,',
    'flash messages, security tokens on every form and the album pages of the framework\'s tutorial (/album: a list five to a page, add, edit, delete with a confirmation),',
    'with one page that fails on purpose (/webship-test/error);',
    '`--add-users` makes the accounts administrator (add, edit, delete), editor (add, edit) and viewer (read), each @example.com with the workspace\'s shared password.',
    '`bash cmd-tools-laminas-cli.sh <name>` says what the app is; `--laminas-cli <command>` runs the framework\'s own CLI (vendor/bin/laminas) in the web container,',
    '`--composer-script <script>` a Composer script of the app, `--mode production|development` switches the mode, `--logs` shows its log,',
    '`--counts` says what the test app holds, `--add-users` and `--cancel-users` manage the default accounts.',
    '`bash cmd-tools-testing.sh <name>` sets up webship-js with the Laminas step pack; `--run` runs the suite.',
    `For Laminas work, hand over to the agents ${AGENTS.map((a) => `\`${a}\``).join(' and ')}.`,
    `The plugin also places the skill ${SKILLS.map((a) => `\`${a}\``).join(', ')} (the step pack's phrases, by area) in ai-skills/,`,
    `the command ${AI_COMMANDS.map((a) => `\`/${a} <site>\``).join(', ')} in ai-commands/ and the prompts ${PROMPTS.map((a) => `\`${a}\``).join(' and ')} in ai-prompts/.`,
    'Only the open-source packages of the framework: never a paid package or a sign-in to any service.',
  ].join(' ');
}

export function register(api: PluginApi): void {
  api.addAssistantContext(assistantContext);
}
