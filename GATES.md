# Gates: unified C project skill

OWNS: skills/**, agents/**, README.md, docs/**, scripts/install.sh, tests/**, Makefile, GATES.md

Scope: Consolidate six C/GObject skills into one discoverable skill-c-project bundle, with task-specific references informed by clawtilla and working installation/discovery.

- [x] G1: One C project entrypoint covers all six former capabilities, with no retired discoverable duplicates in the repository.
  EVIDENCE: Reviewed frontmatter and routing table against scaffold/types/interfaces/tests/build/MCP; one SKILL.md in the C bundle and no former six skill directories. Upstream CLI discovers and installs 11 total bundles. Metadata explicitly covers C project changes and excludes generic non-C/MCP requests; automatic model selection remains client-dependent.

- [x] G2: Shared C guidance reflects inspected clawtilla code, current user conventions, and task-specific ownership/build/test requirements.
  EVIDENCE: Read clawtilla at 88a88fe, including build files, CLAUDE.md sections, umbrella/types headers, agent lifecycle, computer abstraction, trigger interfaces/boxed records, and tests. references/clawtilla-patterns.md names evidence; conventions/dependencies/async-contexts capture reusable behavior and distinguish project-specific choices. Corrected host dependency installation, warning suppression, generated headers, test targets, org docs, and incomplete type examples.

- [x] G3: All moved references and templates remain reachable, and repository callers name the unified skill.
  EVIDENCE: Traversed Markdown file links from the new entrypoint with fence-aware extraction and verified all 125 bundle files reachable with no missing internal edges. Both affected agent definitions and current installation examples now name skill-c-project. Original names remain only in migration code/tests and historical mapping documentation.

- [x] G4: Structure validation, regression tests, ShellCheck, and full-bundle CLI discovery/installation pass.
  CHECK: make tests && make tests-skills-cli
  EXPECT: Skills CLI installation passed for
  EVIDENCE: exit=0; shell=/bin/sh; cwd=/var/home/zach/source/projects/agent-skills/trees/c-project-skill; path=1ab8ea21d4d7/14 entries; EXPECT=matched; output-sha256=d1da59e87ecaee829c3526f1e007617d0f69cce5162f32c7a7c8a3fdd513477e; output-bytes=8817

- [x] G5: Actual type/interface reference examples compile warning-free and preserve object, boxed-value, and dispatch behavior.
  CHECK: make tests-c-project
  EXPECT: C project reference contracts passed.
  EVIDENCE: exit=0; shell=/bin/sh; cwd=/var/home/zach/source/projects/agent-skills/trees/c-project-skill; path=1ab8ea21d4d7/14 entries; EXPECT=matched; output-sha256=203c043829d0870d02f6e8da4c871826c644f620dcdd712783759b3e898963b5; output-bytes=286
