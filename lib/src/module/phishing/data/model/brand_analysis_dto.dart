import '../../domain/entity/brand_analysis.dart';

class BrandAnalysisDto {
  static String? _text(Object? value, [int limit = 2000]) {
    if (value is! String || value.trim().isEmpty) return null;
    final text = value.trim();
    return text.length > limit ? text.substring(0, limit) : text;
  }

  static List<String> _strings(Object? value) => value is List
      ? value.take(20).map((e) => _text(e)).whereType<String>().toList()
      : const [];

  static String? safeLink(Object? value) {
    final text = _text(value, 2048);
    final uri = text == null ? null : Uri.tryParse(text);
    if (uri == null ||
        !['https', 'http'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return null;
    }
    return Uri(
      scheme: uri.scheme,
      host: uri.host,
      port: uri.hasPort ? uri.port : null,
      path: uri.path,
    ).toString();
  }

  static BrandAnalysis? parse(Object? value) {
    if (value is! Map) return null;
    final status = _text(value['status'], 40);
    const statuses = {
      'SUSPECTED_IMPERSONATION',
      'OFFICIAL_DOMAIN',
      'BRAND_IDENTIFIED',
      'UNKNOWN',
      'UNAVAILABLE',
    };
    final rawLogos = value['logos'];
    return BrandAnalysis(
      status: statuses.contains(status) ? status! : 'UNKNOWN',
      brandName: _text(value['brand_name'], 200),
      organization: _text(value['organization'], 300),
      description: _text(value['description']),
      confidence: _text(value['confidence'], 30),
      registeredDomain: _text(value['registered_domain'], 253),
      isOfficialSite: value['is_official_site'] is bool
          ? value['is_official_site'] as bool
          : null,
      domainInOfficialList: value['domain_in_official_list'] is bool
          ? value['domain_in_official_list'] as bool
          : null,
      aliases: _strings(value['aliases']),
      officialDomains: _strings(value['official_domains']),
      logos: rawLogos is List
          ? rawLogos
                .take(3)
                .whereType<Map>()
                .map((logo) {
                  final data = logo['data_uri'];
                  final safeData =
                      data is String &&
                      data.length <= 175000 &&
                      RegExp(
                        r'^data:image/(png|jpeg|webp|gif);base64,[A-Za-z0-9+/=]+$',
                      ).hasMatch(data);
                  return BrandLogo(
                    url: safeLink(logo['url']),
                    dataUri: safeData ? data : null,
                    contentType: _text(logo['content_type'], 40),
                    verified: logo['verified'] == true,
                  );
                })
                .where((logo) => logo.url != null || logo.dataUri != null)
                .toList()
          : const [],
      reasoning: _text(value['reasoning']),
      sources: _strings(
        value['sources'],
      ).map(safeLink).whereType<String>().toList(),
    );
  }

  static Map<String, dynamic>? toJson(BrandAnalysis? value) => value == null
      ? null
      : {
          'status': value.status,
          'brand_name': value.brandName,
          'organization': value.organization,
          'description': value.description,
          'confidence': value.confidence,
          'registered_domain': value.registeredDomain,
          'is_official_site': value.isOfficialSite,
          'domain_in_official_list': value.domainInOfficialList,
          'aliases': value.aliases,
          'official_domains': value.officialDomains,
          'logos': value.logos
              .map(
                (logo) => {
                  'url': logo.url,
                  'data_uri': logo.dataUri,
                  'content_type': logo.contentType,
                  'verified': logo.verified,
                },
              )
              .toList(),
          'reasoning': value.reasoning,
          'sources': value.sources,
        };
}
