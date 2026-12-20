---
type: reference
name: PROJECT.md Front Matter Schema Reference — Schema 5
description: Comprehensive reference for YAML front matter syntax in PROJECT.md files (schema version 5)
updated: 2026-12-20
---

# PROJECT.md Front Matter Schema Reference — Schema 5

Comprehensive reference for the YAML front matter syntax used in PROJECT.md files, including multi-season and multi-language support.

> **Current schema version: 5** (SwiftProyecto 5.0.0+). Schema 5 has **no `cast:` key**: a production's cast lives in `CAST.md`, owned by [SwiftReparto](https://github.com/intrusive-memory/SwiftReparto). To move a schema 3 or 4 file over, see [Schema Detection & Migration](#schema-detection--migration). The `_v4` in this file's name is kept only so that existing links keep working.

**See Also**: 
- [AGENTS.md](../AGENTS.md) for the library quick reference
- [PROJECT_MD_RULES.md](PROJECT_MD_RULES.md) for the rules on modifying PROJECT.md
- [EXAMPLE_PROJECT.md](EXAMPLE_PROJECT.md) for a working example
- [AGENTS_PROPERTY_SPEC.md](AGENTS_PROPERTY_SPEC.md) for the `agents:` key
- [EXTENDING_PROJECT_MD.md](EXTENDING_PROJECT_MD.md) for app-specific settings
- [MIGRATION_GUIDE.md](MIGRATION_GUIDE.md) for upgrading from v3.x to v4 (historical)
- [VARIANT_REFERENCE.md](VARIANT_REFERENCE.md) for variant patterns

---

## Structure

PROJECT.md files consist of two parts:

```markdown
---
# YAML Front Matter (metadata)
schemaVersion: 5
type: project
title: "..."
author: "..."
created: 2026-01-15T10:30:00Z
seasons:
  - number: 1
    episodes: 10
---

# Markdown Body
# Project Description

Content below the front matter separator...
```

The front matter is delimited by `---` markers and contains YAML key-value pairs. Keys may appear in any order.

---

## Front Matter Fields

### Schema Versioning

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `schemaVersion` | Integer | Optional* | Schema version. `5` is current. History: absent = v3 legacy; `4` = multi-season schema, with `cast:`; `5` = no `cast:` key. |

*A file without `schemaVersion` still parses, but it is treated as v3 and validated by the looser v3 rules. Always declare `schemaVersion: 5` in new files. Every write stamps `5` (`ProjectSchemaVersion.current`).

