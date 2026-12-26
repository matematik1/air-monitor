import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:test/test.dart';

const allowed = {'example-airline.com'};

SellerLinkProblem? problemOf(String raw) {
  try {
    SellerLink.parse(raw, sellerName: 'Example', allowedHosts: allowed);
    return null;
  } on InvalidSellerLink catch (e) {
    return e.problem;
  }
}

void main() {
  test('accepts https links on allowed host and subdomains', () {
    expect(problemOf('https://example-airline.com/book?from=KRK'), isNull);
    expect(problemOf('https://www.example-airline.com/'), isNull);
  });

  test('rejects unsafe or foreign links', () {
    expect(problemOf('http://example-airline.com/'), SellerLinkProblem.notHttps);
    expect(problemOf('javascript:alert(1)'), SellerLinkProblem.notHttps);
    expect(problemOf('https://evilexample-airline.com/'), SellerLinkProblem.hostNotAllowed);
    expect(problemOf('https://example-airline.com.evil.net/'), SellerLinkProblem.hostNotAllowed);
    expect(problemOf('https://user:pw@example-airline.com/'), SellerLinkProblem.hasUserInfo);
    expect(problemOf('https://example-airline.com:8443/'), SellerLinkProblem.nonDefaultPort);
    expect(problemOf('https://127.0.0.1/'), SellerLinkProblem.ipLiteralHost);
    expect(problemOf('https://[::1]/'), SellerLinkProblem.ipLiteralHost);
    expect(problemOf('https://example-airline.com/${'a' * 2100}'), SellerLinkProblem.tooLong);
  });
}
