#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The name of the project: its folder, its DDEV project and its host name.')
parser.add_argument('-i', '--install',
                    action='store_true',
                    default=False,
                    help='Add the test app of the step pack to the skeleton: the login form, role-based access, flash messages, security tokens and the album pages of the framework\'s tutorial, with their tables. Without it the skeleton as it comes (the welcome page and the ping address).')
parser.add_argument('-a', '--add-users',
                    action='store_true',
                    default=False,
                    help='With --install, make the default accounts administrator, editor and viewer (each its own role, @example.com, the workspace\'s shared password). What the test scenarios log in as.')
parser.add_argument('-v', '--laminas-version',
                    default="",
                    help='The release of the official skeleton mezzio/mezzio-skeleton, 3.19.0 (the current one) by default. Example: --laminas-version 3.19.0')
parser.add_argument('-d', '--development',
                    action='store_true',
                    default=False,
                    help='Leave the app in development mode (the debug page of an error). By default it runs in production mode, as a live app does.')
parser.add_argument('-l', '--launch',
                    action='store_true',
                    default=False,
                    help='Open the app in a browser when it is ready.')
ARGEOF
