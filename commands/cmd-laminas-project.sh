#!/usr/bin/env bash

# workspace-name: Laminas / Mezzio (the middleware skeleton, with the test app)

# Installed by the Laminas plugin (plugins.sh --install laminas); __WORKSPACE__ is the workspace it was installed into.
#
# Build an app of Mezzio, the PSR-15 middleware framework of the Laminas project, in containers: the official skeleton
# (mezzio/mezzio-skeleton) with the laminas-view templates its installer offers, in a project of type php at
# https://<name>.ddev.site, in production mode. With --install the test app of the step pack (the login form,
# role-based access, flash messages, security tokens and the album pages of the framework's tutorial); with
# --add-users its default accounts administrator, editor and viewer.

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

# Distribution.
distribution_name="laminas";
distribution_title="Laminas / Mezzio";
distribution_webroot="public";

ARGPARSE_DESCRIPTION="Build a ${distribution_title} project in __WORKSPACE__"
# The args file comes with the plugin: core/scripts/plugins/laminas/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/laminas/args/arg-laminas.sh || exit 1 ;

shift $#;

laminas_build ;
