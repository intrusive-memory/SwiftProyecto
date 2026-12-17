//
//  ContextReferenceTests.swift
//  SwiftProyectoTests
//

import Foundation
import XCTest

@testable import SwiftProyecto

final class ContextReferenceTests: XCTestCase {

  var parser: ProjectMarkdownParser!
  var validator: ProjectValidator!

  override func setUp() {
    super.setUp()
    parser = ProjectMarkdownParser()
    validator = ProjectValidator()
  }

  // MARK: - Defaults & Resolution

  func testDefaultProjectMarkdownReference() {
    XCTAssertEqual(ContextReference.projectMarkdown.name, "PROJECT.md")
    XCTAssertEqual(
      ContextReference.projectMarkdown.url,
      "https://github.com/intrusive-memory/SwiftProyecto/blob/main/Docs/PROJECT_MD_REFERENCE.md"
    )
    XCTAssertEqual(ContextReference.defaultContext, [.projectMarkdown])
  }

  func testResolvedContext_WhenNil_ReturnsDefaultFirstMember() {
    let frontMatter = ProjectFrontMatter(
      title: "Test Project",
      author: "Author"
    )

    XCTAssertNil(frontMatter.context)
    XCTAssertEqual(frontMatter.resolvedContext, [.projectMarkdown])
  }

  func testResolvedContext_WhenEmpty_ReturnsDefaultFirstMember() {
    let frontMatter = ProjectFrontMatter(
      title: "Test Project",
      author: "Author",
      context: []
    )

    XCTAssertEqual(frontMatter.resolvedContext, [.projectMarkdown])
  }

  func testResolvedContext_PrependsProjectMarkdownWhenAbsent() {
    let vox = ContextReference(name: "VOX", url: "https://github.com/intrusive-memory/vox-format")
    let glosa = ContextReference(name: "GLOSA", url: "https://github.com/intrusive-memory/glosa-av")
    let frontMatter = ProjectFrontMatter(
      title: "Test Project",
      author: "Author",
      context: [vox, glosa]
    )

    XCTAssertEqual(frontMatter.resolvedContext, [.projectMarkdown, vox, glosa])
  }

  func testResolvedContext_DoesNotDuplicateWhenProjectMarkdownPresent() {
    let vox = ContextReference(name: "VOX", url: "https://github.com/intrusive-memory/vox-format")
    let frontMatter = ProjectFrontMatter(
      title: "Test Project",
      author: "Author",
      context: [.projectMarkdown, vox]
    )

    XCTAssertEqual(frontMatter.resolvedContext, [.projectMarkdown, vox])
  }

  func testResolvedContext_MatchesProjectMarkdownCaseInsensitively() {
    let customProjectMd = ContextReference(
      name: "project.md",
      url: "https://github.com/intrusive-memory/SwiftProyecto"
    )
    let vox = ContextReference(name: "VOX", url: "https://github.com/intrusive-memory/vox-format")
    let frontMatter = ProjectFrontMatter(
      title: "Test Project",
      author: "Author",
      context: [customProjectMd, vox]
    )

    XCTAssertEqual(frontMatter.resolvedContext, [customProjectMd, vox])
  }

  // MARK: - YAML Parsing & Generation

  func testParse_KeyValueListFormat() throws {
    let content = """
      ---
      type: project
      schemaVersion: 5
      title: The Pinellas Coven
      author: Tom Stovall
      created: 2026-12-07T00:00:00Z
      context:
        - PROJECT.md: "https://github.com/intrusive-memory/SwiftProyecto/blob/main/Docs/PROJECT_MD_REFERENCE.md"
        - VOX: "https://github.com/intrusive-memory/vox-format"
        - GLOSA: "https://github.com/intrusive-memory/glosa-av"
      ---

      # Notes
      """

    let (frontMatter, _) = try parser.parse(content: content)

    XCTAssertEqual(
      frontMatter.context,
      [
        .projectMarkdown,
        ContextReference(name: "VOX", url: "https://github.com/intrusive-memory/vox-format"),
        ContextReference(name: "GLOSA", url: "https://github.com/intrusive-memory/glosa-av"),
      ]
    )
    XCTAssertEqual(frontMatter.resolvedContext.first, .projectMarkdown)
  }

  func testParse_ExplicitNameURLInteropFormat() throws {
    let content = """
      ---
      type: project
      schemaVersion: 5
      title: Interop Project
      author: Author
      created: 2026-12-07T00:00:00Z
      context:
        - name: VOX
          url: "https://github.com/intrusive-memory/vox-format"
      ---
      """

    let (frontMatter, _) = try parser.parse(content: content)

    XCTAssertEqual(
      frontMatter.context,
      [ContextReference(name: "VOX", url: "https://github.com/intrusive-memory/vox-format")]
    )
    XCTAssertEqual(
      frontMatter.resolvedContext,
      [
        .projectMarkdown,
        ContextReference(name: "VOX", url: "https://github.com/intrusive-memory/vox-format"),
      ]
    )
  }

