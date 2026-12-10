// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "GithubSearchKit",
  platforms: [.iOS(.v18)],
  products: [
    .library(name: "Domain", targets: ["Domain"]),
    .library(name: "DomainImpl", targets: ["DomainImpl"]),
    .library(name: "Data", targets: ["Data"]),
    .library(name: "DesignSystem", targets: ["DesignSystem"]),
    .library(name: "SearchFeature", targets: ["SearchFeature"]),
    .library(name: "SearchResultFeature", targets: ["SearchResultFeature"]),
  ],
  targets: [
    .target(name: "Domain"),
    .target(name: "DomainImpl", dependencies: ["Domain"]),
    .target(name: "Data", dependencies: ["Domain"]),
    .target(name: "DesignSystem"),
    .target(name: "SearchFeature", dependencies: ["Domain", "DesignSystem"]),
    .target(name: "SearchResultFeature", dependencies: ["Domain", "DesignSystem"]),
    .testTarget(name: "DomainTests", dependencies: ["DomainImpl", "Domain"]),
    .testTarget(name: "DataTests", dependencies: ["Data", "Domain"]),
    .testTarget(name: "SearchFeatureTests", dependencies: ["SearchFeature"]),
    .testTarget(name: "SearchResultFeatureTests", dependencies: ["SearchResultFeature"]),
  ]
)
