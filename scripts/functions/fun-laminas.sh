#!/usr/bin/env bash

# Laminas / Mezzio for the Webship Workspace: build an app of the PSR-15 middleware framework of the Laminas project
# from its official skeleton, with the test app of the step pack (the session login, role-based access, flash messages,
# security tokens and the album pages of the framework's tutorial), make its default accounts, run its own CLI tools,
# and wire its step pack into the testing setup.
#
# Placed by `plugins.sh --install laminas` in core/scripts/plugins/laminas/functions/, where bootstrap sources it after
# the core's own functions. Everything runs in containers (DDEV by default: `ddev composer …`, `ddev exec …`), never
# on the host. No paid package, no trial, no sign-in to any service.
#
# DDEV has no project type for this framework, so an app of this plugin is a project of type php that the plugin
# claims with a file of its own (.ddev/config.laminas.yaml, written by the builder: the skeleton release and whether
# the test app is in), and four names are the ones the core's tools look for:
#   set_laminas_users          the default accounts                              (cmd-tools-add-users.sh <project> laminas)
#   add_laminas_users          make them in the app's users table                (the same tool, and --add-users of the builder)
#   cancel_laminas_users       remove them again                                 (cmd-tools-cancel-users.sh <project> laminas)
#   testing_configure_laminas  the step pack in the testing stack                (cmd-tools-testing.sh <project>)

# The step pack a Laminas app is tested with, and the release line it is required at. The test app the builder adds
# ships in that package (its site/ folder): the builder takes it from the release line below, or from the package
# tarball or folder LAMINAS_STEPS_SOURCE names.
readonly LAMINAS_STEPS_PACKAGE='@webship-js/laminas-steps';
readonly LAMINAS_STEPS_VERSION='^2.0.0';

# The skeleton release the builder makes an app from when none is asked for, and where the project lives in the web
# container.
readonly LAMINAS_DEFAULT_VERSION='3.19.0';
readonly LAMINAS_ROOT='/var/www/html';

# The default accounts, the ones a scenario logs in as: each signs in with its user name and has the role of the same
# name in the app's role-based access (administrator: add, edit and delete albums; editor: add and edit; viewer: read).
# Accounts are configuration: a test suite never creates or deletes one.
function set_laminas_users() {
  users=(administrator editor viewer);
  local user ;
  for user in "${users[@]}" ; do
    printf -v "user_${user}_name" '%s' "${user}" ;
    printf -v "user_${user}_mail" '%s' "${user}@example.com" ;
    printf -v "user_${user}_password" '%s' 'dD.123123ddd' ;
    printf -v "user_${user}_role" '%s' "${user}" ;
  done
}

# Is this folder an app of this plugin? The builder leaves .ddev/config.laminas.yaml in it.
function laminas_is_project() {
  [ -f "$1/.ddev/config.laminas.yaml" ] ;
}

# Go to the project a tool was asked about, or say why not.
function laminas_enter_project() {
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}";
  if [ ! -d "${project_path}" ] ; then
    echo "No project ${PROJECT_NAME} in ${WORKSPACE_ROOT}/${doc_name}." ;
    return 1 ;
  fi
  if ! laminas_is_project "${project_path}" ; then
    echo "${doc_name}/${PROJECT_NAME} is not a Laminas app of this plugin (it has no .ddev/config.laminas.yaml)." ;
    return 1 ;
  fi
  cd "${project_path}" || return 1 ;
}

# Has the app the test app of the step pack (built with --install)?
function laminas_is_installed() {
  grep -q '^  - LAMINAS_TEST_APP=true$' "${1:-.}/.ddev/config.laminas.yaml" 2>/dev/null ;
}

