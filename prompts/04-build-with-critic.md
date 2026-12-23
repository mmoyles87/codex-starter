# Build something with a critic

The model that wrote the code is a poor judge of it. Here one agent builds, and a separate agent that
never saw the reasoning grades the result against criteria written before the work started.

## Start a project

In an empty folder:

```text
I want to build: <what it does, who uses it, where it runs>.

Interview me until you could write a one-page spec: what the first version must do, what it must not
do, the stack, and how I'll know it works. Recommend an answer with each question.

Then set up the repository:
- README.md: what it is and how to run it.
- AGENTS.md: the commands to build, run and test, the layout, and rules specific to this project.
  Under 60 lines.
- scripts/check.sh: runs the build, the linter and the tests, and exits 0 only when all pass.
- A GitHub Actions workflow that runs scripts/check.sh on every pull request.
- .gitignore and, if needed, .env.example.

Make one small end-to-end feature work before anything else. Commit it, and create the GitHub
repository as private.
```

## Build a feature

```text
$build-with-critic <what you want, and how you would check that it works>
```

## Fix a bug

```text
$build-with-critic Fix this bug: <what happens, what should happen, how to reproduce it>.
Reproduce it with a failing test before you change any code.
```

## Judge something that already exists

```text
Spawn the critic agent. Have it grade <file, page or branch> against these criteria: <list>.
Give it only the criteria and the location. Report its table as it wrote it. Don't fix anything yet.
```

The critic is told not to edit files, but in an interactive session it has the same permissions as
the session that started it. Look at the diff before you merge.
