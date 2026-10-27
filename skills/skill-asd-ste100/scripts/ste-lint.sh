#!/bin/bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# Report heuristic ASD-STE100 findings as FILE:LINE: [rule] message records.
set -euo pipefail
shopt -s extglob

script_dir="$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
word_map="${script_dir}/../assets/word-map.csv"
mode='descriptive'
max_words=''
format=''
findings=0
declare -A map_word=()
declare -A allowed=()
map_phrases=()

# Built-in -ing words that are not verb forms; extend per document with --allow.
ing_ok='during nothing something anything everything bring string spring swing sling ceiling warning morning evening'
# Words ending in -ed that are not past participles.
ed_not_participle='red bed need speed feed seed shed hundred indeed bleed'
# Common irregular past participles for the passive and perfect heuristics.
irregular='been done made given taken shown found put set kept held sent cut written known seen broken worn frozen chosen driven fallen begun built bent bound caught fed felt hung hidden hit laid led left lost meant paid read run said shut sold spent split stuck struck thrown told thought torn understood'
# Abbreviations whose final period does not end a sentence.
abbreviations='e.g. i.e. etc. vs. fig. no. approx.'
# A token ending in . ! or ? (optionally followed by quotes or a parenthesis).
sentence_end=$'[.!?]["\')]*$'

usage () {
	# Help is independent of input files and the word map.
	cat <<'HELP'
ste-lint - Heuristic ASD-STE100 checks for prose
Usage: ste-lint.sh [OPTIONS] [--] [FILE ...]
Options:
  -h, --help            Show help
  --license             Show license information
  -m, --mode MODE       procedural (20-word sentences, passive is an error)
                        or descriptive (25 words, 6-sentence paragraphs; default)
  -n, --max-words N     Override the sentence word limit
  -f, --format FORMAT   org, md or text (default: from extension, else md)
  --map FILE            Use another unapproved-word CSV (columns: unapproved,approved)
  -a, --allow WORD      Do not report WORD (repeatable; technical names and verbs)
Examples:
  bash scripts/ste-lint.sh --mode procedural docs/restart-agent.org
  bash scripts/ste-lint.sh --allow mounting --allow bearing manual.md
  pandoc -t plain report.docx | bash scripts/ste-lint.sh --format text
Reads stdin when FILE is omitted. Skips code blocks, headings and tables.
Findings are candidates for review; the ASD-STE100 dictionary is authoritative.
Output is FILE:LINE: [rule] message, usable by Emacs compilation-mode.
Exit status: 0 no findings, 1 findings, 2 usage or input error.
HELP
}

report () {
	# Every finding uses one grep-style record so editors can jump to it.
	local name="${1}"
	local line_no="${2}"
	local rule="${3}"
	local message="${4}"
	printf '%s:%s: [%s] %s\n' "${name}" "${line_no}" "${rule}" "${message}"
	findings=$((findings + 1))
}

load_map () {
	# Single words are looked up per token; phrases are matched per line.
	local file="${1}"
	local term=''
	local alternative=''
	while IFS=, read -r term alternative || [[ -n "${term}" ]]
	do
		term="${term,,}"
		[[ -z "${term}" || "${term}" == \#* || "${term}" == 'unapproved' ]] && continue
		if [[ "${term}" == *' '* ]]
		then
			map_phrases+=("${term}=${alternative}")
		else
			map_word["${term}"]="${alternative}"
		fi
	done < "${file}"
}

clean_markup () {
	# Emit one KIND<TAB>TEXT record per input line so line numbers survive.
	# KIND is B (paragraph break or skipped line), L (list item) or T (text).
	awk -v fmt="${2}" '
		NR == 1 && $0 == "---" && fmt == "md" { front = 1; print "B\t"; next }
		front { if ($0 == "---") front = 0; print "B\t"; next }
		fmt != "org" && $0 ~ /^[ \t]*(```|~~~)/ { code = !code; print "B\t"; next }
		fmt == "org" && tolower($0) ~ /^[ \t]*#\+begin_(src|example|export)/ { code = 1; print "B\t"; next }
		fmt == "org" && tolower($0) ~ /^[ \t]*#\+end_(src|example|export)/ { code = 0; print "B\t"; next }
		code { print "B\t"; next }
		/^[ \t]*$/ || /^[ \t]*\|/ { print "B\t"; next }
		fmt == "md" && /^#+ / { print "B\t"; next }
		fmt == "org" && (/^\*+ / || /^[ \t]*#/ || /^[ \t]*:[A-Za-z_]+:/) { print "B\t"; next }
		{
			line = $0
			kind = "T"
			if (fmt != "text" && line ~ /^[ \t]*([-+*]|[0-9]+[.)])[ \t]+/) {
				sub(/^[ \t]*([-+*]|[0-9]+[.)])[ \t]+(\[.\][ \t]+)?/, "", line)
				kind = "L"
			}
			# Code, identifiers and URLs count as one word and are never checked.
			gsub(/`[^`]*`/, "CODE", line)
			if (fmt == "org") gsub(/[=~][^=~ \t][^=~]*[=~]/, "CODE", line)
			gsub(/[a-z]+:\/\/[^ \t)\]]+/, "URL", line)
			# Keep link descriptions as prose and drop link targets.
			gsub(/\[\[[^]]*\]\[/, "", line)
			gsub(/\[\[[^]]*\]\]/, "LINK", line)
			gsub(/\]\]/, "", line)
			gsub(/\]\([^)]*\)/, "", line)
			gsub(/[][*]/, "", line)
			print kind "\t" line
		}
	' "${1}"
}

