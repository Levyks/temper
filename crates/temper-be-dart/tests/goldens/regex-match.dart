// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;
import 'package:temper_std/regex.dart' as regex2;

const String text = '🌍aaabbceef';

void checkGroup(regex2.Group group) {
  final String name = group.name;
  final String value = group.value;
  final int begin = group.begin;
  final int end = group.end;
  final size = '${temper.stringCountBetween(text, begin, end)}';
  final begin2 = '${temper.stringCountBetween(text, 0, begin)}';
  print('match group \'$name\': \'$value\' at $begin2 size $size');
}

const String moreText = '🌍aaabbcee🌎abcd🌏';
bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final regex2.Regex regex = regex2.Sequence(
    temper.listOf(
      <regex2.RegexNode>[
        regex2.oneOrMore(
          regex2.CodeSet(
            temper.listOf(<regex2.CodePart>[regex2.CodePoints('ab')]),
          ),
        ),
        regex2.CodePoints('c'),
      ],
    ),
  ).compiled();
  final regex2.Regex full = regex2.entire(regex.data).compiled();
  final List<String> strings =
      const <String>['abc', 'ac', 'bbabac', 'ab', 'dc', 'acc', 'cbc'];
  final int length = strings.length;
  var i = 0;
  while (i < length) {
    final String string = temper.listGet(strings, i);
    i = (i + 1).toSigned(32);
    print('found $string: ${regex.found(string)}');
    print('matches $string: ${full.found(string)}');
  }
  final regex2.Regex catcher = regex2.Sequence(
    temper.listOf(
      <regex2.RegexNode>[
        regex2.Repeat(regex2.CodePoints('a'), 1, null, false),
        regex2.Capture(
          'intro',
          regex2.Repeat(regex2.CodePoints('b'), 1, null, false),
        ),
        regex2.CodePoints('c'),
        regex2.Repeat(
          regex2.Or(
            temper.listOf(
              <regex2.RegexNode>[
                regex2.Capture('option1', regex2.CodePoints('d')),
                regex2.Capture('alphaOption2', regex2.CodePoints('e')),
              ],
            ),
          ),
          1,
          null,
          false,
        ),
      ],
    ),
  ).compiled();
  regex2.Match match;
  final regex2.Match? subject = catcher.find(text);
  match = subject == null ? temper.panic() : subject;
  checkGroup(match.full);
  checkGroup(temper.mapGet(match.groups, 'intro'));
  checkGroup(temper.mapGet(match.groups, 'alphaOption2'));
  final regex2.Regex thing = regex2.Repeat(
    regex2.CodeSet(
      temper.listOf(<regex2.CodePart>[regex2.CodeRange(97, 122)]),
      false,
    ),
    1,
    null,
    false,
  ).compiled();
  final multiText = '---abc---xyz---';
  regex2.Match first;
  final regex2.Match? subject2 = thing.find(multiText);
  first = subject2 == null ? temper.panic() : subject2;
  regex2.Match second;
  final regex2.Match? subject3 = thing.find(multiText, first.full.end);
  second = subject3 == null ? temper.panic() : subject3;
  print('Found both ${first.full.value} and ${second.full.value}.');
  final String replaced = catcher.replace(moreText, (regex2.Match match) {
    final Map<String, regex2.Group> groups = match.groups;
    String option1;
    try {
      option1 = temper.mapGet(groups, 'option1').value;
    } on temper.MissingKey {
      option1 = '';
    }
    String alphaOption2;
    try {
      alphaOption2 = temper.mapGet(groups, 'alphaOption2').value;
    } on temper.MissingKey {
      alphaOption2 = '';
    }
    final int begin = temper.stringCountBetween(moreText, 0, match.full.begin);
    return '-$option1$alphaOption2$begin-';
  });
  print('replaced: $replaced');
  final String notReplaced =
      catcher.replace('nope', (regex2.Match match) => 'hi');
  print('not replaced: $notReplaced');
  String noMatch;
  String? subject4;
  regex2.Group? subject5;
  final regex2.Match? subject6 = catcher.find('not here');
  subject5 = subject6 == null ? null : subject6.full;
  subject4 = subject5 == null ? null : subject5.value;
  noMatch = subject4 == null ? 'sorry' : subject4;
  print('No match says $noMatch');
  final regex2.RegexNode or = regex2.Or(
    temper.listOf(
      <regex2.RegexNode>[regex2.CodePoints('ab'), regex2.CodePoints('bc')],
    ),
  ).compiled().data;
  final option1 = 'ab';
  final option2 = 'bc';
  final optionNone = 'cb';
  print('or option 1: ${or.found(option1)}');
  print('or option 2: ${or.found(option2)}');
  print('or option none: ${or.found(optionNone)}');
  final regex2.Regex begin = regex2.Sequence(
    temper.listOf(<regex2.RegexNode>[regex2.Begin, regex2.CodePoints('a')]),
  ).compiled();
  final beginsWithATrue = 'ab';
  final beginsWithAFalse = 'bab';
  print('begin true: ${begin.found(beginsWithATrue)}');
  print('begin false: ${begin.found(beginsWithAFalse)}');
  final regex2.Regex negatedBasic = regex2.entire(
    regex2.Sequence(
      temper.listOf(
        <regex2.RegexNode>[
          regex2.CodePoints('a'),
          regex2.CodeSet(
            temper.listOf(<regex2.CodePart>[regex2.CodeRange(97, 99)]),
            true,
          ),
        ],
      ),
    ).compiled().data,
  ).compiled();
  final nbTrue = 'a🌍';
  final nbFalse = 'ac';
  print('negated basic true: ${negatedBasic.found(nbTrue)}');
  print('negated basic false: ${negatedBasic.found(nbFalse)}');
  final simplerLines = 'It was the best of times.\nIt was the worst of times.';
  String? subject7;
  regex2.Group? subject8;
  final regex2.Match? subject9 = regex2.Repeat(
    regex2.CodeSet(const <regex2.CodePart>[], true),
    1,
    null,
    false,
  ).compiled().find(simplerLines);
  subject8 = subject9 == null ? null : subject9.full;
  subject7 = subject8 == null ? null : subject8.value;
  print(subject7 == null ? '-' : subject7);
  String? subject10;
  regex2.Group? subject11;
  final regex2.Match? subject12 = regex2.Repeat(
    regex2.CodeSet(const <regex2.CodePart>[], false),
    1,
    null,
    false,
  ).compiled().find(simplerLines);
  subject11 = subject12 == null ? null : subject12.full;
  subject10 = subject11 == null ? null : subject11.value;
  print(subject10 == null ? '-' : subject10);
  final regex2.Regex notLow = regex2.oneOrMore(
    regex2.CodeSet(
      temper.listOf(<regex2.CodePart>[regex2.CodeRange(0, 47)]),
      true,
    ),
  ).compiled();
  String? subject13;
  regex2.Group? subject14;
  final regex2.Match? subject15 = notLow.find('-/a🌍-');
  subject14 = subject15 == null ? null : subject15.full;
  subject13 = subject14 == null ? null : subject14.value;
  print('not low: ${subject13 == null ? '-' : subject13}');
  String? subject16;
  regex2.Group? subject17;
  final regex2.Match? subject18 = regex2.Repeat(
    regex2.CodeSet(
      temper.listOf(
        <regex2.CodePart>[
          regex2.CodePoints('\t'),
          regex2.CodePoints('\n'),
          regex2.CodePoints(' '),
          regex2.CodePoints('>'),
        ],
      ),
      true,
    ),
    1,
    null,
    false,
  ).compiled().find(
    'ab>c',
  );
  subject17 = subject18 == null ? null : subject18.full;
  subject16 = subject17 == null ? null : subject17.value;
  print('not space or >: ${subject16 == null ? '-' : subject16}');
  final regex2.RegexNode idStart = regex2.CodeSet(
    temper.listOf(
      <regex2.CodePart>[
        regex2.CodeRange(97, 122),
        regex2.CodeRange(65, 90),
        regex2.CodePoints('_'),
      ],
    ),
    false,
  ).compiled().data;
  final idContinue = regex2.Or(
    temper.listOf(
      <regex2.RegexNode>[
        idStart,
        regex2.CodeSet(
          temper.listOf(<regex2.CodePart>[regex2.CodeRange(48, 57)]),
          false,
        ).compiled().data,
      ],
    ),
  );
  final regex2.Regex word = regex2.Sequence(
    temper.listOf(
      <regex2.RegexNode>[
        regex2.WordBoundary,
        idStart,
        regex2.Repeat(idContinue, 0, null),
        regex2.WordBoundary,
      ],
    ),
  ).compiled();
  final expected = 'def_456';
  String found;
  String? subject19;
  regex2.Group? subject20;
  final regex2.Match? subject21 = word.find('123_abc $expected ghi_789');
  subject20 = subject21 == null ? null : subject21.full;
  subject19 = subject20 == null ? null : subject20.value;
  found = subject19 == null ? '-' : subject19;
  print('Found id: $found');
  final stringToEscape = '\$(*^';
  final regex2.Regex regexWithInterpolatedString = regex2.Sequence(
    temper.listOf(
      <regex2.RegexNode>[
        regex2.Dot,
        regex2.Repeat(regex2.CodePoints(stringToEscape), 1, null, false),
        regex2.Dot,
      ],
    ),
  ).compiled();
  final stringToEscapeAndMore = 'a$stringToEscape${stringToEscape}b';
  regex2.Match escapedMatch;
  final regex2.Match? subject22 =
      regexWithInterpolatedString.find(stringToEscapeAndMore);
  escapedMatch = subject22 == null ? temper.panic() : subject22;
  print(escapedMatch.full.value);
  regex2.Match ownFullMatch;
  final regex2.Match? subject23 = regex2.Sequence(
    temper.listOf(
      <regex2.RegexNode>[regex2.Dot, regex2.Capture('full', regex2.Dot)],
    ),
  ).compiled().find('ab');
  ownFullMatch = subject23 == null ? temper.panic() : subject23;
  final String ownFull = temper.mapGet(ownFullMatch.groups, 'full').value;
  print('Own full: $ownFull vs ${ownFullMatch.full.value}');
  final comboLines =
      'It was the best\nof times.\r\n\rIt was the worst of times.';
  final List<String> list = regex2.Or(
    temper.listOf(
      <regex2.RegexNode>[
        regex2.CodePoints('\n'),
        regex2.Sequence(
          temper.listOf(
            <regex2.RegexNode>[
              regex2.CodePoints('\r'),
              regex2.Repeat(regex2.CodePoints('\n'), 0, 1, false),
            ],
          ),
        ),
      ],
    ),
  ).compiled().split(comboLines);
  final int length2 = list.length;
  var i2 = 0;
  while (i2 < length2) {
    final String line = temper.listGet(list, i2);
    i2 = (i2 + 1).toSigned(32);
    print('$line;');
  }
}
