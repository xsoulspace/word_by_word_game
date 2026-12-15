part of 'router.dart';

/// Used by [TemplateRouteParser] to guard access to routes.
///
/// Override this class to change the route that is returned by
/// [TemplateRouteParser.parseRouteInformation] if a condition is not met, for
/// example, if the user is not signed in.
abstract class RouteGuard<T> {
  RouteGuard._();
  Future<T> redirect(T from);
}

/// Parses the URI path into a [ParsedRoute].
class TemplateRouteParser extends RouteInformationParser<ParsedRoute> {
  TemplateRouteParser({
    /// The list of allowed path templates (['/', '/users/:id'])
    required List<String> allowedPaths,

    /// The initial route
    String? initialRoute = '/',

    ///  [RouteGuard] used to redirect.
    this.guards,
  }) : initialRoute = ParsedRoute.fromPathTemplate(initialRoute ?? '/') {
    allowedPaths.forEach(_addRoute);
  }
  final List<String> _pathTemplates = [];
  List<RouteGuard<ParsedRoute>>? guards;
  final ParsedRoute initialRoute;

  void _addRoute(String pathTemplate) {
    _pathTemplates.add(pathTemplate);
  }

  @override
  Future<ParsedRoute> parseRouteInformation(
    RouteInformation routeInformation,
  ) async => _parse(routeInformation);

  ParsedRoute? _handleMatch({
    required String pathTemplate,
    required String path,
    required Map<String, String> queryParams,
  }) {
    final parameters = <String>[];
    final pathRegExp = pathToRegExp(pathTemplate, parameters: parameters);
    if (pathRegExp.hasMatch(path)) {
      final match = pathRegExp.matchAsPrefix(path);
      if (match == null) return null;
      final paramsJson = extract(parameters, match);
      return ParsedRoute(
        path: path,
        pathTemplate: pathTemplate,
        parameters: paramsJson,
        queryParameters: queryParams,
      );
    }
    return null;
  }

  Future<ParsedRoute> _parse(RouteInformation routeInformation) async {
    final path = routeInformation.uri.path;
    final queryParams = Uri.parse(path).queryParameters;
    ParsedRoute? parsedRoute;

    /// first try to check every pathTemplate by full equality
    final hasEqualityMatch = _pathTemplates.contains(path);
    if (hasEqualityMatch) {
      parsedRoute = _handleMatch(
        path: path,
        pathTemplate: path,
        queryParams: queryParams,
      );
    }
    if (parsedRoute == null) {
      for (final pathTemplate in _pathTemplates) {
        parsedRoute = _handleMatch(
          path: path,
          pathTemplate: pathTemplate,
          queryParams: queryParams,
        );
        if (parsedRoute != null) break;
      }
    }

    parsedRoute ??= initialRoute;

    // Redirect if a guard is present
    final guards = this.guards ?? [];
    for (final guard in guards) {
      final maybeRouteToRedirect = await guard.redirect(parsedRoute);
      final isToRedirect = maybeRouteToRedirect != parsedRoute;
      if (isToRedirect) return maybeRouteToRedirect;
    }

    return parsedRoute;
  }

  @override
  RouteInformation restoreRouteInformation(ParsedRoute configuration) =>
      RouteInformation(uri: Uri.parse(configuration.path));
}
