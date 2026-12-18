/// Whitelisted inline-markdown AST parser with strict XSS/HTML/size sanitization.
/// Supports ONLY: plain text, **bold**, *italic*, `code`, and [label](https://...).
sealed class SafeMdNode {
  const SafeMdNode();
}

class SafeMdText extends SafeMdNode {
  const SafeMdText(this.text);
  final String text;
}

class SafeMdBold extends SafeMdNode {
  const SafeMdBold(this.text);
  final String text;
}

class SafeMdItalic extends SafeMdNode {
  const SafeMdItalic(this.text);
  final String text;
}

class SafeMdCode extends SafeMdNode {
  const SafeMdCode(this.text);
  final String text;
}

class SafeMdLink extends SafeMdNode {
  const SafeMdLink({required this.label, required this.url});
  final String label;
  final String url;
}

class SafeMarkdown {
  static const int maxItemLength = 600;

  static bool isGitHubUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') return false;
    final host = uri.host.toLowerCase();
    return host == 'github.com' || host.endsWith('.github.com');
  }

  static bool isSafeHttpsUrl(String url) {
    final uri = Uri.tryParse(url.trim());
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
  }

  static String stripUnsafeHtml(String input) {
    // Strip any HTML tags like <script>, <img>, <a ...> while preserving text.
    return input.replaceAll(RegExp(r'<[^>]*>'), '');
  }

  static List<SafeMdNode> parseInline(String raw) {
    var clean = stripUnsafeHtml(raw).trim();
    if (clean.length > maxItemLength) {
      clean = '${clean.substring(0, maxItemLength - 1)}…';
    }
    final nodes = <SafeMdNode>[];
    final tokenPattern = RegExp(
      r'(\*\*[^*]+\*\*|\*[^*]+\*|`[^`]+`|\[[^\]]+\]\(https://[^\s)]+\))',
    );
    var cursor = 0;
    for (final match in tokenPattern.allMatches(clean)) {
      if (match.start > cursor) {
        nodes.add(SafeMdText(clean.substring(cursor, match.start)));
      }
      final tok = match.group(0)!;
      if (tok.startsWith('**') && tok.endsWith('**') && tok.length > 4) {
        nodes.add(SafeMdBold(tok.substring(2, tok.length - 2)));
      } else if (tok.startsWith('*') && tok.endsWith('*') && tok.length > 2) {
        nodes.add(SafeMdItalic(tok.substring(1, tok.length - 1)));
      } else if (tok.startsWith('`') && tok.endsWith('`') && tok.length > 2) {
        nodes.add(SafeMdCode(tok.substring(1, tok.length - 1)));
      } else if (tok.startsWith('[')) {
        final closeBracket = tok.indexOf('](');
        if (closeBracket > 1) {
          final label = tok.substring(1, closeBracket);
          final url = tok.substring(closeBracket + 2, tok.length - 1);
          if (isSafeHttpsUrl(url)) {
            nodes.add(SafeMdLink(label: label, url: url));
          } else {
            nodes.add(SafeMdText(label));
          }
        } else {
          nodes.add(SafeMdText(tok));
        }
      }
      cursor = match.end;
    }
    if (cursor < clean.length) {
      nodes.add(SafeMdText(clean.substring(cursor)));
    }
    return nodes;
  }
}
