class BrandLogo {
  const BrandLogo({
    this.url,
    this.dataUri,
    this.contentType,
    this.verified = false,
  });
  final String? url;
  final String? dataUri;
  final String? contentType;
  final bool verified;
}

class BrandAnalysis {
  const BrandAnalysis({
    required this.status,
    this.brandName,
    this.organization,
    this.description,
    this.confidence,
    this.registeredDomain,
    this.isOfficialSite,
    this.domainInOfficialList,
    this.aliases = const [],
    this.officialDomains = const [],
    this.logos = const [],
    this.reasoning,
    this.sources = const [],
  });
  final String status;
  final String? brandName;
  final String? organization;
  final String? description;
  final String? confidence;
  final String? registeredDomain;
  final bool? isOfficialSite;
  final bool? domainInOfficialList;
  final List<String> aliases;
  final List<String> officialDomains;
  final List<BrandLogo> logos;
  final String? reasoning;
  final List<String> sources;
}