# The plugin's claim on the project, and what the web container is told: the skeleton release, whether the test app is
# in, and that the PHP session's files stay in the container. Also a memory cap for the web and database containers.
function laminas_write_ddev_config() {
  local project_path="$1" version="$2" install="$3" ;
  cat > "${project_path}/.ddev/config.laminas.yaml" <<YAMLEOF
# The claim of the workspace's Laminas plugin on this project (an app of the middleware framework, from the official
# skeleton). Written by the Laminas builder of the workspace; build again rather than editing by hand.
web_environment:
  - LAMINAS_SKELETON_VERSION=${version}
  - LAMINAS_TEST_APP=${install}
YAMLEOF
  cat > "${project_path}/.ddev/docker-compose.laminas-memory.yaml" <<YAMLEOF
# The memory cap of the containers of this Laminas app (written by the Laminas builder of the workspace).
services:
  web:
    mem_limit: 1g
  db:
    mem_limit: 1g
YAMLEOF
}

# The test app of the step pack, in <project>/.webship-test-app/: the site/ folder of the package, from the tarball or
# folder LAMINAS_STEPS_SOURCE names, else from npm at the release line of this plugin (npm runs in the web container).
function laminas_fetch_test_app() {
  local project_path="$1" ;
  local dir="${project_path}/.webship-test-app" ;
  rm -rf "${dir}" && mkdir -p "${dir}" || return 1 ;
  if [ -n "${LAMINAS_STEPS_SOURCE:-}" ] && [ -d "${LAMINAS_STEPS_SOURCE}/site" ] ; then
    cp -a "${LAMINAS_STEPS_SOURCE}/site/." "${dir}/" || return 1 ;
  elif [ -n "${LAMINAS_STEPS_SOURCE:-}" ] && [ -f "${LAMINAS_STEPS_SOURCE}" ] ; then
    tar -xzf "${LAMINAS_STEPS_SOURCE}" -C "${dir}" --strip-components=2 package/site || return 1 ;
  else
    ddev exec "cd /tmp && rm -f webship-js-laminas-steps-*.tgz && npm pack --silent '${LAMINAS_STEPS_PACKAGE}@${LAMINAS_STEPS_VERSION}' > /dev/null && tar -xzf webship-js-laminas-steps-*.tgz -C ${LAMINAS_ROOT}/.webship-test-app --strip-components=2 package/site && rm -f webship-js-laminas-steps-*.tgz" < /dev/null || return 1 ;
  fi
  [ -f "${dir}/bin/webship-test-install.php" ] || { echo "The test app of ${LAMINAS_STEPS_PACKAGE} has no bin/webship-test-install.php." ; return 1 ; } ;
}

# The framework's packages the test app uses, its files wired into the skeleton's pipeline, routes, config and layout,
# and its tables (the users of the login form and twelve albums).
function laminas_add_test_app() {
  local project_path="$1" ;
  echo "Adding the framework's packages of the test app (laminas-view renderer, session, flash messages, CSRF guard, session authentication, role-based authorization, form, i18n, database and paginator components)." ;
  ddev composer require --no-interaction --no-progress -W \
    mezzio/mezzio-laminasviewrenderer:^2.19 \
    mezzio/mezzio-session-ext mezzio/mezzio-flash mezzio/mezzio-csrf \
    mezzio/mezzio-authentication-session mezzio/mezzio-authorization-rbac \
    laminas/laminas-form laminas/laminas-i18n laminas/laminas-db laminas/laminas-paginator laminas/laminas-paginator-adapter-laminasdb < /dev/null || return 1 ;
  laminas_fetch_test_app "${project_path}" || { echo "The test app could not be fetched from ${LAMINAS_STEPS_PACKAGE}." ; return 1 ; } ;
  cp -a "${project_path}/.webship-test-app/." "${project_path}/" && rm -rf "${project_path}/.webship-test-app" ;
  ddev exec php bin/webship-test-install.php < /dev/null || return 1 ;
  ddev exec "mysql -udb -pdb db < data/webship-test-schema.sql" < /dev/null || return 1 ;
}

