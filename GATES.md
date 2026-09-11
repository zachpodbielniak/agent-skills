# Gates: skill file structure

OWNS: skills/**, scripts/validate-skills.sh, tests/skill-structure.sh, Makefile, docs/skill-structure.org, GATES.md

Scope: Audit every skill against Skills Directory, preserve existing procedures while organizing resources, and make the writer enforce the same conventions.

- [x] G1: Every skill passes discovery metadata, local section, resource naming, and relative file link checks.
  CHECK: make validate-skills
  EXPECT: Skill structure passed:
  EVIDENCE: exit=0; shell=/bin/sh; cwd=/var/home/zach/source/projects/agent-skills/trees/skill-file-structure; path=045d5be3f59b/14 entries; EXPECT=matched; output-sha256=dfe66f49117c55f850eb9dc2ceda69ff73aacca5cf72789504261f5c4ad9e73d; output-bytes=1092

- [x] G2: Extracted guidance and relocated course resources preserve their content and resolve from their callers.
  EVIDENCE: Compared nonempty nonheading instruction/code lines from all seven original oversized skills with the reorganized bundles using sort/comm: no missing lines. cmp confirmed all five moved course runtime files byte-identical. Reviewed renamed template callers and topic indexes; local Markdown links checked by G1. Five complete output templates retain 199–261 lines with explicit audit justifications.

- [x] G3: The writer and repository specification teach matching structure, conditional loading, and validation.
  EVIDENCE: Reviewed skills/README.md Bundle Structure and Loading/Validation and skill-skill-writer steps 4–6 together: both specify metadata, resource purposes/names, conditional resource loading, advisory size limits, documented exceptions, and validator commands. Descriptions retain capability and trigger within 200 characters; all body workflows and concrete examples remain present.

- [x] G4: Structure validation rejects malformed fixtures and existing installation checks pass.
  CHECK: make tests
  EXPECT: Installation tests passed.
  EVIDENCE: exit=0; shell=/bin/sh; cwd=/var/home/zach/source/projects/agent-skills/trees/skill-file-structure; path=045d5be3f59b/14 entries; EXPECT=matched; output-sha256=8dea51d40d2f8699d5cb42b6d0d2841f045d7c9feb14ee335d48bc7044184aa7; output-bytes=1332

- [x] G5: Upstream skills CLI installs every complete bundle with relocated references and assets intact.
  CHECK: make tests-skills-cli
  EXPECT: Skills CLI installation passed for
  EVIDENCE: exit=0; shell=/bin/sh; cwd=/var/home/zach/source/projects/agent-skills/trees/skill-file-structure; path=045d5be3f59b/14 entries; EXPECT=matched; output-sha256=720d15c8f3bd6847815dbe470c3af8ba0fab13d28e706f516973b830575bf3ee; output-bytes=10143