### Core Metadata (Required)

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `type` | String | ✅ Yes | File type: `"project"` (single project or variant) or `"overview"` (master index, which also sets [`projectType`](#project-type-optional)) |
| `title` | String | ✅ Yes | Project title (e.g., "Podcast Meditations") |
| `author` | String | ✅ Yes | Project creator/author name |
| `created` | ISO 8601 Timestamp | ✅ Yes | Project creation date (e.g., `2025-01-25T00:00:00Z`). Every timestamp in PROJECT.md needs a date, a time and a zone: a bare date (`2025-01-25`) or fractional seconds fail to parse. |

### Project Metadata (Optional)

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| `updated` | ISO 8601 Timestamp | — | Last update date |
| `description` | String | — | Long-form project description (2-3 sentences) |
| `genre` | String | — | Content genre (e.g., "Documentary", "Screenplay", "Podcast") |
| `tags` | Array of Strings | — | Project tags (e.g., `[mindfulness, self-care, meditation]`) |

### Project Type (Optional)

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| `projectType` | String | — (validated as `"project"`) | `"overview"` marks a master file, `"project"` a single project or variant |

Master files set both `type: overview` and `projectType: overview`. `type` is the required file type, but the library recognizes a master by `projectType: overview` or a non-empty `variants` array, and `proyecto validate` applies its overview rules only when `projectType` is `overview`.

### Season Definitions (Optional)

Multi-season projects use the `seasons` array to define per-season metadata:

```yaml
seasons:
  - number: 1
    title: "Year One"
    description: "Books I-IV of Meditations"
    episodes: 365
    releaseDate: 2025-01-25T00:00:00Z
    episodesDir: episodes/season-1
    filePattern: "*.fountain"
    introFile: intro.md
    outroFile: outro.md
    tts:         # Optional: override master TTS config for this season
      providerId: apple
      languageCode: en-US
```

**Season Fields:**

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `number` | Integer | ✅ Yes | Season number (positive, unique per project) |
| `title` | String | — | Season title (e.g., "Year One", "Act I") |
| `description` | String | — | Season summary |
| `episodes` | Integer | ✅ Yes | Episode count for this season (greater than 0) |
| `releaseDate` | ISO 8601 Timestamp | — | Season release date |
| `episodesDir` | String | — | Directory containing this season's episode files (relative to project root) |
| `filePattern` | String or Array | — | Glob pattern(s) matching episode files (e.g., `"*.fountain"` or `["*.fountain", "*.md"]`) |
| `introFile` | String | — | Path to season intro file (relative to project root) |
| `outroFile` | String | — | Path to season outro file (relative to project root) |
| `tts` | Object | — | Season-specific TTS config (overrides master for this season) |

A top-level `season:` / `episodes:` pair is the v3 form. It is still read, as `seasons[0]`, when there is no `seasons` array. Don't use it in new files: top-level `episodes:` without `season:` is ignored, and the next write drops it.

### Language Definitions (Optional)

Multi-language projects use the `languages` array to define supported languages:

```yaml
languages:
  - code: en
    name: English
    locale: en-US
  - code: es
    name: Español
    locale: es-MX
```

**Language Fields:**

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `code` | String | ✅ Yes | Language code (non-empty, unique per project; e.g., "en", "es", "fr") |
| `name` | String | ✅ Yes | Language name (e.g., "English", "Español") |
| `locale` | String | — | IETF locale tag (e.g., "en-US", "es-MX") |

### Variant References (Optional)

Master files use `variants` to reference variant PROJECT.md files:

```yaml
variants:
  - season: 1
    language: es
    path: episodes/season-1/PROJECT_es.md
    status: published
  - season: 1
    language: fr
    path: episodes/season-1/PROJECT_fr.md
    status: in_progress
```

**Variant Fields:**

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `season` | Integer | ✅ Yes | Season number this variant covers |
| `language` | String | ✅ Yes | Language code (should match a `languages[]` entry; not checked by the validator) |
| `path` | String | ✅ Yes | Path to variant PROJECT.md file, relative to the master file's directory |
| `status` | String | — | Variant status: `published`, `in_progress`, `draft`, `obsolete`. Any other value fails to parse. |
| `introFile` | String | — | Path to the variant's intro file. Shown by `proyecto variants`; intro/outro resolution reads the variant file's own `introFile`, not this one. |
| `outroFile` | String | — | Path to the variant's outro file. Same use as `introFile`. |

### Path Template (Optional)

Single files supporting multi-language episodes use `episodePath` to template episode file paths:

```yaml
episodePath: "episodes/season-<season>/episode-<episode>.<language>.<ext>"
```

**Template Variables** (case-sensitive, in angle brackets):
- `<season>` — Season number
- `<episode>` — Episode number, written as is (there is no zero-padding)
- `<language>` — Language code (e.g., "en", "es")
- `<ext>` — File extension, without the dot (e.g., "fountain", "m4a")

An unrecognized variable is left in the path unchanged. `EpisodePathResolver.validateTemplate(_:)` lists them; `proyecto validate` doesn't check the template.

**Example Resolution:**
- Template: `"episodes/season-<season>/episode-<episode>.<language>.<ext>"`
- Season 1, Episode 3, Language "en", extension "fountain" → `"episodes/season-1/episode-3.en.fountain"`
- Season 2, Episode 15, Language "es", extension "fountain" → `"episodes/season-2/episode-15.es.fountain"`

### Generation Config (Optional)

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| `episodesDir` | String | `"episodes"` | Default directory containing episode files (overridden by `seasons[].episodesDir` if present) |
| `audioDir` | String | `"audio"` | Output directory for generated audio |
| `filePattern` | String or Array | `"*.fountain"` | Default glob pattern(s) to match episodes (overridden by `seasons[].filePattern` if present). In batch discovery, the only wildcard supported is one leading `*` (`"*.fountain"`); any other pattern must be an exact file name |
| `exportFormat` | String | `"m4a"` | Audio export format (e.g., `"m4a"`, `"mp3"`, `"wav"`) |

### Intro and Outro (Optional)

| Field | Type | Description |
|-------|------|-------------|
| `introFile` | String | Path to project-wide intro file, **project-resolved: relative to the project root** (NOT relative to `episodesDir`). Overridden by `seasons[].introFile`. |
| `outroFile` | String | Path to project-wide outro file, **project-resolved: relative to the project root** (NOT relative to `episodesDir`). Overridden by `seasons[].outroFile`. |

### Workflow Hooks (Optional)

| Field | Type | Description |
|-------|------|-------------|
| `preGenerateHook` | String | Shell command to run before generation |
| `postGenerateHook` | String | Shell command to run after generation |

### Text-to-Speech Config (Optional)

| Field | Type | Description |
|-------|------|-------------|
| `tts` | Object | TTS provider configuration |

```yaml
tts:
  providerId: apple        # Provider identifier (e.g., "apple", "elevenlabs", "voxalta")
  voiceId: com.apple.voice.compact.en-US.Aaron
  languageCode: en-US
```

**TTS Object Fields** (all optional strings, none validated):

| Field | Type | Description |
|-------|------|-------------|
| `providerId` | String | Provider identifier |
| `voiceId` | String | Provider-specific voice identifier |
| `languageCode` | String | BCP 47 language code (e.g., "en", "es-MX") |
| `voiceURI` | String | Portable `hablare://` URI for the voice |
| `model` | String | Model size or variant, for providers with several (e.g., VoxAlta `"0.6b"`, `"1.7b"`) |
| `actionLineVoice` | String | Voice URI for action lines. Omit it when unused. |

Use these names exactly. Any other key inside `tts` is ignored, and the next write drops it. That includes `provider` and `voiceLanguage`, which earlier editions of this document listed.

### Style (Optional)

| Field | Type | Description |
|-------|------|-------------|
| `style` | Object | Visual style for consuming apps. Optional free-text strings: `artStyle`, `palette`, `wardrobe` |

### Format Context (Optional, Defaulted on Write)

Added after SwiftProyecto 5.5.2; releases up to 5.5.2 keep it as an unknown key.

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| `context` | Array of `name: url` pairs | One `PROJECT.md` entry | Ordered pointers to the format specifications the project uses, one `name: url` pair per item. Every write emits this key, and puts the default `PROJECT.md` entry first when the list doesn't already have one. |

```yaml
context:
  - PROJECT.md: "https://github.com/intrusive-memory/SwiftProyecto/blob/main/Docs/PROJECT_MD_REFERENCE.md"
  - VOX: "https://github.com/intrusive-memory/vox-format"
```

### Other Top-Level Keys

Any top-level key not listed above is valid. SwiftProyecto keeps it, with its value, through a parse and write. Two uses have their own documents:

- **`agents`** — Free-text instructions for AI agents ([AGENTS_PROPERTY_SPEC.md](AGENTS_PROPERTY_SPEC.md)). There is no typed property for it yet.
- **App settings** — One section per app, read and written with `AppFrontMatterSettings` ([EXTENDING_PROJECT_MD.md](EXTENDING_PROJECT_MD.md)).

This covers the top level only. An unknown key *inside* a typed object (`seasons[]`, `languages[]`, `variants[]`, `tts`, `style`) is ignored on read and dropped on the next write.

### Key Order on Write

`ProjectMarkdownParser.write` re-emits the whole front matter in this order, whatever the order in the file, and drops YAML comments:

`type`, `title`, `author`, `created`, `updated`, `description`, `genre`, `tags`, `schemaVersion`, `projectType`, `seasons`, `languages`, `variants`, `episodePath`, `episodesDir`, `audioDir`, `filePattern`, `exportFormat`, `introFile`, `outroFile`, `preGenerateHook`, `postGenerateHook`, `tts`, `style`, `context`, then all other keys in alphabetical order.

> **Known limitation**: the writer doesn't yet emit `seasons[].filePattern`, `seasons[].introFile`, `seasons[].outroFile`, `seasons[].tts`, `variants[].introFile` or `variants[].outroFile`. They are valid and read correctly, but rewriting the file through the library loses them. `proyecto migrate` is not affected, because it edits only the `cast:` and `schemaVersion:` lines.

---

## Schema Detection & Migration

### Detection

The declared `schemaVersion` alone decides the version:

- `schemaVersion` absent, or below 4 → v3 legacy, even if the file has a `seasons` array
- `schemaVersion: 4` or later → the versioned schema in this document (a version greater than the library understands is still parsed by these rules)

Every write stamps `schemaVersion: 5`.

### From v3 (no `schemaVersion`)

```yaml
# v3 file
---
type: project
title: "Podcast Meditations"
author: Tom Stovall
created: 2025-01-25T00:00:00Z
season: 1
episodes: 365
---
```

This parses as `seasons: [{number: 1, episodes: 365}]`, and the first write replaces `season` / `episodes` with that `seasons` array.

### From v4 (the `cast:` key)

Schema 5 differs from schema 4 in one way: the `cast:` key was removed. The roster lives in `CAST.md`, whose format, parser and writer belong to [SwiftReparto](https://github.com/intrusive-memory/SwiftReparto).

```bash
proyecto migrate --dry-run   # Report what would happen, write nothing
proyecto migrate             # Move cast: into CAST.md and stamp schemaVersion: 5
```

- `proyecto migrate` needs the `reparto` binary. It rewrites PROJECT.md only after it has verified the new `CAST.md`, and it saves a `PROJECT.md.bak` first.
- Until then, a top-level `cast:` block is kept as an unknown key, and `proyecto validate` warns about it.
- A season-level `cast:` isn't migrated or kept: move it into `CAST.md` by hand before anything rewrites the file. `proyecto migrate` refuses a file that has both a top-level and a season-level `cast:`.

### Backward-Compatibility Properties

Parsed files expose backward-compatibility properties for v3.x code:

```swift
let (frontMatter, _) = try parser.parse(fileURL: projectURL)
let season = frontMatter.season  // Returns seasons.first?.number
let episodes = frontMatter.episodes  // Returns seasons.first?.episodes
```

---

## YAML Syntax Examples

### Minimal Project

```yaml
---
schemaVersion: 5
type: project
title: "My Screenplay"
author: "John Doe"
created: 2026-01-15T10:30:00Z
---
```

### Single-Season Project

```yaml
---
schemaVersion: 5
type: project
title: "Podcast Meditations"
author: Tom Stovall
created: 2025-01-25T00:00:00Z
description: A year-long journey through Marcus Aurelius wisdom
genre: Documentary
tags: [mindfulness, self-care, mental health, meditation]

seasons:
  - number: 1
    episodes: 365
    episodesDir: episodes/season-1
    filePattern: "*.fountain"

audioDir: audio
exportFormat: m4a

tts:
  providerId: apple
  languageCode: en-US
---
```

### Multi-Season Project

```yaml
---
schemaVersion: 5
type: project
title: "Complete Meditations"
author: Tom Stovall
created: 2025-01-25T00:00:00Z
description: Stoic philosophy for modern life

seasons:
  - number: 1
    title: "Year One"
    description: "Books I-IV"
    episodes: 365
    releaseDate: 2025-01-25T00:00:00Z
    episodesDir: episodes/season-1
    filePattern: "*.fountain"

  - number: 2
    title: "Year Two"
    description: "Books V-VIII"
    episodes: 365
    releaseDate: 2026-01-25T00:00:00Z
    episodesDir: episodes/season-2
    filePattern: "*.fountain"

audioDir: audio
exportFormat: m4a

tts:
  providerId: apple
  languageCode: en-US
---
```

### Master File with Variants

```yaml
---
schemaVersion: 5
type: overview
projectType: overview
title: "lingua-matra — Polyglot Podcast"
author: Tom Stovall
created: 2025-06-01T00:00:00Z
description: Daily language lessons in English, Spanish, and French

seasons:
  - number: 1
    episodes: 365
    episodesDir: episodes/season-1

languages:
  - code: en
    name: English
    locale: en-US
  - code: es
    name: Español
    locale: es-MX
  - code: fr
    name: Français
    locale: fr-FR

variants:
  - season: 1
    language: en
    path: episodes/season-1/PROJECT_en.md
    status: published
  - season: 1
    language: es
    path: episodes/season-1/PROJECT_es.md
    status: published
  - season: 1
    language: fr
    path: episodes/season-1/PROJECT_fr.md
    status: in_progress

tts:
  providerId: apple
  languageCode: en-US
---

# lingua-matra: A Polyglot Podcast

Daily lessons in multiple languages...
```

### Multi-Language Project (Single File with episodePath)

```yaml
---
schemaVersion: 5
type: project
title: "lingua-matra — Polyglot Podcast"
author: Tom Stovall
created: 2025-06-01T00:00:00Z

seasons:
  - number: 1
    episodes: 365
    episodesDir: episodes/season-1

languages:
  - code: en
    name: English
    locale: en-US
  - code: es
    name: Español
    locale: es-MX

episodePath: "episodes/season-<season>/episode-<episode>.<language>.<ext>"

tts:
  providerId: apple
  languageCode: en-US
---
```

---

## Property Resolution & Inheritance

When working with multi-season/variant projects, properties are resolved hierarchically:

### Resolution Hierarchy

1. **Variant Level** (highest priority)
   - Properties specific to a variant override season and master values
   - Example: `variant.tts` overrides season and master TTS config

2. **Season Level**
   - Season-specific properties override master defaults
   - Example: `seasons[0].episodesDir` overrides project-level `episodesDir`

3. **Master Level**
   - Project-wide defaults
   - Example: project-level `tts.providerId` applies to all seasons unless overridden

4. **Defaults** (lowest priority)
   - Built-in defaults (e.g., `episodesDir: "episodes"`)

Not every property resolves at every level:

- **Variant → season → master**: `description`, `episodesDir`, `filePattern`, `introFile`, `outroFile`, `tts`
- **Variant → master** (no season level): `genre`, `tags`, `audioDir`, `exportFormat`, `preGenerateHook`, `postGenerateHook`, `projectType`, `episodePath`, `context`, and other top-level keys
- **Always the master's**: `title`, `author`, `created`, `schemaVersion`, `seasons`, `languages`, `variants`

Each value is inherited or replaced whole: a variant's `tts` replaces the master's `tts`, and its fields are not merged. If a variant has any other top-level key of its own, it inherits none of the master's. `style` and `updated` are not inherited.

---

## Master vs. Variant File Structure

### Master FILE (type: overview)

- Located at project root: `PROJECT.md`
- **Purpose**: Index all seasons and language variants
- **Can be empty**: Master provides defaults, variants are self-contained
- **type** field: `"overview"`, with `projectType: overview`
- **Contains**: `seasons[]`, `languages[]`, `variants[]` references
- **Doesn't define** a top-level `episodesDir` (the validator warns): it belongs in `seasons[]` or in the variants

### Variant File (type: project)

- Located in content directory: `episodes/season-1/PROJECT_es.md`
- **Purpose**: Self-contained metadata for a specific season/language
- **Can be standalone**: Variant can exist without master
- **type** field: `"project"`
- **Contains**: Can reference master via `masterPath` property (not in spec yet — future enhancement)

---

## Validation Rules

`proyecto validate` applies these rules. A missing required key or a value of the wrong type is a parse error.

### Required Fields
- `type` must be `"project"` or `"overview"` (case-insensitive)
- `title` must be non-empty
- `author` must be non-empty
- `created` must be a valid ISO 8601 timestamp

### Conditional Requirements
- If `seasons[]` is present, each season must have `number` and `episodes`
- If `languages[]` is present, each language must have `code` and `name`
- If `variants[]` is present, each variant must have `season`, `language`, and `path`; a `status` must be one of the four listed values
- If `context` is present, each entry must have a non-empty name and URL, and names must be unique (case-insensitive). A URL without a scheme is a warning.

### Versioned Files (`schemaVersion: 4` or later)
- Season numbers must be positive and unique
- Each season's `episodes` must be greater than 0
- Language codes must be non-empty and unique
- With `projectType: overview`, a missing `variants` array or a top-level `episodesDir` is a warning

### Warnings Only
- A legacy top-level `cast:` block is a warning that points at `proyecto migrate`. The validator never changes the file.
- In a file without `schemaVersion`, a non-positive first season number or episode count is a warning, not an error

---

## See Also

- [EXAMPLE_PROJECT.md](EXAMPLE_PROJECT.md) — Complete working example
- [EXAMPLE_PROJECT_v4.md](EXAMPLE_PROJECT_v4.md) — Historical schema 4 examples
- [MIGRATION_GUIDE.md](MIGRATION_GUIDE.md) — Upgrading from v3.x to v4 (historical)
- [VARIANT_REFERENCE.md](VARIANT_REFERENCE.md) — Variant patterns and best practices
- [PROJECT_MD_RULES.md](PROJECT_MD_RULES.md) — Safe ways to update PROJECT.md files