  func testGenerate_EmitsDefaultProjectMarkdownFirst() throws {
    let frontMatter = ProjectFrontMatter(
      title: "Generated Project",
      author: "Author",
      context: [
        ContextReference(name: "VOX", url: "https://github.com/intrusive-memory/vox-format")
      ]
    )

    let generated = parser.generate(frontMatter: frontMatter, body: "# Body")

    XCTAssertTrue(generated.contains("context:\n"))
    XCTAssertTrue(
      generated.contains(
        "  - PROJECT.md: \"https://github.com/intrusive-memory/SwiftProyecto/blob/main/Docs/PROJECT_MD_REFERENCE.md\"\n"
      )
    )
    XCTAssertTrue(
      generated.contains("  - VOX: \"https://github.com/intrusive-memory/vox-format\"\n")
    )

    let (parsed, _) = try parser.parse(content: generated)
    XCTAssertEqual(
      parsed.context,
      [
        .projectMarkdown,
        ContextReference(name: "VOX", url: "https://github.com/intrusive-memory/vox-format"),
      ]
    )
  }

  func testGenerate_MinimalFrontMatterIncludesDefaultContext() throws {
    let frontMatter = ProjectFrontMatter(
      title: "Minimal",
      author: "Author"
    )

    let generated = parser.generate(frontMatter: frontMatter)
    let (parsed, _) = try parser.parse(content: generated)

    XCTAssertEqual(parsed.context, [.projectMarkdown])
  }

  // MARK: - JSON Codable Round-Trip

  func testJSONCodableRoundTrip() throws {
    let original = [
      ContextReference.projectMarkdown,
      ContextReference(name: "VOX", url: "https://github.com/intrusive-memory/vox-format"),
    ]

    let data = try JSONEncoder().encode(original)
    let decoded = try JSONDecoder().decode([ContextReference].self, from: data)

    XCTAssertEqual(decoded, original)
  }

  // MARK: - Validation

  func testValidate_ValidContext() {
    let frontMatter = ProjectFrontMatter(
      title: "Valid Context",
      author: "Author",
      context: [
        .projectMarkdown,
        ContextReference(name: "VOX", url: "https://github.com/intrusive-memory/vox-format"),
      ],
      schemaVersion: ProjectSchemaVersion.current
    )

    let result = validator.validate(frontMatter)

    XCTAssertTrue(result.isValid)
    XCTAssertTrue(result.warnings.isEmpty)
    XCTAssertEqual(result.metadata.contextCount, 2)
  }

  func testValidate_EmptyNameAndURLProduceErrors() {
    let frontMatter = ProjectFrontMatter(
      title: "Invalid Context",
      author: "Author",
      context: [
        ContextReference(name: "", url: "https://example.com"),
        ContextReference(name: "VOX", url: ""),
      ],
      schemaVersion: ProjectSchemaVersion.current
    )

    let result = validator.validate(frontMatter)

    XCTAssertFalse(result.isValid)
    XCTAssertTrue(result.errors.contains { $0.contains("name cannot be empty") })
    XCTAssertTrue(result.errors.contains { $0.contains("URL cannot be empty") })
  }

  func testValidate_DuplicateNamesProduceError() {
    let frontMatter = ProjectFrontMatter(
      title: "Duplicate Context",
      author: "Author",
      context: [
        ContextReference(name: "VOX", url: "https://github.com/intrusive-memory/vox-format"),
        ContextReference(name: "vox", url: "https://example.com/vox"),
      ],
      schemaVersion: ProjectSchemaVersion.current
    )

    let result = validator.validate(frontMatter)

    XCTAssertFalse(result.isValid)
    XCTAssertTrue(result.errors.contains { $0.contains("Duplicate context names") })
  }

  func testValidate_MissingURLSchemeProducesWarning() {
    let frontMatter = ProjectFrontMatter(
      title: "Relative URL Context",
      author: "Author",
      context: [
        .projectMarkdown,
        ContextReference(name: "LOCAL", url: "docs/local-spec.md"),
      ],
      schemaVersion: ProjectSchemaVersion.current
    )

    let result = validator.validate(frontMatter)

    XCTAssertTrue(result.isValid)
    XCTAssertTrue(result.warnings.contains { $0.contains("valid URL with scheme") })
  }

  // MARK: - Path Normalization & Variant Resolution

  func testNormalizingPathsPreservesContextURLs() {
    let context = [
      ContextReference.projectMarkdown,
      ContextReference(name: "VOX", url: "https://github.com/intrusive-memory/vox-format"),
    ]
    let frontMatter = ProjectFrontMatter(
      title: "Paths Test",
      author: "Author",
      episodesDir: "/tmp/project/episodes",
      context: context
    )

    let normalized = frontMatter.normalizingPaths(relativeTo: URL(fileURLWithPath: "/tmp/project"))
    XCTAssertEqual(normalized.context, context)
  }

  func testVariantResolverInheritsContextFromMaster() {
    let masterContext = [
      ContextReference.projectMarkdown,
      ContextReference(name: "VOX", url: "https://github.com/intrusive-memory/vox-format"),
    ]
    let master = ProjectFrontMatter(
      type: "overview",
      title: "Master",
      author: "Author",
      context: masterContext,
      schemaVersion: ProjectSchemaVersion.current,
      projectType: "overview"
    )
    let variant = ProjectFrontMatter(
      type: "project",
      title: "Master",
      author: "Author",
      schemaVersion: ProjectSchemaVersion.current,
      projectType: "project"
    )

    let resolved = VariantResolver.resolve(variant: variant, withMaster: master, forSeason: 1)
    XCTAssertEqual(resolved.context, masterContext)
  }
}
