---
type: reference
updated: 2026-11-23
---

<p align="center">
  <img src="SwiftProyecto.jpg" alt="SwiftProyecto" width="200" height="200">
</p>

# SwiftProyecto

<p align="center">
    <img src="https://img.shields.io/badge/Swift-6.2+-orange.svg" />
    <img src="https://img.shields.io/badge/Platform-iOS%2026.0+%20|%20macOS%2026.0+-lightgrey.svg" />
    <img src="https://img.shields.io/badge/License-MIT-blue.svg" />
    <img src="https://img.shields.io/badge/Version-5.5.2--dev-green.svg" />
</p>

**SwiftProyecto** is a Swift package providing **extensible, agentic discovery** of content projects and their components. It enables AI coding agents to understand project structure, intent, and composition in a single pass through structured metadata stored in PROJECT.md front matter.

## Purpose

This project exists to provide **extensible, agentic discovery of projects and project pieces**.

**Problem**: AI coding agents need multiple utilities and multiple passes to correctly understand and render content projects. Without structured metadata, agents must infer project intent, discover components separately, and piece together rendering requirements through trial and error.

**Solution**: SwiftProyecto stores settings, utilities, project intent, and composition information in PROJECT.md front matter. This allows AI agents to:
- Understand project structure in one pass (not multiple discovery iterations)
- Access rendering settings and generation config immediately
- Know what utilities to invoke (hooks, TTS providers, export formats)
- Comprehend project intent (genre, description, tags) without inference

By providing **structured, machine-readable metadata**, SwiftProyecto reduces cognitive load for AI agents working with content projects.

## Release Notes

### v4.1.0 (June 2026) — LLM-Based PROJECT.md Generation

**New:**
- **`proyecto generate-project` command**: Automated PROJECT.md generation from directory analysis
- **LLMBackendProtocol**: Abstract protocol for pluggable LLM backends
- **ProjectGeneratorService**: High-level service with fallback chain (SwiftBruja → Foundation Models → Claude API)
- **BackendRegistry**: Discover and query available LLM backends
- **Directory analysis**: Cast extraction, episode pattern detection, metadata inference
- **Three LLM backends**: SwiftBruja (local), Apple Foundation Models (macOS 27+), Claude API (fallback)

**Usage:**
```bash
# Dry-run preview (default)
proyecto generate-project /path/to/project

# Generate with confirmation
proyecto generate-project /path/to/project --interactive

# Force overwrite (creates .bak backup)
proyecto generate-project /path/to/project --force
```

**For Agents:**
```swift
let service = ProjectGeneratorService()
let analysis = ProjectService.analyzeForGeneration(at: projectURL)
let metadata = try await service.generate(project: analysis)
```

