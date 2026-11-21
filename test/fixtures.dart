Map<String, dynamic> predictionJson() => {
  'url': 'https://example.com/',
  'prediction': 'BENIGN',
  'phishing_probability': .12,
  'threshold': .5,
  'mode': 'url',
  'features_used': {'url': true, 'html': false, 'screenshot': false},
  'elapsed_ms': 50,
  'html_status': 'NOT_REQUESTED',
  'screenshot_status': 'NOT_REQUESTED',
  'crawl_attempts': 0,
};
Map<String, dynamic> jobJson(String status) => {
  'scan_id': '0123456789abcdef0123456789abcdef',
  'url': 'https://example.com/',
  'status': status,
  'created_at': '2026-11-06T15:00:00+00:00',
  'result': status == 'completed' ? predictionJson() : null,
  'error': status == 'failed' ? 'Crawler failed' : null,
};