has_word () {
	# Return success when $1 is a member of the space-separated list $2.
	[[ " ${2} " == *" ${1} "* ]]
}

is_participle () {
	# Heuristic: regular -ed forms or a known irregular participle.
	local word="${1}"
	if has_word "${word}" "${irregular}"
	then
		return 0
	fi
	[[ "${word}" == *ed && ${#word} -gt 3 ]] && ! has_word "${word}" "${ed_not_participle}"
}

map_lookup () {
	# Try simple inflection stems so "utilized" and "rotating" match their base.
	local word="${1}"
	local candidate=''
	for candidate in "${word}" "${word%s}" "${word%es}" "${word%d}" "${word%ed}" \
		"${word%ing}" "${word%ing}e" "${word%ies}y" "${word%ied}y"
	do
		# An empty stem (for example from the word "s") is not a valid key.
		[[ -n "${candidate}" ]] || continue
		if [[ -n "${map_word[${candidate}]+set}" ]]
		then
			printf '%s\t%s' "${candidate}" "${map_word[${candidate}]}"
			return 0
		fi
	done
	return 1
}

lint_stream () {
	# Walk tokens across lines so sentences and verb pairs may span line breaks.
	local name="${1}"
	local line_no=0
	local kind=''
	local text=''
	local word=''
	local bare=''
	local stem=''
	local prev=''
	local hit=''
	local entry=''
	local norm=''
	local sentence_words=0
	local sentence_line=0
	local paragraph_sentences=0
	local paragraph_line=0
	local -a words=()

	end_sentence () {
		# Close the open sentence and apply the word limit.
		if [[ ${sentence_words} -gt ${max_words} ]]
		then
			report "${name}" "${sentence_line}" 'sentence-length' \
				"${sentence_words} words (maximum ${max_words} for ${mode} text)"
		fi
		if [[ ${sentence_words} -gt 0 ]]
		then
			paragraph_sentences=$((paragraph_sentences + 1))
		fi
		sentence_words=0
		prev=''
	}

	end_paragraph () {
		# Descriptive paragraphs keep to six sentences.
		end_sentence
		if [[ "${mode}" == 'descriptive' && ${paragraph_sentences} -gt 6 ]]
		then
			report "${name}" "${paragraph_line}" 'paragraph-length' \
				"${paragraph_sentences} sentences (maximum 6)"
		fi
		paragraph_sentences=0
		paragraph_line=0
	}

	while IFS=$'\t' read -r kind text
	do
		line_no=$((line_no + 1))
		if [[ "${kind}" != 'T' ]]
		then
			end_paragraph
			[[ "${kind}" == 'B' ]] && continue
		fi
		text="${text//’/\'}"

		# Multi-word unapproved phrases are matched on normalized lowercase text.
		norm="${text,,}"
		norm=" ${norm//[^a-z0-9\']/ } "
		norm="${norm//+( )/ }"
		for entry in "${map_phrases[@]}"
		do
			if [[ "${norm}" == *" ${entry%%=*} "* ]]
			then
				report "${name}" "${line_no}" 'unapproved-word' \
					"'${entry%%=*}' -> ${entry#*=}"
			fi
		done

		read -ra words <<< "${text}"
		for word in "${words[@]}"
		do
			if [[ ${sentence_words} -eq 0 ]]
			then
				sentence_line="${line_no}"
				[[ ${paragraph_line} -eq 0 ]] && paragraph_line="${line_no}"
			fi
			sentence_words=$((sentence_words + 1))
			bare="${word,,}"
			bare="${bare##+([^a-z0-9\'])}"
			stem="${bare%%+([^a-z0-9\'.])}"
			bare="${stem%%+([.\'])}"

			if [[ "${bare}" =~ (n\'t|\'re|\'ll|\'ve|\'m)$ ]]
			then
				report "${name}" "${line_no}" 'contraction' "'${bare}': write the full words"
			elif [[ -n "${bare}" && -z "${allowed[${bare}]+set}" ]]
			then
				if hit="$(map_lookup "${bare}")"
				then
					report "${name}" "${line_no}" 'unapproved-word' \
						"'${bare}' -> ${hit#*$'\t'}"
				elif [[ "${bare}" =~ ^[a-z]+ing$ && ${#bare} -gt 5 ]] && ! has_word "${bare}" "${ing_ok}"
				then
					report "${name}" "${line_no}" 'ing-form' \
						"'${bare}': use an approved verb form unless it is a technical name"
				fi
				if has_word "${prev}" 'is are was were be been being' && is_participle "${bare}"
				then
					if [[ "${mode}" == 'procedural' ]]
					then
						report "${name}" "${line_no}" 'passive-voice' \
							"'${prev} ${bare}': write an active command"
					else
						report "${name}" "${line_no}" 'passive-voice' \
							"'${prev} ${bare}': use the active voice unless the participle is an adjective"
					fi
				elif has_word "${prev}" 'has have had' && is_participle "${bare}"
				then
					report "${name}" "${line_no}" 'verb-tense' \
						"'${prev} ${bare}': use the simple past or present"
				fi
			fi
			prev="${bare}"

			# A terminal . ! or ? closes the sentence unless it ends an abbreviation.
			if [[ "${word}" =~ ${sentence_end} ]] && ! has_word "${stem}" "${abbreviations}"
			then
				end_sentence
			fi
		done
	done
	end_paragraph
}

main () {
	# Parse options before reading the word map or any input.
	while [[ $# -gt 0 ]]
	do
		case "${1}" in
			-h|--help) usage; return 0 ;;
			--license)
				printf '%s\n' 'AGPL-3.0-or-later; https://www.gnu.org/licenses/agpl-3.0.html'
				return 0 ;;
			-m|--mode|-n|--max-words|-f|--format|--map|-a|--allow)
				if [[ $# -lt 2 ]]
				then
					printf 'ste-lint: %s requires a value\n' "${1}" >&2
					return 2
				fi
				case "${1}" in
					-m|--mode) mode="${2}" ;;
					-n|--max-words) max_words="${2}" ;;
					-f|--format) format="${2}" ;;
					--map) word_map="${2}" ;;
					*) allowed["${2,,}"]=1 ;;
				esac
				shift 2 ;;
			--) shift; break ;;
			-) break ;;
			-*) printf 'ste-lint: unknown option: %s\n' "${1}" >&2; return 2 ;;
			*) break ;;
		esac
	done

	# Validate settings that change rule limits.
	case "${mode}" in
		procedural) [[ -n "${max_words}" ]] || max_words=20 ;;
		descriptive) [[ -n "${max_words}" ]] || max_words=25 ;;
		*) printf 'ste-lint: mode must be procedural or descriptive: %s\n' "${mode}" >&2; return 2 ;;
	esac
	if [[ ! "${max_words}" =~ ^[1-9][0-9]*$ ]]
	then
		printf 'ste-lint: --max-words needs a positive integer: %s\n' "${max_words}" >&2
		return 2
	fi
	case "${format}" in
		''|org|md|text) ;;
		*) printf 'ste-lint: format must be org, md or text: %s\n' "${format}" >&2; return 2 ;;
	esac
	if [[ ! -f "${word_map}" || ! -r "${word_map}" ]]
	then
		printf 'ste-lint: cannot read word map: %s\n' "${word_map}" >&2
		return 2
	fi
	load_map "${word_map}"

	# Check every input before linting so a typo does not hide behind findings.
	local file=''
	local file_format=''
	for file in "$@"
	do
		if [[ "${file}" != '-' && ( ! -f "${file}" || ! -r "${file}" ) ]]
		then
			printf 'ste-lint: cannot read file: %s\n' "${file}" >&2
			return 2
		fi
	done
	[[ $# -gt 0 ]] || set -- '-'
	for file in "$@"
	do
		file_format="${format}"
		if [[ -z "${file_format}" ]]
		then
			case "${file}" in
				*.org) file_format='org' ;;
				*.txt) file_format='text' ;;
				*) file_format='md' ;;
			esac
		fi
		if [[ "${file}" == '-' ]]
		then
			lint_stream '<stdin>' < <(clean_markup /dev/stdin "${file_format}")
		else
			lint_stream "${file}" < <(clean_markup "${file}" "${file_format}")
		fi
	done
	[[ ${findings} -eq 0 ]] || return 1
}

main "$@"
