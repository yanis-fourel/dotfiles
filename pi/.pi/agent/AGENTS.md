# Global Agent Instructions

## TypeSafe Jev

TypeSafe Jev is available using Pi’s saved credentials through codemode’s `models.classify()`. Consider it for bounded classification, rubric scoring, and probability judgments, particularly repeated tasks. Discover available classifiers with `models.getAvailableOfType("classifier", "typesafe")`. Use the main model for nuanced reasoning and writing. Avoid unnecessary calls or sending sensitive data.

## Sub-agents

You may use the `pi-subagents` plugin without a separate request when a task has a clear deliverable and the main agent needs the result rather than the details of how it was produced. Give the subagent a bounded assignment and specify what it should return. The main agent remains responsible for evaluating the result and integrating it into the overall work.
