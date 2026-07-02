// Shared utilities for app source implementations.
// Consolidates common patterns used across multiple sources.

import 'package:http/http.dart';
import 'package:obtainium/custom_errors.dart';
import 'package:obtainium/providers/settings_provider.dart';
import 'package:obtainium/providers/source_provider.dart';

/// Matches [url] against [regExp] and returns the first match.
/// Throws [InvalidURLError] with [sourceName] if no match is found.
String matchStandardUrl(RegExp regExp, String url, String sourceName) {
  RegExpMatch? match = regExp.firstMatch(url);
  if (match == null) {
    throw InvalidURLError(sourceName);
  }
  return match.group(0)!;
}

/// Returns the last path segment from a URL as the app ID.
/// Used by sources where the app package name is the final path component.
String appIdFromLastPathSegment(String standardUrl) {
  return Uri.parse(standardUrl).pathSegments.last;
}

/// Validates that [res] has a 200 status code.
/// Throws [ObtainiumError] with the HTTP error details otherwise.
void ensureResponseSuccess(Response res) {
  if (res.statusCode != 200) {
    throw getObtainiumHttpError(res);
  }
}

/// Extracts author and repo name from a standard URL with the pattern:
/// `https://host/author/name[/...]`
AppNames getAppNamesFromStandardUrl(String standardUrl) {
  String temp = standardUrl.substring(standardUrl.indexOf('://') + 3);
  List<String> names = temp.substring(temp.indexOf('/') + 1).split('/');
  return AppNames(names[0], names.sublist(1).join('/'));
}

/// Retrieves a stored source credential (PAT, token, etc.) from settings.
/// Returns the credential value or null if not configured.
Future<String?> getSourceCredential(
  AppSource source,
  Map<String, dynamic> additionalSettings,
  String credentialKey,
) async {
  SettingsProvider settingsProvider = SettingsProvider();
  await settingsProvider.initializeSettings();
  var sourceConfig = await source.getSourceConfigValues(
    additionalSettings,
    settingsProvider,
  );
  String? creds = sourceConfig[credentialKey];
  return (creds != null && creds.isNotEmpty) ? creds : null;
}
