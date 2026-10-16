# Legal issue triage

Read during intake and release review. This is an engineering review checklist, not a legal opinion. Identify jurisdictions and actual facts before applying rules. The cited materials were checked on 2026-10-16; some are explicitly the 2024 U.S. Code edition. Recheck current law, national implementation, controlling decisions, contracts, and any time-limited exemption when making a project-specific decision. If current authoritative sources are unavailable, mark the legal question unresolved.

## Decision record

For each issue record the proposed activity, affected materials, jurisdiction, applicable agreement or authority with section/URL and date, facts supporting applicability, uncertainties, reviewer/decision owner, decision, conditions, and permitted distribution scope. Keep sensitive agreements and legal advice restricted. Ordinary agent records are not automatically privileged.

An engineering reviewer may attest to provenance and controls. A qualified legal reviewer determines disputed legal applicability. Avoid mandatory counsel review for every routine test: escalate the particular question whose resolution changes access, implementation, disclosure, or release.

## Distinct questions

| Area | Review question | Consequence for the work |
|------|-----------------|--------------------------|
| Access and contract | How was each copy obtained; what EULA, service terms, NDA, employment obligations, or access authorization applies? | Do not assume possession or a public URL grants analysis, disclosure, or redistribution rights; resolve conflicts before dependent activity. |
| Copyright | Is the transferred item functional information or protected expression; is the proposed use permitted? | Independently author code and expressive material; review exact interface items individually. |
| Anti-circumvention | Is an access control involved; does a specific authorization or exception cover the act and its purpose? | Hold the affected bypass or distribution of circumvention means pending a documented basis. |
| Trade secrets | Was acquisition lawful, and are disclosure or use constrained by confidentiality obligations? | Exclude leaks and confidential material lacking a usable rights basis; independent authorship does not cure wrongful acquisition. |
| Patents | Are there known relevant claims, standards commitments, licenses, or target-market concerns? | Escalate claim-specific concerns; independent invention is not a general patent defense, and a keyword search is not freedom-to-operate clearance. |
| Trademarks and appearance | Would names, logos, packaging, or visual imitation imply affiliation or reproduce protected design? | Use original branding and presentation; review necessary compatibility references and any design/trade-dress issues. |
| Data and privacy | Do recordings, databases, fixtures, or outputs contain personal data, customer content, or database-rights concerns? | Minimize, synthesize, restrict, and separately review permitted use and distribution. |
| Dependencies and release | Are reused libraries, headers, SDKs, snippets, fonts, assets, or generated outputs licensed compatibly? | Maintain provenance, notices, corresponding-source obligations where applicable, and an accurate bill of materials. |

No single row clears the others. “Open source,” “abandonware,” “educational,” “internal only,” or “we bought a copy” is not a complete rights analysis. Choosing AGPL for new code does not confer rights over third-party material.

## U.S. starting points

Copyright distinguishes protected expression from ideas and methods; that does not automatically settle the treatment of a particular interface, structure, or copied passage. Use the actual facts and applicable decisions rather than asserting that every API is free to copy. [17 U.S.C. § 102, 2024 edition](https://www.govinfo.gov/content/pkg/USCODE-2024-title17/html/USCODE-2024-title17-chap1-sec102.htm).

The interoperability provision has conditions concerning lawful use, purpose, necessity, previously available information, infringement, and onward disclosure. It is not a blanket exemption for cloning a product. Analyze circumvention and distribution of tools separately; a noninfringing end product does not by itself establish permission for every intermediate act. [17 U.S.C. § 1201, especially (a), (b), and (f)](https://uscode.house.gov/us/usc/119-118/t17/s1201/).

The federal trade-secret definition excludes reverse engineering and independent derivation from “improper means”; do not read that as overriding contracts or blessing leaked material. [18 U.S.C. § 1839(6), 2024 edition](https://www.govinfo.gov/content/pkg/USCODE-2024-title18/html/USCODE-2024-title18-partI-chap90-sec1839.htm).

Patent infringement requires separate analysis of covered acts and applicable claims, rather than only copying. Refer known patent concerns to qualified review. [35 U.S.C. § 271, 2024 edition](https://www.govinfo.gov/content/pkg/USCODE-2024-title35/html/USCODE-2024-title35-partIII-chap28-sec271.htm).

## EU starting points

The Software Directive distinguishes observation/study/testing during authorized acts under Article 5(3) from decompilation for interoperability under Article 6. The latter has necessity, access, scope, purpose, and disclosure restrictions, including limits on substantially similar expression. Article 8 preserves other bodies of law and voids certain conflicting contract terms. Check the relevant Member State's implementation and applicable decisions; do not treat the Directive as a universal rule or assume it settles non-EU law. [Directive 2009/24/EC, Articles 5, 6, and 8](https://eur-lex.europa.eu/eli/dir/2009/24/oj/eng).

## Hold points

- Unknown provenance: hold use/export of that material; continue requirements planning from independently permitted sources.
- Disputed terms, confidentiality, or circumvention basis: prepare a precise factual question and hold the affected action pending qualified review.
- Necessary exact-copy interface item: record alternatives and necessity, then obtain a scoped disposition before export.
- Known patent, trademark, design, database, or privacy issue: track separately; do not mark resolved merely because code was independently written.
- Unresolved material release issue: assemble the exact release packet but do not publish it under a claim of clearance.

Record decisions as scoped and attributable: `approved for the stated purpose`, `pending`, or `excluded`. Never convert silence, an agent guess, or a passed test suite into legal approval.
