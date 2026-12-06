import 'package:bloc_lint/bloc_lint.dart';

/// {@template avoid_context_read_in_build}
/// The avoid_context_read_in_build lint rule.
/// {@endtemplate}
class AvoidContextReadInBuild extends LintRule {
  /// {@macro avoid_context_read_in_build}
  AvoidContextReadInBuild([Severity? severity])
    : super(name: rule, severity: severity ?? Severity.warning);

  /// The name of the lint rule.
  static const rule = 'avoid_context_read_in_build';

  @override
  Listener create(LintContext context) => _Listener(context);
}

class _Listener extends Listener {
  _Listener(this.context);

  final LintContext context;

  static const _declarationKeywords = {'final', 'const', 'var', 'late'};

  var _inBuildMethod = false;
  var _callbackDepth = 0;
  var _isImplicitBlocType = false;

  @override
  void beginMethod(
    DeclarationKind declarationKind,
    Token? augmentToken,
    Token? externalToken,
    Token? staticToken,
    Token? covariantToken,
    Token? varFinalOrConst,
    Token? getOrSet,
    Token name,
    String? enclosingDeclarationName,
  ) {
    if (staticToken == null && getOrSet == null && name.lexeme == 'build') {
      _inBuildMethod = true;
    }
    super.beginMethod(
      declarationKind,
      augmentToken,
      externalToken,
      staticToken,
      covariantToken,
      varFinalOrConst,
      getOrSet,
      name,
      enclosingDeclarationName,
    );
  }

  @override
  void endMethod(
    DeclarationKind kind,
    Token? getOrSet,
    Token beginToken,
    Token beginParam,
    Token? beginInitializers,
    Token endToken,
  ) {
    _inBuildMethod = false;
    super.endMethod(
      kind,
      getOrSet,
      beginToken,
      beginParam,
      beginInitializers,
      endToken,
    );
  }

  @override
  void beginFunctionExpression(Token token) {
    if (_inBuildMethod) _callbackDepth++;
    super.beginFunctionExpression(token);
  }

  @override
  void endFunctionExpression(Token beginToken, Token endToken) {
    if (_inBuildMethod) _callbackDepth--;
    super.endFunctionExpression(beginToken, endToken);
  }

  @override
  void beginLocalFunctionDeclaration(Token token) {
    if (_inBuildMethod) _callbackDepth++;
    super.beginLocalFunctionDeclaration(token);
  }

  @override
  void endLocalFunctionDeclaration(Token endToken) {
    if (_inBuildMethod) _callbackDepth--;
    super.endLocalFunctionDeclaration(endToken);
  }

  @override
  void beginInitializedIdentifier(Token nameToken) {
    final prev = nameToken.previous;
    if (prev != null &&
        prev.type == TokenType.IDENTIFIER &&
        !_declarationKeywords.contains(prev.lexeme)) {
      _isImplicitBlocType = prev.isBlocType;
    }
    super.beginInitializedIdentifier(nameToken);
  }

  @override
  void endInitializedIdentifier(Token nameToken) {
    _isImplicitBlocType = false;
    super.endInitializedIdentifier(nameToken);
  }

  @override
  void handleIdentifier(Token token, IdentifierContext _) {
    if (!_inBuildMethod || _callbackDepth > 0) return;
    if (token.lexeme != 'read') return;

    final prev = token.previous;
    if (prev == null || prev.type != TokenType.PERIOD) return;

    final target = prev.previous;
    if (target == null || target.lexeme != 'context') return;

    // Case 1: implicit type
    // e.g. final MyBloc bloc = context.read();
    if (_isImplicitBlocType) return _report(target, token);

    // Case 2: explicit type
    // e.g. final bloc = context.read<MyBloc>();
    final openBracketToken = token.next;
    if (openBracketToken == null || openBracketToken.type != TokenType.LT) {
      return;
    }

    final typeToken = openBracketToken.next;
    if (typeToken == null ||
        typeToken.type != TokenType.IDENTIFIER ||
        !typeToken.isBlocType) {
      return;
    }

    return _report(target, token);
  }

  void _report(Token beginToken, Token endToken) {
    context.reportTokenRange(
      beginToken: beginToken,
      endToken: endToken,
      message: 'Avoid calling context.read inside build outside of callbacks.',
      hint:
          'Prefer using context.watch, context.select, '
          'or calling context.read inside a callback.',
    );
  }
}

extension on Token {
  bool get isBlocType {
    return lexeme.endsWith('Bloc') || lexeme.endsWith('Cubit');
  }
}
