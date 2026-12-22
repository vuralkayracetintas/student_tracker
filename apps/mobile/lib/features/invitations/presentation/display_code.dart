String displayCode(String code) =>
    RegExp(r'.{1,4}')
        .allMatches(code.replaceAll(RegExp(r'[\s-]'), '').toUpperCase())
        .map((match) => match[0])
        .join(' ');