See **[AGENTS.md § Generating PROJECT.md with LLM Backends](AGENTS.md#-generating-projectmd-with-llm-backends-v410)** for complete documentation, examples, and API reference.

---

### v4.0.0 (April 2026) — Multi-Season & Per-Character Language Support

See [AGENTS.md](AGENTS.md) for complete changelog.

## Overview

SwiftProyecto provides AI agents and applications with comprehensive project understanding through:

- **Agentic Discovery**: Structured metadata that AI agents can consume in one pass
- **PROJECT.md Front Matter**: Machine-readable project intent, composition, and settings
  - Project metadata (title, author, genre, tags, description)
  - Generation config (episodes directory, audio output, file patterns, export format)
  - Hooks (pre/post-generation scripts for workflow automation)
  - App-specific settings (extensible via AppFrontMatterSettings protocol - **NEW in v2.6.0**)
  - All accessible via YAML front matter using UNIVERSAL library
- **File Discovery**: Recursively discover project components in folders or git repositories
- **Secure File Access**: Security-scoped bookmarks for sandboxed macOS/iOS apps
- **Hierarchical Structure**: FileNode trees for project navigation
- **SwiftData Models**: Persistent project metadata and file references
- **proyecto CLI**: LLM-powered PROJECT.md generation from directory analysis

**What SwiftProyecto Does:**
- ✅ Provides structured metadata for AI agents to understand projects
- ✅ Discovers files and builds navigable project structure
- ✅ Stores rendering settings, utilities, and intent in front matter
- ✅ Enables single-pass project comprehension (not multi-pass inference)

**What SwiftProyecto Does NOT Do:**
- ❌ Parse content files (no SwiftCompartido dependency)
- ❌ Render or generate content (provides metadata to renderers)
- ❌ Load content into memory automatically
- ❌ Manage content rendering state or caching

**Integration Pattern:**
AI agents and apps consume PROJECT.md metadata to understand project structure and intent, then use `getSecureURL(for:in:)` to access content files for parsing/rendering. See "Integration with Document Parsers" section for details.

## Documentation

- **[Docs/INTEGRATION_GUIDE.md](Docs/INTEGRATION_GUIDE.md)** — **Start here.** Complete guide for developers integrating SwiftProyecto, including how to generate PROJECT.md from a directory, read/write files, and access project metadata programmatically.

- **[Docs/PROJECT_MD_REFERENCE_v4.md](Docs/PROJECT_MD_REFERENCE_v4.md)** — Full PROJECT.md front matter specification (schema 5). [Docs/PROJECT_MD_REFERENCE.md](Docs/PROJECT_MD_REFERENCE.md) is the quick reference.

- **[AGENTS.md](AGENTS.md)** — Comprehensive API documentation for AI coding agents and developers.

- **[EXAMPLE_PROJECT.md](Docs/EXAMPLE_PROJECT.md)** — Working example of a complete PROJECT.md file.

## Architecture

SwiftProyecto provides file discovery and secure access. Apps integrate it with their own document parsers:

```
┌───────────────────────────────────────────────────────────┐
│ Produciesta (iOS/macOS App)                               │
│ - UI Views (ProjectBrowserView, DocumentLoader)           │
│ - DocumentRegistry (integration layer)                    │
│ - Calls getSecureURL() → Parses with SwiftCompartido      │
└──────┬────────────────────────────────┬───────────────────┘
       │                                │
       ▼                                ▼
┌──────────────────┐          ┌─────────────────┐
│ SwiftProyecto    │          │ SwiftCompartido │
│ (THIS)           │          │                 │
│                  │          │ - GuionDocument │
│ - File Discovery │          │ - Parsing       │
│ - ProjectModel   │          │ - AST           │
│ - FileNode       │          └─────────────────┘
│ - BookmarkMgr    │
│ - getSecureURL() │          (No direct dependency)
│   ↑              │
│   Provides URLs  │
└──────────────────┘

Flow:
1. SwiftProyecto discovers files → ProjectFileReference
2. App calls getSecureURL(for: fileRef, in: project)
3. App parses URL with SwiftCompartido
4. App stores result in DocumentRegistry
```

### FileSource Abstraction

SwiftProyecto uses a pluggable FileSource abstraction for discovering files:

```
┌─────────────────────────────────────────┐
│ ProjectService                          │
│ - discoverFiles(for: project)           │
│   ↓ delegates to                        │
│ - project.fileSource()                  │
└──────────────┬──────────────────────────┘
               │
               ▼
┌──────────────────────────────────────────┐
│ FileSource Protocol                      │
│ - discoverFiles() -> [DiscoveredFile]    │
└──────────┬───────────────┬───────────────┘
           │               │
           ▼               ▼
┌──────────────────┐  ┌─────────────────────┐
│ DirectoryFile    │  │ GitRepositoryFile   │
│ Source           │  │ Source              │
│                  │  │                     │
│ - Enumerates     │  │ - Validates .git/   │
│   local files    │  │ - Same discovery    │
│ - Excludes       │  │   as Directory      │
│   system files   │  │                     │
│ - Returns        │  │                     │
│   DiscoveredFile │  │                     │
└──────────────────┘  └─────────────────────┘
```

**Benefits**:
- Clean separation between business logic (ProjectService) and file enumeration (FileSource)
- Easy to add new source types (iCloud, remote servers, archives, etc.)
- Testable with mock FileSource implementations
- ~100 lines of code deduplication

## Model Management

SwiftProyecto uses **Apple Foundation Models** for on-device LLM inference, with model downloads via **SwiftAcervo CDN**.

### Quick Start: Automatic Download

When you run `proyecto init` for the first time, the CLI automatically downloads the Qwen2.5 7B model if not already present:

```bash
# Automatic download happens on first init
proyecto init /path/to/screenplay
# [Model] Downloading Qwen2.5 7B... 4GB (~20 minutes)
# [Model] Verifying checksums...
# [Model] ✓ Model ready for inference
# [Proyecto] Analyzing directory structure...
# [Proyecto] ✓ PROJECT.md generated
```

Subsequent runs skip the download since the model is cached locally.

### Manual Download

To manually download the model without generating PROJECT.md:

```bash
# Download Qwen2.5 7B model (runs once, cached for future use)
proyecto download

# Force re-download and verify checksums
proyecto download --force

# Check download status
# [Model] Qwen2.5 7B already downloaded and ready
```

### Model Storage & Caching

Models are managed by SwiftAcervo and cached locally:

- **Size**: Qwen2.5 7B is ~4 GB (4-bit quantized)
- **Storage**: Managed by SwiftAcervo (typically `~/Library/Group Containers/group.intrusive-memory.models/SharedModels/`)
- **Inference**: Foundation Models (zero network after download)
- **Cache**: Reused by all intrusive-memory tools

**Benefits**:
- ✅ Single download for all Foundation Models tools
- ✅ Offline operation after first download
- ✅ Automatic cache reuse (no duplication)
- ✅ SHA-256 verification for integrity

### System Requirements for Model Inference

Before running `proyecto init` or `proyecto download`, ensure your system meets these requirements:

| Requirement | Minimum | Recommended |
|-------------|---------|------------|
| **RAM** | 8 GB | 16 GB |
| **Disk Space** | 5 GB free | 6 GB free |
| **Download Time** | ~20 minutes | ~15 minutes (fast connection) |
| **Architecture** | Apple Silicon (M1+) | M2, M3, M4 |
| **macOS/iOS Version** | 26.0+ | 26.1+ |

**Why these requirements:**
- **8 GB RAM**: Qwen2.5 7B requires ~5-6 GB in memory during inference
- **5 GB Disk**: Model (4 GB) + overhead and cache
- **20 minutes**: Typical download time for 4 GB on standard broadband (~3-4 Mbps)
- **Apple Silicon**: Foundation Models framework supports ARM64 only

### Model Validation & Integrity

SwiftAcervo validates model integrity with SHA-256 checksums:

```swift
// Model descriptor with integrity metadata
let descriptor = ComponentDescriptor(
    id: "qwen2.5-7b-instruct-4bit",
    displayName: "Qwen2.5 7B Instruct (4-bit)",
    repoId: "mlx-community/Qwen2.5-7B-Instruct-4bit",
    minimumMemoryBytes: 4_000_000_000,
    metadata: [
        "quantization": "4-bit",
        "context_length": "131072",
        "architecture": "Qwen2.5",
    ]
)
```

The `proyecto download` command verifies all file checksums after download:
- ✅ No corrupted files (SHA-256 match)
- ✅ Complete download (all files present)
- ✅ Model authenticity (verified from CDN)

If validation fails, the download is retried automatically.

### Foundation Models Integration

SwiftProyecto uses **Apple's Foundation Models framework** for inference:

```swift
import FoundationModels

// After model is downloaded via SwiftAcervo
let session = try await LanguageModelSession(model: LanguageModel)

// Zero-network inference
let response = try await session.complete(
    prompt: "Generate PROJECT.md metadata...",
    with: requestParameters
)
```

**For more information**:
- [Apple Foundation Models documentation](https://developer.apple.com/documentation/FoundationModels)
- [SwiftAcervo](https://github.com/intrusive-memory/SwiftAcervo) for model CDN management
- Integration pattern: SwiftProyecto → FoundationModels → SwiftAcervo CDN

## Features

### v5.5.2: Quoted Front-Matter Values Decode

ProjectBrowser decodes YAML quoted-scalar escapes in PROJECT.md front matter, so a double-quoted title or description no longer shows its backslashes in the sidebar.

### v5.5.0: Selectable Folders

`ProjectWindow` takes optional `selectableFolder` and `folderHandler` parameters. A folder the predicate names selects on tap and shows the handler's detail view; the disclosure arrow still expands it.

### v5.4.1: Sidebar Buttons Fit Narrow Windows

On macOS, the sidebar button row falls back to icon-only buttons when the titles don't fit. Tooltips and VoiceOver labels keep the full titles.

### v5.4.0: Row Accessories

`ProjectWindow` takes an optional `rowAccessory`, a view for the trailing edge of a file or bundle row in the sidebar, such as a progress indicator.

### 🔥 v5.0.0: Cast Moves to CAST.md

- **Schema v5**: PROJECT.md no longer declares a `cast:` key; every write stamps `schemaVersion: 5`
- **Cast surface removed**: `CastMember`, `ProjectFrontMatter.cast`, cast discovery/merge APIs, and `proyecto roles` are gone — cast lives in [SwiftReparto](https://github.com/intrusive-memory/SwiftReparto)'s `CAST.md`
- **`proyecto migrate`**: moves a legacy `cast:` block into `CAST.md` via `reparto import`, rewriting PROJECT.md only after the transfer is verified (with a `PROJECT.md.bak` backup)
- **Nothing lost**: v3/v4 files still parse; an un-migrated `cast:` block is preserved verbatim and `proyecto validate` warns about it

**Migration**: See [UPGRADING.md](UPGRADING.md) § "Upgrading from SwiftProyecto 4.x to 5.0.0".

### ✨ v4.0.0: Multi-Season & Per-Character Language Support (June 2026)

- **Multi-Season Schema**: `seasons[]` array replaces single `season` field
- **Per-Character Language**: Optional `language` field on each CastMember for language-specific voice selection
- **Property Hierarchy**: Four-level resolution (variant > season > master > default)
- **Backward Compatible**: v3.x PROJECT.md files continue to work without modification
- **CLI Enhancements**: `proyecto generate --season N` for per-season output
- **Foundation Models Ready**: Language-aware generation via per-character language field

**Migration**: See [UPGRADING.md](UPGRADING.md) for complete migration guide. Existing v3.x projects work unchanged.

### ✨ v3.6.0: Foundation Models Integration (June 2026)

- **Foundation Models Framework**: Replaced SwiftBruja with Apple's native LLM framework
- **Zero-Network Inference**: All LLM operations happen locally after model download
- **Qwen2.5 7B Model**: Better instruction following, 128K context, ~4GB download
- **Simplified Build**: No Metal shader compilation needed, standard Swift build process
- **SwiftAcervo 0.16.0**: Updated for component management and model distribution
- **Reduced Dependencies**: Removed MLX and SwiftBruja dependencies
- **Per-Language Voice Prompts**: Enhanced voice selection with language-specific guidance

### ✨ v3.3.0: proyecto validate Command (April 2026)

- **proyecto validate**: New CLI command to validate PROJECT.md files
  - Validates frontmatter syntax and structure
  - Supports directory or direct file path arguments
  - `--verbose` flag to show parsed metadata
  - Returns exit code 0 for valid files, 1 for errors
- **9 comprehensive integration tests** for validation command
- **Synchronized CLI version** with library version (both 3.3.0)
- **Better error messages** for invalid PROJECT.md files

### ✨ v3.2.0: Action Line Voice Support (March 2026)

- **TTSConfig.actionLineVoice**: Optional field for separate voice selection for action lines/stage directions
- **Enables creative audio**: Use different voices for dialogue vs action/parentheticals
- **Backward compatible**: Optional field defaults to nil when absent
- **Produciesta integration**: Powers action line voice feature in Produciesta audio generation

### 🔥 v3.0.0: Voice Format Migration (February 2026)

**BREAKING CHANGE**: Voice representation migrated from URL-style strings to key/value pairs.

- **Old format**: `voices: ["apple://com.apple.voice.premium.en-US.Aaron?lang=en"]`
- **New format**: `voices: { apple: "com.apple.voice.premium.en-US.Aaron" }`
- **Benefits**: Simpler API, faster lookups, better type safety
- **Migration**: See "Migration from v2.x to v3.0" section below

### ✨ v2.6.0: App-Specific Settings Extension System (February 2026)

- **AppFrontMatterSettings Protocol**: Type-safe extension mechanism for app-specific PROJECT.md settings
- **Namespaced Settings**: Apps define their own settings sections without modifying SwiftProyecto
- **Complete Documentation**: See [Docs/EXTENDING_PROJECT_MD.md](Docs/EXTENDING_PROJECT_MD.md) for full guide
- **Backward Compatible**: Existing PROJECT.md files work without app-specific sections
- **Multi-App Support**: Multiple apps can store settings in the same PROJECT.md file

### ✅ v2.0: File Discovery Focus

- **FileSource Abstraction**: Pluggable file discovery via `DirectoryFileSource` and `GitRepositoryFileSource`
- **File Discovery**: Recursively discover all files in project directories or git repos
- **PROJECT.md Parser**: Lazy-loaded YAML front matter parser using UNIVERSAL library
  - Parse from file URL or string content
  - Generate PROJECT.md with type-safe `ProjectFrontMatter` struct
  - Stateless utility for easy testing and integration
  - Spec-compliant YAML parsing (handles complex arrays, quoted strings, ISO8601 dates)
- **Security-Scoped Bookmarks**: Per-project AND per-file bookmark support for sandboxed apps
- **FileNode Tree**: Hierarchical file tree with sorted children (directories first)
- **SwiftData Models**: `ProjectModel` and `ProjectFileReference` with cascade delete
- **Git Repository Support**: Automatic `.git` directory exclusion and validation
- **Bookmark Refresh**: Automatic stale bookmark detection and recreation

### 🔄 v2.0 Breaking Changes

- **Removed SwiftCompartido dependency** - No more screenplay parsing in this library
- **Removed document loading** - `loadFile()`, `unloadFile()`, `reimportFile()` methods removed
- **Removed loading state** - No `FileLoadingState` enum, `loadingState` property, or `loadedDocument`
- **New API**: Use `getSecureURL(for:in:)` to get file URLs for parsing in your app
- **Simplified models**: `ProjectFileReference` now only stores metadata, not loaded documents

See "Migration from v1.x" section below for upgrade guide.

## Installation

### Swift Package Manager

Add SwiftProyecto to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/intrusive-memory/SwiftProyecto.git", from: "5.5.2")
]
```

Or add it in Xcode:
1. File > Add Package Dependencies
2. Enter: `https://github.com/intrusive-memory/SwiftProyecto.git`
3. Select version: `5.5.2` or later

**Note**: Version 5.0.0 has breaking changes (cast moved to CAST.md — see [UPGRADING.md](UPGRADING.md)). Version 3.0.0 changed the voice format. If you're upgrading from an earlier major, see the migration sections below.

## Usage

### Project Structure

SwiftProyecto expects projects to follow this structure:

```
my-series-project/              ← Project root
├── PROJECT.md                  ← Manifest with YAML front matter
├── .cache/                     ← SwiftData container (auto-created)
│   ├── default.store
│   ├── default.store-shm
│   └── default.store-wal
├── episode-01.fountain         ← Screenplay files
├── episode-02.fdx
└── season-02/                  ← Nested folders supported
    ├── episode-01.fountain
    └── episode-02.fountain
```

### PROJECT.md Format

PROJECT.md uses YAML front matter delimited by `---` to store project metadata.

**NEW in v2.6.0**: Apps can extend PROJECT.md with their own settings via the `AppFrontMatterSettings` protocol. See [Docs/EXTENDING_PROJECT_MD.md](Docs/EXTENDING_PROJECT_MD.md) for details.

```markdown
---
type: project
title: My Series
author: Jane Showrunner
created: 2025-11-17T10:30:00Z
description: A multi-episode series
season: 1
episodes: 12
genre: Science Fiction
tags: [sci-fi, drama]
---

# Project Notes

Additional notes and production information go here...
```

**Required Fields**:
- `type`: Must be "project"
- `title`: Project title
- `author`: Project author
- `created`: ISO8601 date (e.g., `2025-11-17T10:30:00Z`)

**Optional Fields**:
- `description`: Project description
- `season`: Season number (integer)
- `episodes`: Episode count (integer)
- `genre`: Genre string
- `tags`: Array of tag strings
- `episodesDir`: Relative path to episode files (default: "episodes")
- `audioDir`: Relative path for audio output (default: "audio")
- `filePattern`: File discovery patterns (glob patterns or explicit files)
- `exportFormat`: Audio export format (default: "m4a")
- `context`: Ordered list of `name: url` format specification pointers (default first member: `PROJECT.md` reference; e.g., `VOX`, `GLOSA`)
- `schemaVersion`: PROJECT.md schema version (stamped automatically on write; `5` is current)

### Cast Lives in CAST.md (SwiftReparto)

Since schema v5 (SwiftProyecto 5.0.0), PROJECT.md has **no `cast:` key**. A production's cast — character-to-voice mappings, voice prompts, and everything else about the roster — lives in `CAST.md`, owned by [SwiftReparto](https://github.com/intrusive-memory/SwiftReparto) (library + `reparto` CLI, `brew install intrusive-memory/tap/reparto`). Read and write the roster through SwiftReparto's `CastMember` and parser; SwiftReparto is `CAST.md`'s only writer.

A legacy `cast:` block in an older PROJECT.md still parses (into the unknown-key store) and round-trips verbatim — nothing is lost. Move it into `CAST.md` with:

```bash
proyecto migrate /path/to/project    # verifies the transfer via reparto, then rewrites PROJECT.md
```

See [UPGRADING.md](UPGRADING.md) for the full 4.x → 5.0.0 migration guide.

### Basic Usage

#### Opening a Project

```swift
import SwiftProyecto

// Create ProjectService instance
let service = ProjectService(modelContext: context)

// Open existing project folder
let projectURL = URL(fileURLWithPath: "/path/to/my-series-project")
let project = try await service.openProject(at: projectURL)

// Project metadata from PROJECT.md
print(project.title) // "My Series"
print(project.author) // "Jane Showrunner"
print(project.totalFileCount) // Number of discovered files
```

#### Working with Files

```swift
// Discover files (automatically syncs on open)
// Files are discovered and metadata is stored

for fileRef in project.fileReferences {
    print(fileRef.filename) // "episode-01.fountain"
    print(fileRef.relativePath) // "season-01/episode-01.fountain"
    print(fileRef.fileExtension) // "fountain"
}

// Get secure URL for a specific file
let fileRef = project.fileReferences.first!
let fileURL = try service.getSecureURL(for: fileRef, in: project)

// Now parse the file with your own parser (e.g., SwiftCompartido)
// This example assumes you have SwiftCompartido imported
// let parser = FountainParser()
// let screenplay = try await parser.parse(fileURL: fileURL)
// print(screenplay.elements.count)

// Access is automatically stopped when fileURL goes out of scope
```

#### File Tree Display

```swift
// Get hierarchical tree structure
let tree = project.fileTree()

// Display in UI
func displayTree(_ node: FileNode, indent: Int = 0) {
    let prefix = String(repeating: "  ", count: indent)

    if node.isDirectory {
        print("\(prefix)📁 \(node.name)/")
        for child in node.sortedChildren {
            displayTree(child, indent: indent + 1)
        }
    } else {
        print("\(prefix)📄 \(node.name)")
    }
}

displayTree(tree)
// Output:
// 📄 README.md
// 📁 Season 1/
//   📄 Episode 1.fountain
//   📄 Episode 2.fountain
```

#### Parsing PROJECT.md (Lazy Loading)

SwiftProyecto uses **lazy loading** for PROJECT.md parsing. The file is automatically parsed during `openProject()`, but you can also parse it manually:

```swift
import SwiftProyecto

// Automatic parsing (happens during openProject)
let project = try await service.openProject(at: folderURL)
print(project.title)    // Metadata from PROJECT.md
print(project.author)   // Already parsed
print(project.season)   // Optional field

// Manual parsing (if you need to re-read or parse standalone)
let parser = ProjectMarkdownParser()
let projectMdURL = folderURL.appendingPathComponent("PROJECT.md")

// Parse from file URL
let (frontMatter, body) = try parser.parse(fileURL: projectMdURL)
print(frontMatter.title)       // "My Series"
print(frontMatter.author)      // "Jane Showrunner"
print(frontMatter.season)      // Optional(1)
print(frontMatter.episodes)    // Optional(12)
print(frontMatter.tags)        // Optional(["sci-fi", "drama"])
print(body)                    // "# Project Notes\n..."

// Parse from string content
let content = """
---
type: project
title: My Series
author: Jane Doe
created: 2025-11-17T10:30:00Z
---

# Notes
"""
let (fm, bodyText) = try parser.parse(content: content)

// Generate PROJECT.md content
let newFrontMatter = ProjectFrontMatter(
    title: "New Project",
    author: "John Writer",
    created: Date(),
    season: 2,
    episodes: 10,
    genre: "Drama",
    tags: ["drama", "mystery"]
)
let markdown = parser.generate(frontMatter: newFrontMatter, body: "# Production Notes")
// Write to file or display in UI
```

**Parser Features**:
- **Lazy Loading**: Parse only when needed (not automatically on every file access)
- **Stateless**: ProjectMarkdownParser has no internal state, just pure functions
- **Type-Safe**: Returns strongly-typed `ProjectFrontMatter` struct
- **Error Handling**: Throws descriptive errors for invalid YAML or missing fields
- **Two-Way**: Parse existing PROJECT.md OR generate new ones
- **UNIVERSAL Library**: Uses spec-compliant YAML parser (handles complex arrays, quoted strings, colons in values)

### Integration with Document Parsers

SwiftProyecto v2.0 focuses on **file discovery and PROJECT.md parsing**, not screenplay document parsing. To integrate with a screenplay parser like SwiftCompartido, create an integration layer in your app:

```swift
import SwiftData
import SwiftProyecto
// import SwiftCompartido // Your parser

@Model
final class DocumentRegistry {
    var id: UUID = UUID()
    var projectID: UUID?
    var fileReferenceID: UUID?
    var fileURL: URL
    var lastOpenedDate: Date?

    @Relationship(deleteRule: .cascade)
    var document: GuionDocumentModel? // Your parsed document type
}

// Document loader component
struct DocumentLoader<Content: View>: View {
    let fileReference: ProjectFileReference
    let project: ProjectModel
    let content: (GuionDocumentModel) -> Content

    @State private var loadedDocument: GuionDocumentModel?
    @State private var error: Error?

    var body: some View {
        Group {
            if let doc = loadedDocument {
                content(doc)
            } else if let error = error {
                ErrorView(error: error)
            } else {
                ProgressView()
            }
        }
        .task {
            await loadDocument()
        }
    }

    private func loadDocument() async {
        do {
            // 1. Get secure URL from SwiftProyecto
            let fileURL = try projectService.getSecureURL(
                for: fileReference,
                in: project
            )

            // 2. Parse with your parser (e.g., SwiftCompartido)
            let parser = FountainParser()
            let document = try await parser.parse(fileURL: fileURL)

            // 3. Store in DocumentRegistry for caching
            let registry = DocumentRegistry()
            registry.projectID = project.id
            registry.fileReferenceID = fileReference.id
            registry.fileURL = fileURL
            registry.document = document
            registry.lastOpenedDate = Date()

            modelContext.insert(registry)
            try modelContext.save()

            loadedDocument = document
        } catch {
            self.error = error
        }
    }
}
```

See `.claude/PHASE2_IMPLEMENTATION.md` in the Produciesta repository for a complete integration example.

### Extending PROJECT.md with App-Specific Settings (v2.6.0+)

**NEW**: Apps can extend PROJECT.md frontmatter with their own namespaced, type-safe settings using the `AppFrontMatterSettings` protocol.

```swift
// 1. Define your settings
struct MyAppSettings: AppFrontMatterSettings {
    static let sectionKey = "myapp"
    var theme: String?
    var autoSave: Bool?
    var exportFormat: String?
}

// 2. Read settings from PROJECT.md
let parser = ProjectMarkdownParser()
let (frontMatter, body) = try parser.parse(fileURL: projectURL)
let settings = try frontMatter.settings(for: MyAppSettings.self)

print(settings.theme)  // Optional("dark")

// 3. Write settings to PROJECT.md
var frontMatter = ProjectFrontMatter(title: "My Project", author: "Jane Doe")
try frontMatter.setSettings(MyAppSettings(theme: "dark", autoSave: true))

let markdown = parser.generate(frontMatter: frontMatter, body: "# Notes")
// Produces PROJECT.md with myapp section
```

**Benefits**:
- ✅ Type-safe with full Codable support
- ✅ No coupling between SwiftProyecto and your app
- ✅ Multiple apps can store settings in same PROJECT.md
- ✅ Backward compatible with existing files

**Complete Guide**: See [**Docs/EXTENDING_PROJECT_MD.md**](Docs/EXTENDING_PROJECT_MD.md) for:
- Step-by-step implementation
- Complete examples (podcast app, screenplay tools)
- Best practices and common patterns
- UserDefaults sync, migration strategies
- Troubleshooting

### PROJECT.md Processing & Command Arguments

SwiftProyecto provides a complete pipeline for processing PROJECT.md metadata and generating per-file command arguments for audio generation:

```mermaid
classDiagram
    class ProjectMarkdownParser {
        +parse(fileURL: URL) (ProjectFrontMatter, String)
        +parse(content: String) (ProjectFrontMatter, String)
        +generate(frontMatter: ProjectFrontMatter, body: String) String
    }

    class ProjectFrontMatter {
        +title: String
        +author: String
        +created: Date
        +season: Int?
        +episodes: Int?
        +genre: String?
        +tags: [String]?
        +episodesDir: String?
        +audioDir: String?
        +filePattern: FilePattern?
        +exportFormat: String?
        +preGenerateHook: String?
        +postGenerateHook: String?
        +resolvedEpisodesDir: String
        +resolvedAudioDir: String
        +resolvedFilePatterns: [String]
        +resolvedExportFormat: String
    }

    class ParseBatchArguments {
        +projectPath: String
        +output: String?
        +episode: String?
        +format: String
        +skipExisting: Bool
        +resumeFrom: Int?
        +regenerate: Bool
        +skipHooks: Bool
        +useCastList: Bool
        +castListPath: String?
        +dryRun: Bool
        +failFast: Bool
        +verbose: Bool
        +quiet: Bool
        +jsonOutput: Bool
        +validate() void
    }

    class ParseBatchConfig {
        +title: String
        +author: String
        +projectURL: URL
        +episodesDir: String
        +audioDir: String
        +filePatterns: [String]
        +discoveredFiles: [URL]
        +exportFormat: String
        +preGenerateHook: String?
        +postGenerateHook: String?
        +skipExisting: Bool
        +resumeFrom: Int?
        +regenerate: Bool
        +skipHooks: Bool
        +useCastList: Bool
        +castListPath: String?
        +dryRun: Bool
        +verbose: Bool
        +quiet: Bool
        +makeIterator() ParseFileIterator
        +from(projectPath: String, args: ParseBatchArguments?) ParseBatchConfig$
    }

    class ProjectModel {
        +parseBatchConfig(with: ParseBatchArguments?) ParseBatchConfig
    }

    class ParseFileIterator {
        -batchConfig: ParseBatchConfig
        -currentIndex: Int
        -filesToProcess: [URL]
        +next() ParseCommandArguments?
        +collect() [ParseCommandArguments]
        +totalCount: Int
        +currentFileIndex: Int
    }

    class ParseCommandArguments {
        +episodeFileURL: URL
        +outputURL: URL
        +exportFormat: String
        +castListURL: URL?
        +useCastList: Bool
        +verbose: Bool
        +quiet: Bool
        +dryRun: Bool
        +validate() void
        +expectedOutputFilename: String
        +outputExists: Bool
    }

    %% Parsing relationships
    ProjectMarkdownParser --> ProjectFrontMatter : parse() returns
    ProjectMarkdownParser --> ProjectFrontMatter : generate() consumes

    %% Configuration relationships
    ParseBatchArguments --> ParseBatchConfig : from() merges into
    ProjectFrontMatter --> ParseBatchConfig : from() merges into
    ProjectModel --> ParseBatchConfig : parseBatchConfig() creates

    %% Internal usage
    ParseBatchConfig ..> ProjectMarkdownParser : from() uses parse()
    ParseBatchConfig ..> ProjectFrontMatter : from() reads via parser

    %% Iterator relationships
    ParseBatchConfig --> ParseFileIterator : makeIterator() creates
    ParseFileIterator --> ParseCommandArguments : next() yields
    ParseFileIterator ..> ParseBatchConfig : reads config

    note for ParseBatchConfig "Static factory method:\nfrom(projectPath:args:)\n1. Parses PROJECT.md via ProjectMarkdownParser\n2. Merges ProjectFrontMatter + ParseBatchArguments\n3. Discovers files matching filePatterns\n4. Returns configured ParseBatchConfig"

    note for ParseFileIterator "Iterator applies filters:\n- resumeFrom (skip first N files)\n- skipExisting (skip if output exists)\n- regenerate (ignore skipExisting)\nYields one ParseCommandArguments per file"

    note for ParseCommandArguments "Single-file generation args\nConsumed by 'generate' command\nContains all info for one audio file"
```

**Flow**:
1. **CLI** reads `ParseBatchArguments` from command-line flags
2. **ParseBatchConfig.from(projectPath:args:)** creates batch configuration:
   - Calls `ProjectMarkdownParser.parse(fileURL:)` to read PROJECT.md
   - Returns `ProjectFrontMatter` with metadata
   - Merges front matter defaults with CLI overrides (output dir, format, etc.)
   - Discovers episode files matching `filePattern` glob patterns
3. **ParseBatchConfig.makeIterator()** creates `ParseFileIterator`
4. **ParseFileIterator.next()** yields `ParseCommandArguments` for each file:
   - Applies `resumeFrom` filter (skip first N files)
   - Applies `skipExisting` filter (skip if output exists, unless `regenerate`)
   - Constructs output URL, resolves cast list, inherits flags
5. **Generate command** receives single `ParseCommandArguments` for audio generation

**Alternative**: Use `ProjectModel.parseBatchConfig(with:)` extension method to create config from an existing SwiftData project instance.

## proyecto CLI

SwiftProyecto includes a command-line tool (`proyecto`) that uses local LLM inference to analyze directories and generate PROJECT.md files with appropriate metadata.

### Installation

#### Homebrew (Recommended)

```bash
# Add the tap
brew tap intrusive-memory/tap

# Install proyecto
brew install proyecto

# Verify installation
proyecto --version
```

#### Build from Source

```bash
# Clone the repository
git clone https://github.com/intrusive-memory/SwiftProyecto.git
cd SwiftProyecto

# Build and install to ./bin (Debug)
make install

# Or for release build
make release

# Run from local build
./bin/proyecto --version
```

**Requirements for building from source:**
- macOS 26.0+ (Apple Silicon only)
- Xcode 16.0+
- Swift 6.2+

### Commands

#### `proyecto init` (default)

Analyzes a directory and generates PROJECT.md using local LLM inference.

```bash
# Analyze current directory
proyecto init

# Analyze specific directory
proyecto init /path/to/podcast

# Override author field
proyecto init --author "Jane Doe"

# Update existing PROJECT.md (preserves created date, body, hooks)
proyecto init --update

# Force overwrite existing PROJECT.md
proyecto init --force
```

**Options:**
- `directory` (argument): Directory to analyze (default: current directory)
- `--author`: Override the author field
- `--update`: Update existing PROJECT.md, preserving created date, body content, and hooks
- `--force`: Completely overwrite existing PROJECT.md
- `--quiet, -q`: Suppress progress output

**Model**: Uses Qwen2.5 7B Instruct (canonical model defined in `ModelManager.swift`). To use a different model, update the `LanguageModel` constant and rebuild.

**Behavior with existing PROJECT.md:**
- Default: Error if PROJECT.md exists (prevents accidental overwrites)
- `--force`: Completely replace existing PROJECT.md
- `--update`: Preserve created date, body content, and hooks; update other fields

#### `proyecto download`

Downloads the canonical Qwen2.5 7B model from SwiftAcervo CDN.

```bash
# Download the model (runs once, cached locally)
proyecto download

# Force re-download and verify checksums
proyecto download --force

# Quiet mode (suppress progress)
proyecto download --quiet
```

#### `proyecto migrate`

Moves a legacy `cast:` block out of PROJECT.md into `CAST.md` (via `reparto import`) and rewrites PROJECT.md without it, stamped `schemaVersion: 5`. Requires the `reparto` binary (`brew install intrusive-memory/tap/reparto`).

```bash
# Migrate PROJECT.md in current directory
proyecto migrate

# Migrate a specific project
proyecto migrate /path/to/project

# Report what would happen, write nothing
proyecto migrate --dry-run

# Let reparto overwrite an existing CAST.md
proyecto migrate --force
```

PROJECT.md is only rewritten after the transfer is verified (import succeeds, the produced `CAST.md` validates, every character survived), with a `PROJECT.md.bak` backup; any failure or refusal leaves it byte-for-byte untouched. See [UPGRADING.md](UPGRADING.md) for details.

### LLM Analysis

The `init` command analyzes:
- Folder name and structure
- README.md content (if present)
- File patterns (*.fountain, *.mp3, etc.)

And generates PROJECT.md frontmatter with:
- title, author, description, genre, tags
- episodesDir, audioDir, filePattern, exportFormat

## Development

### Requirements

- **macOS 26.0+** or **iOS 26.0+**
- **Apple Silicon only** (M1/M2/M3/M4) - NO Intel support
- **Swift 6.2+**
- Xcode 16.0+

### Building

```bash
# Always build through the Makefile
make install        # Debug build
make release        # Release build
```

### Testing

```bash
make test
```

**Status**: All tests passing. Test suite includes:
- FileSource abstraction tests (DirectoryFileSource, GitRepositoryFileSource)
- ProjectMarkdownParser tests with UNIVERSAL library
- ProjectService tests for async file discovery
- BookmarkManager tests for security-scoped access
- ProjectModel and ProjectFileReference tests
- IterativeProjectGenerator tests with Foundation Models

## Migration from v2.x to v3.0

> **Historical (superseded by v5.0.0)**: this section describes the v3.0 voice-format change to `CastMember` and the `cast:` block, both of which were removed from SwiftProyecto in 5.0.0 (schema v5). Cast now lives in `CAST.md`, owned by [SwiftReparto](https://github.com/intrusive-memory/SwiftReparto) — see [UPGRADING.md](UPGRADING.md). It is kept for users upgrading old files through the version chain.

SwiftProyecto v3.0 changes how voices are represented in `CastMember` and PROJECT.md files.

### What Changed

**Voice Format**: Array of URL-style strings → Dictionary of key/value pairs

| v2.x Format | v3.0 Format |
|-------------|-------------|
| `voices: ["apple://voice.id?lang=en"]` | `voices: { apple: "voice.id" }` |

### Migration Steps

1. **Update PROJECT.md files**:
   ```yaml
   # OLD (v2.x)
   cast:
     - character: NARRATOR
       voices:
         - apple://com.apple.voice.premium.en-US.Aaron?lang=en
         - elevenlabs://21m00Tcm4TlvDq8ikWAM?lang=en

   # NEW (v3.0)
   cast:
     - character: NARRATOR
       voices:
         apple: com.apple.voice.premium.en-US.Aaron
         elevenlabs: 21m00Tcm4TlvDq8ikWAM
   ```

2. **Update code using CastMember API**:
   ```swift
   // OLD (v2.x)
   let appleVoices = member.filterVoices(provider: "apple")
   let firstVoice = member.primaryVoice

   // NEW (v3.0)
   if let appleVoice = member.voice(for: "apple") {
       // Use apple voice
   }
   let allProviders = member.providers  // Array of provider names
   ```

3. **API Changes**:
   - ❌ Removed: `CastMember.primaryVoice`
   - ❌ Removed: `CastMember.filterVoices(provider:)`
   - ✅ Added: `CastMember.voice(for:)` - Get voice for specific provider
   - ✅ Added: `CastMember.providers` - Array of all provider names

### Benefits of v3.0

- ✅ **Simpler**: No URL parsing required
- ✅ **Faster**: Direct dictionary lookup vs. array filtering
- ✅ **Type-safe**: Provider names as keys, voice IDs as values
- ✅ **More maintainable**: Clear separation of provider and voice ID

## Migration from v1.x to v2.0

SwiftProyecto v2.0 introduces breaking changes focused on simplifying the library to **file discovery only**.

### What Changed

| v1.x API | v2.0 API | Notes |
|----------|----------|-------|
| `loadFile(_:in:progress:)` | `getSecureURL(for:in:)` | Returns URL instead of loading document |
| `unloadFile(_:)` | ❌ Removed | Apps manage their own document lifecycle |
| `reimportFile(_:in:progress:)` | ❌ Removed | Apps re-parse as needed |
| `fileRef.loadingState` | ❌ Removed | No loading state tracking |
| `fileRef.loadedDocument` | ❌ Removed | No document storage |
| `fileRef.errorMessage` | ❌ Removed | Apps handle their own errors |
| `project.loadedFileCount` | ❌ Removed | Apps track loaded documents |
| `project.allFilesLoaded` | ❌ Removed | Apps track loaded documents |
| `FileLoadingState` enum | ❌ Removed | No loading state |

### Migration Steps

1. **Remove SwiftCompartido** from SwiftProyecto imports:
   ```swift
   // OLD:
   import SwiftProyecto
   // SwiftProyecto had SwiftCompartido dependency

   // NEW:
   import SwiftProyecto
   import SwiftCompartido // Import separately in your app
   ```

2. **Replace `loadFile()` calls** with `getSecureURL()`:
   ```swift
   // OLD:
   try await projectService.loadFile(fileRef, in: project)
   if let doc = fileRef.loadedDocument {
       // Use doc
   }

   // NEW:
   let fileURL = try projectService.getSecureURL(for: fileRef, in: project)
   let parser = FountainParser()
   let doc = try await parser.parse(fileURL: fileURL)
   // Store doc in your own DocumentRegistry
   ```

3. **Create DocumentRegistry** model in your app:
   ```swift
   @Model
   final class DocumentRegistry {
       var id: UUID = UUID()
       var projectID: UUID?
       var fileReferenceID: UUID?
       var fileURL: URL
       var lastOpenedDate: Date?

       @Relationship(deleteRule: .cascade)
       var document: GuionDocumentModel?
   }
   ```

4. **Update SwiftData schema** in your app:
   ```swift
   // OLD:
   let schema = Schema([
       ProjectModel.self,
       ProjectFileReference.self,
       GuionDocumentModel.self,
       GuionElementModel.self
   ])

   // NEW:
   let schema = Schema([
       ProjectModel.self,
       ProjectFileReference.self,
       DocumentRegistry.self,  // Your integration model
       GuionDocumentModel.self,
       GuionElementModel.self
   ])
   ```

5. **Remove references to removed properties**:
   ```swift
   // OLD:
   if fileRef.loadingState == .loaded {
       // ...
   }

   // NEW:
   // Check your DocumentRegistry instead
   let registry = documentRegistries.first {
       $0.fileReferenceID == fileRef.id
   }
   if let doc = registry?.document {
       // ...
   }
   ```

### Benefits of v2.0

- ✅ **Clearer separation of concerns** - File discovery vs. document parsing
- ✅ **No circular dependencies** - SwiftProyecto doesn't depend on SwiftCompartido
- ✅ **Smaller library** - ~300 fewer lines of code
- ✅ **More flexible** - Apps choose their own parsing and caching strategies
- ✅ **Better testability** - Each library has a single responsibility

## Development Workflow

This project follows a **strict branch-based workflow**. All development happens on the `development` branch, with PRs to `main` for releases.

### Quick Start for Contributors

1. **Fork and clone** the repository
2. **Switch to development branch**: `git checkout development`
3. **Make your changes** on the `development` branch
4. **Run tests**: `swift test`
5. **Create a PR** to `main` when ready
6. **Wait for CI** to pass before merging

### Detailed Workflow

See [`.claude/WORKFLOW.md`](.claude/WORKFLOW.md) for complete details on:
- Branch strategy (`development` → `main`)
- Commit message conventions (conventional commits)
- PR creation and merging process
- Tagging and release procedures
- Version numbering (semantic versioning)

### Key Rules

- ✅ **Always work on `development` branch**
- ✅ **Never commit directly to `main`**
- ✅ **All changes require PR approval from CI**
- ✅ **Never delete the `development` branch**

## Contributing

Contributions are welcome! Please see [CONTRIBUTING.md](./CONTRIBUTING.md) for guidelines on the development workflow and coding standards.

## License

SwiftProyecto is released under the MIT License. See [LICENSE](./LICENSE) for details.

## Related Projects

- [SwiftCompartido](https://github.com/intrusive-memory/SwiftCompartido) - Screenplay data structures and parsing
- [SwiftHablare](https://github.com/intrusive-memory/SwiftHablare) - Voice synthesis and TTS providers
- [Produciesta](https://github.com/intrusive-memory/Produciesta) - Screenplay management iOS/macOS app

## Status

### 🔥 v5.0.0 - Cast Moves to CAST.md

**BREAKING**: the cast surface is removed from SwiftProyecto (schema v5 has no `cast:` key). Cast lives in `CAST.md`, owned by [SwiftReparto](https://github.com/intrusive-memory/SwiftReparto); `proyecto migrate` moves a legacy block over with verify-then-strip data safety. See [CHANGELOG.md](CHANGELOG.md) and [UPGRADING.md](UPGRADING.md).

### ✨ v4.0.0 - Multi-Season & Per-Character Language (June 2026)

**Major Features**:
- ✅ Multi-season schema with `seasons[]` array
- ✅ Per-character language support for multilingual cast
- ✅ Four-level property resolution hierarchy (variant > season > master > default)
- ✅ Full backward compatibility with v3.x PROJECT.md files
- ✅ `proyecto generate --season N` for per-season output
- ✅ All tests passing

**Known Limitations**:
- `proyecto init` does not yet generate v4.0 schema (coming in v4.1)
- Language field must be added manually to CastMember (auto in v4.1)

**Migration Guide**: See [UPGRADING.md](UPGRADING.md) for complete details.

**Previous**: v3.6.0 added Foundation Models integration and per-language voice prompts.

### ✅ v3.6.0 - Foundation Models Integration (June 2026)

**Major Features**:
- ✅ Foundation Models framework for on-device LLM inference (zero network)
- ✅ Qwen2.5 7B Instruct (4-bit) model with 128K context
- ✅ Simplified build process (no Metal shaders, standard Swift tools)
- ✅ SwiftAcervo 0.16.0 for model CDN distribution and caching
- ✅ Per-language voice prompt tuning for character selection
- ✅ Iterative PROJECT.md generation with Foundation Models
- ✅ All tests passing with Foundation Models integration

**Benefits**:
- Zero-network inference after model download
- Single model download for all Foundation Models tools
- Simplified dependency management (no MLX, removed SwiftBruja)
- Better performance and accuracy with Qwen2.5 7B
- Offline operation after first download
- Standard Swift build process

**Previous**: v3.3.0 added `proyecto validate` command for PROJECT.md validation.

### ✅ v3.0.0 - Voice Format Migration

SwiftProyecto v3.0 migrated voice representation from URL-style to key/value pairs:
- **Old**: `voices: ["apple://com.apple.voice.premium.en-US.Aaron?lang=en"]`
- **New**: `voices: { apple: "com.apple.voice.premium.en-US.Aaron" }`

**Migration Guide**: See "Migration from v2.x to v3.0" section above.

### ✅ v2.0.0 - File Discovery Focus

SwiftProyecto v2.0 is a major refactoring focused on **file discovery, PROJECT.md parsing, and secure access**. Screenplay document parsing has been removed to eliminate circular dependency with SwiftCompartido.

**Current Status**:
- ✅ SwiftCompartido dependency removed
- ✅ Document loading methods removed (~300 LOC)
- ✅ FileSource abstraction implemented (DirectoryFileSource, GitRepositoryFileSource)
- ✅ PROJECT.md parser using UNIVERSAL library (spec-compliant YAML, lazy loading)
- ✅ Per-file bookmark support added
- ✅ FileNode tree structure complete
- ✅ SwiftData models complete
- ✅ All 361 tests passing with v2.0+ API

**Integration**: Apps integrate SwiftProyecto with their own screenplay parsers (e.g., SwiftCompartido) via DocumentRegistry pattern.