# The skeleton's laminas-view templates: its installer offers them in an interactive install; a scripted one takes
# them from the installer's resources of the same release.
function laminas_skeleton() {
  local version="$1" ;
  ddev exec "rm -rf /tmp/skeleton /tmp/skeleton-installer \
    && composer create-project --no-interaction --no-progress mezzio/mezzio-skeleton:${version} /tmp/skeleton \
    && composer create-project --no-interaction --no-progress --no-install --no-scripts mezzio/mezzio-skeleton:${version} /tmp/skeleton-installer \
    && cp -a /tmp/skeleton/. ${LAMINAS_ROOT}/ \
    && cd ${LAMINAS_ROOT} \
    && R=/tmp/skeleton-installer/src/MezzioInstaller/Resources/templates/laminas-view \
    && mkdir -p templates/app templates/error templates/layout \
    && cp \$R/404.phtml \$R/error.phtml templates/error/ \
    && cp \$R/layout.phtml templates/layout/default.phtml \
    && cp \$R/home-page.phtml templates/app/home-page.phtml \
    && rm -rf /tmp/skeleton /tmp/skeleton-installer" < /dev/null ;
}

# Production mode (as a live app runs: no development config, no debug page, the merged config cached) or development
# mode (the debug page of an error).
function laminas_mode() {
  local mode="$1" ;
  if [ "${mode}" == 'development' ] ; then
    rm -f config/autoload/webship-test-cache.local.php ;
    ddev composer development-enable < /dev/null || return 1 ;
  else
    ddev composer development-disable < /dev/null || return 1 ;
    cat > config/autoload/webship-test-cache.local.php <<'PHPEOF'
<?php

// Production: the merged config is cached (development mode turns the cache off).
return [\Laminas\ConfigAggregator\ConfigAggregator::ENABLE_CACHE => true];
PHPEOF
  fi
  ddev composer clear-config-cache < /dev/null > /dev/null ;
}

# The skeleton and the framework releases the app runs.
function laminas_versions() {
  local framework skeleton ;
  framework="$(ddev composer show mezzio/mezzio < /dev/null 2>/dev/null | awk '$1 == "versions" {print $NF}')" ;
  skeleton="$(sed -n 's/^  - LAMINAS_SKELETON_VERSION=//p' .ddev/config.laminas.yaml)" ;
  echo "Mezzio ${framework:-(unknown)} (skeleton ${skeleton:-unknown})" ;
}

