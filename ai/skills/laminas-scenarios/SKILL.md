---
name: laminas-scenarios
description: Write webship-js scenarios for an app of the Laminas middleware framework (Mezzio) in the Webship Workspace from phrases that exist — the Laminas step pack's steps by area (the session and its refusals, roles and permissions, the welcome, error and debug pages, a JSON address, the errors a form prints next to a field, flash messages, security tokens and a forged form, lists in pages with their rows and links, the confirmation of a deletion), the handles of the users registry, the traps found on a real app, and three features that pass on an app built with the test app and the default accounts. Use when writing or fixing a scenario for a Laminas app, choosing a step for a page, a form or a list, or turning a manual check of a role or a form into a feature.
---

# laminas-scenarios

Scenarios for an app built with the Laminas plugin (`bash cmd-laminas-project.sh <site> --install --add-users`, the
official skeleton with the test app of the step pack) in a container-based workspace (DDEV by default), tested with
webship-js and `@webship-js/laminas-steps` once `bash cmd-tools-testing.sh <site>` set the project up. Every phrase
below exists in the pack or in webship-js; a scenario names no platform.

## The accounts

Log in by a handle of the users registry in `cucumber.js`: `administrator` (add, edit, delete albums), `editor` (add,
edit) and `viewer` (read). Never write a password; never create or delete an account in a suite.

## The session

```gherkin
Given I am a logged in user with the "editor" user
When I log in as "viewer" with the login form
When I log in with the username "viewer" and the password "wrong-password"
Then I should see the error message "Invalid credentials; please try again"
And the "Username" field should hold the username of "viewer"
Then I should be logged in as "editor"
Then I should not be logged in
When I log out
When my session expires
Then I should see the login form
Given I am an anonymous user
When I fill in "Username" with the username of "viewer"
And I fill in "Password" with the password of "viewer"
And I click the "Log in" button
```

## Roles and permissions

```gherkin
Then I should have access to "/album"
But I should not have access to "/album/add"
And the response status code should be 403
Then the access to "/album/delete/1" should be:
  | account       | access  |
  | visitor       | login   |
  | viewer        | denied  |
  | administrator | allowed |
```

## The framework's pages

```gherkin
When I go to the homepage
Then I should see the welcome page
Then the address "/api/ping" should answer JSON with the key "ack"
When I go to "/no-such-page-of-the-app"
Then I should see the 404 error page
When I go to "/webship-test/error"
Then I should see the 500 error page
And the page should not show debug information
And the page should show debug information
And the debug page should name the exception "RuntimeException"
```

The debug page shows only in development mode (`bash cmd-tools-laminas-cli.sh <site> --mode development`): tag those
scenarios `@development`, and put the app back with `--mode production`. Scenarios that open an error page carry
`@js-off` (the browser logs "Failed to load resource" for it).

## Forms and messages

```gherkin
When I go to "/album/add"
And I press "Add"
Then the "Title" field should show the error "Value is required and can't be empty"
And the "Artist" field should not show an error
And the response status code should be 422
Then I should see the success message "Album added: Webship test album"
Then I should not see any error messages
When the security token of the form expires
Then the form should be refused as a forged request
When a page of another site sends the login form of "administrator" to "/login"
Then the login form should be refused as a forged request
```

## Lists in pages

```gherkin
When I go to "/album"
Then the list should have 3 pages
And I should be on page 1 of the list
And the list should show 5 rows
When I go to the next page of the list
When I go to page 3 of the list
Then the list should have a row with "Tide and Time"
And the list should not have a row with "Webship test album"
Given the list at "/album" has no row with "Webship test album"
When I click "Edit" for the "Born To Die" row of the list
When I click "Delete" for the "Webship test album" row of the list
Then I should be asked to confirm the deletion of "Webship test album"
When I confirm the deletion
When I cancel the deletion
```

## Traps found on a real app

- `I press "Log in"` takes the first link or button with that text, and the navigation has a "Log in" link: press the
  form's button with `I click the "Log in" button`.
- A refused login answers HTTP 401, a refused form 422, a forged form 400, a refusal of the authorization middleware
  403 with an empty page.
- The tokens of the forms are single-use: a form sent again needs the new token of the page the app answered with.
- The list holds five albums to a page, ordered by artist: an album a scenario adds may land on any page; the list
  steps read every page.
- After a login the app goes to the account page; a page that needs a session sends a visitor to `/login`.

## Examples

- [`examples/session.feature`](examples/session.feature): the login form, its refusals, who is logged in, logging out, a session that ends.
- [`examples/access.feature`](examples/access.feature): what each role may open, as a table and one by one.
- [`examples/albums.feature`](examples/albums.feature): the list's pages, a refused form, an album added, edited and deleted after a confirmation.

Copy them into `tests/features/` of a project of an app built with `--install --add-users` and run them:

```bash
bash cmd-tools-testing.sh <site> --run --path tests/features/session.feature
```

## The book

For any automated functional testing in this work (a Gherkin feature, a step definition, choosing a
step, a test run and its failures), read the book *Automated Functional Testing Recipes* first.

- **Where.** Use the first that exists: `.claude/automated-functional-testing-recipes/` in the project,
  `~/.claude/automated-functional-testing-recipes/` (installed by webship/webship-js-ai-agent,
  webship/webship-js-skills or webship/ai-agents), or
  https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes
- **How.** Its `README.md` first, then the chapter that matches the task (one file per chapter,
  named by its subject), not the single complete file.
- **Which wins.** The installed webship-js package and the step pack are the source of truth for
  step phrasing. When they differ from the book, follow them and say so.
- **For Laminas.** Start with `ch10-authentication-authorization.md` (logins, refusals and what each role may do),
  `ch06-form-testing-recipes.md` (the fields, errors and buttons of a form) and `ch07-waiting-dynamic-content.md`
  (waiting on the app's own signals, never on the clock).
