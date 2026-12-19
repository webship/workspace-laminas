#!/usr/bin/env bash

# Installed by the Laminas plugin (plugins.sh --install laminas); __WORKSPACE__ is the workspace it was installed into.
#
# The framework's own CLI and the run of one Laminas app of this workspace, in its containers: say what the app is,
# run a command of the framework's CLI or a Composer script of the app, put it in production or development mode, show
# its log, say what the test app holds, add or cancel the default accounts. Nothing here runs on the host.

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

# Distribution.
distribution_name="laminas";

ARGPARSE_DESCRIPTION="Run the framework's own CLI for a Laminas app of __WORKSPACE__: status, a CLI command, a Composer script, the mode, its log, what it holds, the default accounts"
# The args file comes with the plugin: core/scripts/plugins/laminas/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/laminas/args/arg-laminas-cli.sh || exit 1 ;

shift $#;

laminas_cli_tool ;