# Build an app from nothing: the project, the official skeleton with its laminas-view templates; with --install the
# test app of the step pack, with --add-users its default accounts; production mode unless --development.
function laminas_build() {
  trim_project_name ;
  local base_url="https://${PROJECT_NAME}.ddev.site" ;
  local version="${LAMINAS_VERSION:-${LAMINAS_DEFAULT_VERSION}}" ;
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}" ;
  local install='false' ;

  if ! [[ "${version}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] ; then
    echo "--laminas-version takes a release of the skeleton such as ${LAMINAS_DEFAULT_VERSION} (the default), not ${version}. Nothing was changed." ;
    exit 1 ;
  fi
  if [ "${ADD_USERS}" == 'yes' ] && [ "${INSTALL}" != 'yes' ] ; then
    echo "--add-users needs --install: the default accounts live in the users table of the test app." ;
    exit 1 ;
  fi
  if [ ${#PROJECT_NAME} -gt 40 ] || ! [[ "${PROJECT_NAME}" =~ ^[a-z0-9][a-z0-9-]*$ ]] ; then
    echo "The project name ${PROJECT_NAME} must be small letters, digits and dashes (its address and its containers take it). Nothing was changed." ;
    exit 1 ;
  fi
  [ "${INSTALL}" == 'yes' ] && install='true' ;

  cd ${WORKSPACE_ROOT}/${doc_name} || exit 1 ;

  # A project of the same name goes first, with its containers and volumes.
  drop_database ;
  rm -rf "${PROJECT_NAME}" ;
  mkdir -p "${PROJECT_NAME}" ;
  cd "${project_path}" || exit 1 ;

  ddev config --project-type=php --docroot=public --project-name=${PROJECT_NAME} --php-version=8.4 \
    --webserver-type=nginx-fpm --nodejs-version=$(ddev_nodejs_version) < /dev/null || exit 1 ;
  laminas_write_ddev_config "${project_path}" "${version}" "${install}" || exit 1 ;
  ddev_up start -y < /dev/null || exit 1 ;

  echo "The official skeleton ${version}, with Composer in the web container." ;
  laminas_skeleton "${version}" || { echo "composer create-project mezzio/mezzio-skeleton:${version} failed." ; exit 1 ; } ;
  if [ "${INSTALL}" != 'yes' ] ; then
    ddev composer require --no-interaction --no-progress -W mezzio/mezzio-laminasviewrenderer:^2.19 < /dev/null \
      || { echo "composer require mezzio/mezzio-laminasviewrenderer failed." ; exit 1 ; } ;
  fi
  if [ "${INSTALL}" == 'yes' ] ; then
    laminas_add_test_app "${project_path}" || { echo "The test app could not be added." ; exit 1 ; } ;
  fi
  if [ "${ADD_USERS}" == 'yes' ] ; then
    set_laminas_users ;
    laminas_write_accounts add || { echo "The default accounts could not be made." ; exit 1 ; } ;
  fi
  if [ "${DEVELOPMENT}" == 'yes' ] ; then
    laminas_mode development || exit 1 ;
  else
    laminas_mode production || exit 1 ;
  fi

  echo "${doc_name} ${PROJECT_NAME} has been built: $(laminas_versions), at ${base_url} ($([ "${DEVELOPMENT}" == 'yes' ] && echo development || echo production) mode)." ;
  if [ "${INSTALL}" == 'yes' ] && [ "${ADD_USERS}" == 'yes' ] ; then
    echo "The default accounts: administrator, editor, viewer (each its own role, @example.com, the workspace's shared password); the albums at ${base_url}/album." ;
  elif [ "${INSTALL}" == 'yes' ] ; then
    echo "The test app is in; add the default accounts with cmd-tools-laminas-cli.sh ${PROJECT_NAME} --add-users." ;
  else
    echo "The skeleton as it comes (built without --install): the welcome page and the ping address." ;
  fi
  users=() ;

  if [ "${LAUNCH}" == 'yes' ] ; then
    ddev launch "${base_url}" ;
  fi

  cd ${WORKSPACE_ROOT}/${doc_name};
}

# The default accounts in the users table, through the test app's own script: `add` makes or resets them, `cancel`
# removes them. The password goes in a file only its owner reads, which the script reads and this function deletes:
# never on a command line.
function laminas_write_accounts() {
  local action="$1" list="" user user_role user_password password_file ;
  for user in "${users[@]}" ; do
    user_role="user_${user}_role" ;
    list="${list:+${list},}${user}:${!user_role}" ;
  done
  user_password="user_${users[0]}_password" ;
  password_file="data/.webship-test-password" ;
  ( umask 077 ; printf '%s\n' "${!user_password}" > "${password_file}" ) || return 1 ;
  ddev exec env "WEBSHIP_TEST_PASSWORD_FILE=${password_file}" "WEBSHIP_TEST_USERS=${list}" php bin/webship-test-users.php "${action}" < /dev/null ;
  local status=$? ;
  rm -f "${password_file}" ;
  return ${status} ;
}

# Make the default accounts in the users table (an account that is there already gets its password and role back).
function add_laminas_users() {
  laminas_enter_project || return 1 ;
  if ! laminas_is_installed ; then
    echo "${PROJECT_NAME} has not the test app (it was built without --install): build it again with --install." ;
    cd ${WORKSPACE_ROOT}/${doc_name}; return 1 ;
  fi
  local user user_name user_mail user_role ;
  for user in "${users[@]}" ; do
    user_name="user_${user}_name"; user_mail="user_${user}_mail"; user_role="user_${user}_role";
    echo " ---------------------------------------------------------------- ";
    echo "      User name: ${!user_name}";
    echo "      User mail: ${!user_mail}";
    echo "  User password: the workspace's shared password";
    echo "      User role: ${!user_role}";
    echo " ================================================================= ";
  done
  local status=0 ;
  if ! ddev describe -j 2>/dev/null | grep -q '"status":"running"' ; then
    ddev start -y < /dev/null || status=1 ;
  fi
  laminas_write_accounts add || status=1 ;
  cd ${WORKSPACE_ROOT}/${doc_name};
  return ${status} ;
}

# Remove the default accounts from the users table.
function cancel_laminas_users() {
  laminas_enter_project || return 1 ;
  if ! laminas_is_installed ; then
    echo "${PROJECT_NAME} has not the test app (it was built without --install)." ;
    cd ${WORKSPACE_ROOT}/${doc_name}; return 1 ;
  fi
  local user user_name ;
  for user in "${users[@]}" ; do
    user_name="user_${user}_name";
    echo " ---------------------------------------------------------------- ";
    echo "      User name: ${!user_name}";
    echo " ================================================================= ";
  done
  local status=0 ;
  if ! ddev describe -j 2>/dev/null | grep -q '"status":"running"' ; then
    ddev start -y < /dev/null || status=1 ;
  fi
  laminas_write_accounts cancel || status=1 ;
  cd ${WORKSPACE_ROOT}/${doc_name};
  return ${status} ;
}

# What cmd-tools-laminas-cli.sh does: the first of --laminas-cli, --composer, --mode, --logs, --counts, --add-users,
# --cancel-users that was asked for; with none of them, what the app is.
function laminas_cli_tool() {
  trim_project_name ;
  laminas_enter_project || exit 1 ;

  if ! ddev describe -j 2>/dev/null | grep -q '"status":"running"' ; then
    ddev start -y < /dev/null || exit 1 ;
  fi

  if [ ! "${LAMINAS_CLI}" == '_none_' ] ; then
    ddev exec "vendor/bin/laminas ${LAMINAS_CLI}" < /dev/null ;
    exit $? ;
  fi
  if [ ! "${COMPOSER_SCRIPT}" == '_none_' ] ; then
    ddev composer ${COMPOSER_SCRIPT} < /dev/null ;
    exit $? ;
  fi

  if [ ! "${MODE}" == '_none_' ] ; then
    case "${MODE}" in
      production|development) laminas_mode "${MODE}" || exit 1 ; echo "${PROJECT_NAME} runs in ${MODE} mode." ;;
      *) echo "--mode takes production or development, not ${MODE}." ; exit 1 ;;
    esac
  elif [ "${LOGS}" == 'yes' ] ; then
    ddev logs -s web --tail 200 < /dev/null ;
  elif [ "${COUNTS}" == 'yes' ] ; then
    if laminas_is_installed ; then
      ddev exec php bin/webship-test-users.php counts < /dev/null ;
    else
      echo "${PROJECT_NAME} has not the test app (it was built without --install): nothing to count." ;
    fi
  elif [ "${ADD_USERS}" == 'yes' ] ; then
    set_laminas_users ;
    add_laminas_users ;
  elif [ "${CANCEL_USERS}" == 'yes' ] ; then
    set_laminas_users ;
    cancel_laminas_users ;
  else
    echo "${doc_name}/${PROJECT_NAME}: $(laminas_versions)" ;
    echo "  the app:             https://${PROJECT_NAME}.ddev.site" ;
    echo "  the ping address:    https://${PROJECT_NAME}.ddev.site/api/ping" ;
    if [ -f config/development.config.php ] ; then echo "  mode:                development" ; else echo "  mode:                production" ; fi
    if laminas_is_installed ; then
      echo "  the test app:        /login, /account, /album (the accounts: administrator, editor, viewer, each @example.com, the workspace's shared password)" ;
    else
      echo "  the skeleton as it comes (built without --install): no test app, no accounts" ;
    fi
  fi
  cd ${WORKSPACE_ROOT}/${doc_name};
}

# The step pack in the testing stack of a Laminas app. The core's testing_configure calls this in the project folder
# once webship-js is scaffolded and before the dependencies are installed; for a project that is not one of this
# plugin's it changes nothing.
#
# It adds the pack to package.json, lists its step definitions in cucumber.js after webship-js's own, gives cucumber.js
# the tags that keep the pack's assertions that must fail and its development lane out of a normal run, the browser
# messages the app's error statuses cause, and the users registry of the default accounts (a handle a scenario reads,
# mapped to an account), and writes a first feature when the project has none of its own. Every part is skipped when it
# is already there, so a second run adds what the first missed and never resets a suite.
function testing_configure_laminas() {
  local project_path="$1";
  laminas_is_project "${project_path}" || return 0 ;
  if [ ! -f "${project_path}/cucumber.js" ] || [ ! -f "${project_path}/package.json" ] ; then
    echo "  Laminas: cucumber.js is not here yet — run the testing setup again once webship-js is scaffolded." ;
    return 1 ;
  fi

  echo "Adding the Laminas step pack (${LAMINAS_STEPS_PACKAGE} ${LAMINAS_STEPS_VERSION}).";
  set_laminas_users ;
  local registry="" user user_mail user_password ;
  for user in "${users[@]}" ; do
    user_mail="user_${user}_mail"; user_password="user_${user}_password";
    registry="${registry}${user}|${!user_mail}|${!user_password}"$'\n' ;
  done

  local site_name ;
  site_name="$(sed -n 's/^name:[[:space:]]*"\{0,1\}\([A-Za-z0-9._-]*\)"\{0,1\}[[:space:]]*$/\1/p' "${project_path}/.ddev/config.yaml" | head -n 1)" ;

  python3 - "${project_path}" "${LAMINAS_STEPS_PACKAGE}" "${LAMINAS_STEPS_VERSION}" 'CMS' "${registry}" "https://${site_name:-${PROJECT_NAME}}.ddev.site" <<'PYEOF' || return 1
import json, re, sys

project, pack, version, prefix, registry, address = sys.argv[1:7]

# package.json: the pack as a dev dependency, at the release line this plugin was proven on.
pkg_file = project + '/package.json'
pkg = json.load(open(pkg_file))
if pack not in pkg.get('dependencies', {}) and pack not in pkg.get('devDependencies', {}):
    pkg.setdefault('devDependencies', {})[pack] = version
    open(pkg_file, 'w').write(json.dumps(pkg, indent=4) + '\n')
    print('  package.json: %s %s' % (pack, version))

cucumber_file = project + '/cucumber.js'
src = open(cucumber_file).read()
before = src

if ('node_modules/%s/' % pack) not in src:
    line = "'node_modules/%s/tests/step-definitions/**/*.js'," % pack
    core = re.search(r"^([ \t]*)'node_modules/webship-js/tests/step-definitions/[^']*',.*$", src, re.M)
    opening = re.search(r"^([ \t]*)require:[ \t]*\[[ \t]*$", src, re.M)
    if core:
        src = src[:core.end()] + '\n' + core.group(1) + line + src[core.end():]
    elif opening:
        src = src[:opening.end()] + '\n' + opening.group(1) + '  ' + line + src[opening.end():]
    else:
        sys.exit("  cucumber.js has no require list this can add to. Add this line to it:\n    " + line)
    print('  cucumber.js: the step definitions of %s' % pack)

if not re.search(r"^[ \t]*tags:", src, re.M):
    default = re.search(r"^([ \t]*)default:[ \t]*\{[ \t]*$", src, re.M)
    if default:
        pad = default.group(1) + '  '
        block = [
            pad + "// The pack's assertions that must fail, and its development lane, are no part of a normal run.",
            pad + "tags: process.env.CUCUMBER_TAGS || 'not @wip and not @must-fail and not @development',",
        ]
        src = src[:default.end()] + '\n' + '\n'.join(block) + src[default.end():]
        print('  cucumber.js: the tags that keep the assertions that must fail and the development lane out of a normal run')

world = re.search(r"^([ \t]*)worldParameters:[ \t]*\{[ \t]*$", src, re.M)
if not world:
    sys.exit("  cucumber.js has no worldParameters block to add the users registry to.")
pad = world.group(1) + '  '
additions = []
if not re.search(r"^[ \t]*javascript:", src, re.M):
    additions += [
        pad + "// Left out: the browser logs \"Failed to load resource ... status of N\" for every page that answers with an error",
        pad + "// status (a refused login, a refused form, a refusal, an error page); the scenarios that open them expect it.",
        pad + "javascript: { mode: process.env.WEBSHIP_JS_ERROR_MODE || 'warn', levels: ['error'], ignore: 'status of (400|401|403|404|405|422|500)', beforeScenario: false, afterScenario: true },",
    ]
if not re.search(r"^[ \t]*users:[ \t]*\{", src, re.M):
    rows = [r.split('|') for r in registry.splitlines() if r.strip()]
    additions += [
        pad + "// The users registry: a handle a scenario reads, mapped to an account of the site (the default accounts:",
        pad + "// cmd-tools-laminas-cli.sh --add-users). Override one with %s_<HANDLE>_USERNAME, _EMAIL and _PASSWORD." % prefix,
        pad + "users: {",
    ]
    for handle, mail, password in rows:
        env = '%s_%s' % (prefix, handle.upper())
        additions.append(pad + "  %s: { username: process.env.%s_USERNAME || '%s', email: process.env.%s_EMAIL || '%s', password: process.env.%s_PASSWORD || '%s' }," % (handle, env, handle, env, mail, env, password))
    additions.append(pad + "},")
    print('  cucumber.js: the users registry (%s)' % ', '.join(r[0] for r in rows))
if additions:
    src = src[:world.end()] + '\n' + '\n'.join(additions) + src[world.end():]

# The address the suite opens when LAUNCH_URL is not set: the placeholder of the scaffold becomes the site's.
placeholder = "process.env.LAUNCH_URL || 'http://localhost:8080'"
if placeholder in src:
    src = src.replace(placeholder, "process.env.LAUNCH_URL || '%s'" % address)
    print('  cucumber.js: the address of the site (%s)' % address)

if src != before:
    open(cucumber_file, 'w').write(src)
PYEOF

  # A first feature, when the project has none for the app yet.
  local feature="${WORKSPACE_SCRIPTS}/plugins/laminas/site.feature" ;
  if [ -f "${feature}" ] && [ ! -f "${project_path}/tests/features/site.feature" ] ; then
    mkdir -p "${project_path}/tests/features" && cp "${feature}" "${project_path}/tests/features/site.feature" \
      && echo "  tests/features/site.feature: a first feature for the pages, the login, the accounts in their roles and the albums" ;
  fi

  # The scenarios log in as the default accounts: make sure an app with the test app has them.
  if laminas_is_installed "${project_path}" ; then
    if ( cd "${project_path}" && laminas_write_accounts add > /dev/null 2>&1 ) ; then
      echo "  the default accounts are in the app (${users[*]})" ;
    else
      echo "  The default accounts could not be made: is the app running (ddev start in ${project_path})?" ;
    fi
  else
    echo "  ${PROJECT_NAME:-the app} has not the test app (built without --install): only the welcome and error page scenarios of tests/features/site.feature apply." ;
  fi
}
