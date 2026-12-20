//
//  ContextReference.swift
//  SwiftProyecto
//
//  Copyright (c) 2025 Intrusive Memory
//
//  Permission is hereby granted, free of charge, to any person obtaining a copy
//  of this software and associated documentation files (the "Software"), to
//  deal in the Software without restriction, including without limitation the
//  rights to use, copy, modify, merge, publish, distribute, sublicense, and/or
//  sell copies of the Software, and to permit persons to whom the Software is
//  furnished to do so, subject to the following conditions:
//
//  The above copyright notice and this permission notice shall be included in
//  all copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
//  FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS
//  IN THE SOFTWARE.
//

import Foundation

/// A pointer to a metadata or content format specification used by the project.
///
/// Each entry is a single `name: url` key-value pair in the `context:` list of
/// `PROJECT.md` front matter. All format metadata lives at the referenced URL
/// rather than being duplicated in `PROJECT.md`.
///
/// ## Example YAML
///
/// ```yaml
/// context:
///   - PROJECT.md: "https://github.com/intrusive-memory/SwiftProyecto/blob/main/Docs/PROJECT_MD_REFERENCE.md"
///   - VOX: "https://github.com/intrusive-memory/vox-format"
///   - GLOSA: "https://github.com/intrusive-memory/glosa-av"
/// ```
public struct ContextReference: Codable, Sendable, Equatable {
  /// Format or specification name (e.g., `"PROJECT.md"`, `"VOX"`, `"GLOSA"`).
  public let name: String

  /// URL pointing to the format's canonical reference or repository.
  public let url: String

  /// The default first context entry referencing the `PROJECT.md` specification.
  public static let projectMarkdown = ContextReference(
    name: "PROJECT.md",
    url: "https://github.com/intrusive-memory/SwiftProyecto/blob/main/Docs/PROJECT_MD_REFERENCE.md"
  )

  /// Default context list containing the `PROJECT.md` specification reference.
  public static let defaultContext: [ContextReference] = [.projectMarkdown]

  /// Create a new context reference.
  ///
  /// - Parameters:
  ///   - name: Format or specification name.
  ///   - url: URL pointing to the format specification or repository.
  public init(name: String, url: String) {
    self.name = name
    self.url = url
  }

  private struct DynamicCodingKey: CodingKey {
    var stringValue: String
    var intValue: Int?

    init?(stringValue: String) {
      self.stringValue = stringValue
      self.intValue = nil
    }

    init?(intValue: Int) {
      self.stringValue = "\(intValue)"
      self.intValue = intValue
    }
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: DynamicCodingKey.self)
    let keys = container.allKeys

    // Canonical form: single key-value pair `{ "<name>": "<url>" }`
    if keys.count == 1, let singleKey = keys.first {
      self.name = singleKey.stringValue
      self.url = try container.decode(String.self, forKey: singleKey)
      return
    }

    // Interoperability fallback: `{ "name": "...", "url": "..." }`
    if keys.count == 2,
      let nameKey = DynamicCodingKey(stringValue: "name"),
      let urlKey = DynamicCodingKey(stringValue: "url"),
      container.contains(nameKey),
      container.contains(urlKey)
    {
      self.name = try container.decode(String.self, forKey: nameKey)
      self.url = try container.decode(String.self, forKey: urlKey)
      return
    }

    throw DecodingError.dataCorrupted(
      DecodingError.Context(
        codingPath: decoder.codingPath,
        debugDescription:
          "Context entry must be a single name: url pair (e.g. `- VOX: \"https://...\"`)"
      )
    )
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: DynamicCodingKey.self)
    guard let key = DynamicCodingKey(stringValue: name) else {
      throw EncodingError.invalidValue(
        name,
        EncodingError.Context(
          codingPath: encoder.codingPath,
          debugDescription: "Cannot encode context reference with invalid key: \(name)"
        )
      )
    }
    try container.encode(url, forKey: key)
  }
}
