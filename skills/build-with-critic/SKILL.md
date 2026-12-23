---
name: build-with-critic
description: Build or fix something in rounds, with an independent critic grading each round against written criteria. Use for features, bug fixes with real logic, and documents that must be right. Skip for one-line changes.
---

# Build with a critic

The builder does not get to mark its own work done. A critic that has not seen the builder's
reasoning grades the result.

## 1. Write the criteria

Before you change anything, write 3 to 10 numbered criteria in the chat. Each one must be checkable
by opening a file or running a command. "Handles errors well" is not checkable. "A missing config
file prints the path and exits 1" is.

Include every requirement in the request, the ways it is likely to break, and "existing tests still
pass". If a requirement can be read two ways and the choice matters, ask before you build.

## 2. Build

Make the smallest change that meets the criteria. Add tests. Run the project's checks.

## 3. Send it to the critic

Spawn the `critic` agent as a new subagent. Give it only:

- the original request, word for word
- the numbered criteria
- how to see the change, such as `git diff main` plus any untracked files
- the command that runs the tests

Don't give it your plan, your reasoning, or your opinion of the result. If the `critic` agent isn't
available, stop and say so. Don't grade the work yourself.

## 4. Fix the gaps

Fix every FAIL, biggest first. Then send the work to a new critic with the same criteria. You may
add a criterion between rounds. You may not remove or loosen one without asking.

## 5. Stop

Stop when one of these is true:

- Every criterion is PASS or a justified CANNOT_VERIFY. Commit, then report.
- The same gap survived two rounds. Stop and show what you tried.
- You have done 4 rounds. Stop and list what is still open.
- A gap needs a decision only the user can make. Ask that one question.

Report the final table of criteria with evidence, the number of rounds, and anything that could not
be verified.
