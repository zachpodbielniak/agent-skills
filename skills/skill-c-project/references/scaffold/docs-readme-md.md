#### `docs/00_index.org`

Create an org index with links to the generated documentation:

```org
#+title: Project documentation
#+description: Architecture and build documentation
#+authors: Project authors
#+categories: development
#+created: <ISO 8601 timestamp with offset>
#+updated: <ISO 8601 timestamp with offset>
#+version: 1.0

* Contents

- [[file:architecture.org][Architecture]]
- [[file:building.org][Building and testing]]
```

Replace the project title, authors, and timestamps with actual values. Link optional plugin/configuration documentation only when that subsystem exists.
