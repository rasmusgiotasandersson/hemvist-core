# Offer the desktop app at the end of the core's setup

Scope: project

## What it is about

Rasmus's call (2026-12-20): after an agent has set up git, uv and the project from the core, it also asks whether to install the Hemvist desktop app and, on a yes, does it, since git and uv are by then in place. The app is the friendlier way to work in a project, and a person who followed `SETUP.md` has no other way to learn it exists.

## What will change

`SETUP.md` gets a step between making the project and the optional later steps: ask in plain words whether to install the app, and if yes clone `hemvist-app` and follow the `SETUP.md` there (which adds Node, builds and starts the app, and opens the new project in it). On a no, say it can be done later.

## How it will be checked

Read through against the app's `SETUP.md` for consistency. The install itself is the app's own, checked there.

## Needs deciding

Nothing.

## Outcome

`SETUP.md` has a new step 6 that offers the desktop app once git and uv are in place and, on a yes, clones `hemvist-app` beside the project and follows the `SETUP.md` there; a no is fine and can be revisited. The later optional step became 7. The app's own `SETUP.md` was adjusted to match (skip making a clone when the folder already is one). Read through for consistency; the install itself is the app's, checked there.
