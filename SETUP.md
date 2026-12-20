# SETUP.md

Instructions for an AI agent that a person has opened in a folder and asked to start a Hemvist project ("set this up", "start a project from this", "install this"). The person may know nothing about terminals or git. They do not need to: you do the work, they say yes.

## How to behave

- Speak plainly. Say what you are about to do and why in a sentence, with no jargon, and introduce any technical word the first time you use it.
- Installing software changes their computer. Before each install, say what it is and what it is for, and wait for a yes. Never install anything you have not said you would.
- Run every command yourself. Never hand the person a command to type. Only they can type their computer's password into a system prompt, approve a dialog or restart; say plainly when you reach one.
- Never ask for, read, store or repeat a password, a token or a key.
- If something fails, read the error, try the obvious fix once, then say in plain words what went wrong and what is needed.

## What is needed

Two tools: **git** (keeps a project's history) and **uv** (runs the Python scripts the core carries, and brings its own Python). Check with `git --version` and `uv --version`. An AI coding agent is needed too, and the person has one, since you are it.

## Steps

1. **Which system.** macOS and Linux work directly. Windows works through WSL (the Windows Subsystem for Linux, a Linux that runs inside Windows): if this is Windows and not already WSL, say that WSL is needed, that installing it asks for an administrator's approval and a restart, and run `wsl --install` from an administrator terminal if you can; otherwise tell them to search "Terminal" in the Start menu, right-click it and choose "Run as administrator". After the restart, continue inside WSL.
2. **Install what is missing, with a yes.**
   - macOS: `git --version` offers Apple's command line tools in a dialog the person approves, or `brew install git uv` if Homebrew (https://brew.sh) is there; otherwise uv installs with `curl -LsSf https://astral.sh/uv/install.sh | sh`.
   - Linux and WSL: git from the package manager (`sudo apt install git`, or `dnf`, `pacman`, `zypper`), which asks for the password; uv with `curl -LsSf https://astral.sh/uv/install.sh | sh`. Open a new shell afterwards so the new tools are found.
3. **Ask the project's name**, a short one without spaces (it becomes the folder's name), and where it should live (the home folder is a good default).
4. **Make the project.** `git clone https://github.com/rasmusgiotasandersson/hemvist-core NAME`, then `cd NAME`, then `echo y | uv run new_project.py` (the script asks for a confirmation; `echo y` gives it). It replaces the clone's history with a fresh one that starts with the project, pins the core, adds the starter files and makes the first commit. It stops with a message if something is wrong; read it and fix that.
5. **Start working.** Open the agent in the new folder. Its `AGENTS.md` and `PROJECT.md` tell the next agent the rules and send it to a first conversation about what the project is for, since nothing says that yet. Tell the person that is what happens next, and begin it if they are ready.
6. **Offer the desktop app.** With git and uv in place, ask in plain words: the Hemvist desktop app is the friendlier way to work in a project (the plan as a board, conversations, history, one-click backup), and it takes a few minutes to install. Do you want it? On a yes, clone it with `git clone https://github.com/rasmusgiotasandersson/hemvist-app` (next to the project, not inside it) and follow the `SETUP.md` in that clone: it adds Node, builds the app and starts it, and the project you just made is then found under Projects. On a no, say it can be done any time by asking you again. Everything else works without the app.
7. **Later, optional.** A project works with no account anywhere. When they want a safe copy or to work with colleagues, GitHub is the usual place, and the desktop app does it in a few plain steps; with only the terminal, `gh repo create NAME --private --source . --push` does it after `gh auth login`.

## Notes

- Followed on macOS only: the commands for Linux and WSL come from the tools' own guides.
- The rules a project's agents follow are in the project's own `.hemvist/AGENTS.md`, not here.
