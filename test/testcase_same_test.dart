// The .bist reader (tools/editor/bist.ts) has its own copy of Bist.testcase and Bist.components: both must make the same steps.
// Here: this library makes test/fixtures/testcases.json; tools/editor/test/testcase.test.mjs: so does test/fixtures/testcases.bist.
// After a change in both: `BIST_WRITE=1 flutter test test/testcase_same_test.dart`, then look at the diff of the .json file.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_bist/flutter_bist.dart';
import 'package:flutter_test/flutter_test.dart' as t;

final _script = BistScript(
  name: 'Test cases',
  id: 'testcases',
  units: [
    Bist.components.text(id: 'w'),
    Bist.components.text(id: 'w', label: 'Hello', font: 'Roboto', color: '#112233', minContrast: 3, name: 'Title', skip: {'UTX-0201': 'one word'}),
    Bist.components.text(label: 'Hello', tester: true),
    Bist.components.button(
      id: 'w',
      shows: expect(BistFinder(id: 'page')),
    ),
    Bist.components.button(
      label: 'Go',
      type: WidgetType.button,
      shows: expect(BistFinder(id: 'page')),
      undo: [tap(BistFinder(id: 'x'))],
      scrolls: true,
      minSize: 48,
      background: '#112233',
      writes: true,
      pre: [nav('/a')],
      steps: {
        'ITA-0102': [tap(BistFinder(id: 'x'))],
        'ITA-0101': [back()],
      },
    ),
    Bist.components.button(
      id: 'w',
      shows: expect(BistFinder(id: 'page')),
      disabled: true,
      tester: true,
    ),
    Bist.components.button(
      type: WidgetType.button,
      shows: expect(BistFinder(id: 'page')),
      tester: true,
    ),
    Bist.components.input(id: 'w'),
    Bist.components.input(
      id: 'w',
      value: 'a@b.c',
      maxLength: 5,
      maxLengthChar: '1',
      placeholder: 'Mail',
      clear: tap(BistFinder(id: 'c')),
      required: true,
      invalid: 'x',
      submit: tap(BistFinder(id: 's')),
      error: expect(BistFinder(label: 'Bad')),
    ),
    Bist.components.input(id: 'w', disabled: true),
    Bist.components.input(id: 'w', tester: true),
    Bist.components.checkbox(id: 'w', checked: true, scrolls: true),
    Bist.components.checkbox(id: 'w', checked: false, disabled: true),
    Bist.components.checkbox(id: 'w', checked: false, tester: true),
    Bist.components.radio(
      id: 'w',
      other: expect(BistFinder(id: 'b')),
    ),
    Bist.components.radio(
      id: 'w',
      other: expect(BistFinder(id: 'b')),
      tester: true,
    ),
    Bist.components.select(id: 'w', value: 'One'),
    Bist.components.select(id: 'w', value: 'One', tester: true),
    Bist.components.icon(icon: 'add'),
    Bist.components.icon(id: 'w', size: 24, minContrast: 4, tester: true),
    Bist.components.dialog(
      id: 'w',
      open: [tap(BistFinder(id: 'o'))],
    ),
    Bist.components.dialog(
      id: 'w',
      open: [tap(BistFinder(id: 'o'))],
      close: tap(BistFinder(id: 'c')),
      tester: true,
    ),
    Bist.components.progress(
      id: 'w',
      start: [tap(BistFinder(id: 'o'))],
    ),
    Bist.components.progress(
      id: 'w',
      start: [tap(BistFinder(id: 'o'))],
      timeout: 5000,
      tester: true,
    ),
    Bist.components.toggle(id: 'w', checked: true),
    Bist.components.toggle(id: 'w', checked: false, minSize: 48, tester: true),
    Bist.components.toggle(id: 'w', checked: false, disabled: true),
    Bist.components.slider(id: 'w'),
    Bist.components.slider(
      id: 'w',
      atMin: expect(BistFinder(label: '0')),
      atMax: expect(BistFinder(label: '9')),
      minSize: 48,
      tester: true,
    ),
    Bist.components.image(
      id: 'w',
      broken: [nav('/x')],
      fallback: expect(BistFinder(id: 'f')),
    ),
    Bist.components.image(id: 'w', tester: true),
    Bist.components.scrollView(id: 'w', short: true),
    Bist.components.scrollView(
      id: 'w',
      shows: expect(BistFinder(id: 'page')),
      tester: true,
    ),
    Bist.components.list(
      id: 'w',
      shows: expect(BistFinder(id: 'page')),
    ),
    Bist.components.list(
      id: 'w',
      refreshing: expect(BistFinder(id: 'r')),
      refreshed: expect(BistFinder(label: 'New')),
      timeout: 8000,
      tester: true,
    ),
    Bist.components.keyboard(id: 'w'),
    Bist.components.keyboard(
      id: 'w',
      autofocus: true,
      leave: [tap(BistFinder(id: 'n'))],
      undo: [back(), back()],
      tester: true,
    ),
    BistCase(
      name: 'ITA_0101 1',
      steps: Bist.testcase.ITA_0101(id: 'w'),
    ),
    BistCase(
      name: 'ITA_0101 2',
      steps: Bist.testcase.ITA_0101(
        label: 'Go',
        shows: expect(BistFinder(id: 'page')),
      ),
    ),
    BistCase(
      name: 'ITA_0101 3',
      steps: Bist.testcase.ITA_0101(
        id: 'w',
        shows: expect(BistFinder(label: 'Pa', match: TextMatch.contains), timeout: 900),
        undo: [tap(BistFinder(id: 'x'))],
      ),
    ),
    BistCase(
      name: 'ITA_0201 1',
      steps: Bist.testcase.ITA_0201(id: 'w'),
    ),
    BistCase(
      name: 'ITA_0201 2',
      steps: Bist.testcase.ITA_0201(id: 'w', min: 24),
    ),
    BistCase(
      name: 'ITA_0301 1',
      steps: Bist.testcase.ITA_0301(
        id: 'w',
        type: WidgetType.button,
        shows: expect(BistFinder(id: 'page')),
      ),
    ),
    BistCase(
      name: 'ITA_0302 1',
      steps: Bist.testcase.ITA_0302(
        id: 'w',
        shows: expect(BistFinder(id: 'page')),
        undo: [wait(5)],
      ),
    ),
    BistCase(
      name: 'ITA_0303 1',
      steps: Bist.testcase.ITA_0303(
        id: 'w',
        unchanged: [expect(BistFinder(id: 'page'))],
      ),
    ),
    BistCase(
      name: 'ITA_0303 2',
      steps: Bist.testcase.ITA_0303(
        id: 'w',
        unchanged: [expect(BistFinder(id: 'page'))],
        dy: 40,
      ),
    ),
    BistCase(
      name: 'ITA_0501 1',
      steps: Bist.testcase.ITA_0501(
        id: 'w',
        unchanged: [expect(BistFinder(id: 'page'))],
      ),
    ),
    BistCase(
      name: 'IDB_0301 1',
      steps: Bist.testcase.IDB_0301(
        id: 'w',
        shows: expect(BistFinder(id: 'page'), timeout: 700),
      ),
    ),
    BistCase(
      name: 'IDB_0302 1',
      steps: Bist.testcase.IDB_0302(id: 'w', checked: true),
    ),
    BistCase(
      name: 'UTX_0101 1',
      steps: Bist.testcase.UTX_0101(label: 'Hi', id: 'w', match: TextMatch.contains),
    ),
    BistCase(
      name: 'UTX_0105 1',
      steps: Bist.testcase.UTX_0105(id: 'w'),
    ),
    BistCase(
      name: 'UTX_0201 1',
      steps: Bist.testcase.UTX_0201(id: 'w'),
    ),
    BistCase(
      name: 'UTX_0203 1',
      steps: Bist.testcase.UTX_0203(id: 'w'),
    ),
    BistCase(
      name: 'UTX_0302 1',
      steps: Bist.testcase.UTX_0302(label: 'Name', match: TextMatch.contains, inside: 'form', placeholder: 'Your name'),
    ),
    BistCase(
      name: 'UTY_0101 1',
      steps: Bist.testcase.UTY_0101(id: 'w', font: 'Roboto', fontSize: 14, fontWeight: 700),
    ),
    BistCase(
      name: 'UCO_0101 1',
      steps: Bist.testcase.UCO_0101(id: 'w', color: '#112233', background: '#FFFFFF'),
    ),
    BistCase(
      name: 'UAC_0401 1',
      steps: Bist.testcase.UAC_0401(id: 'w'),
    ),
    BistCase(
      name: 'UAC_0401 2',
      steps: Bist.testcase.UAC_0401(id: 'w', min: 7),
    ),
    BistCase(
      name: 'UIC_0401 1',
      steps: Bist.testcase.UIC_0401(icon: 'add', route: '/home', size: 24, color: '#112233'),
    ),
    BistCase(
      name: 'UIC_0504 1',
      steps: Bist.testcase.UIC_0504(id: 'w'),
    ),
    BistCase(
      name: 'IFC_0101 1',
      steps: Bist.testcase.IFC_0101(id: 'w'),
    ),
    BistCase(
      name: 'IIP_0101 1',
      steps: Bist.testcase.IIP_0101(id: 'w', value: 'abc'),
    ),
    BistCase(
      name: 'IIP_0103 1',
      steps: Bist.testcase.IIP_0103(
        id: 'w',
        value: 'abc',
        clear: tap(BistFinder(id: 'clear')),
      ),
    ),
    BistCase(
      name: 'IIP_0201 1',
      steps: Bist.testcase.IIP_0201(id: 'w', maxLength: 4),
    ),
    BistCase(
      name: 'IIP_0201 2',
      steps: Bist.testcase.IIP_0201(id: 'w', maxLength: 3, char: '7'),
    ),
    BistCase(
      name: 'IIP_0501 1',
      steps: Bist.testcase.IIP_0501(id: 'w', value: 'One'),
    ),
    BistCase(
      name: 'IIP_0501 2',
      steps: Bist.testcase.IIP_0501(label: 'Kind', inside: 'form', value: 'One'),
    ),
    BistCase(
      name: 'IIP_0601 1',
      steps: Bist.testcase.IIP_0601(id: 'w', checked: false),
    ),
    BistCase(
      name: 'IIP_0602 1',
      steps: Bist.testcase.IIP_0602(
        id: 'w',
        other: expect(BistFinder(id: 'b'), timeout: 800),
      ),
    ),
    BistCase(
      name: 'IIP_0802 1',
      steps: Bist.testcase.IIP_0802(id: 'w'),
    ),
    BistCase(
      name: 'DNL_0101 1',
      steps: Bist.testcase.DNL_0101(
        id: 'w',
        submit: tap(BistFinder(id: 'ok')),
        error: expect(BistFinder(label: 'Needed')),
      ),
    ),
    BistCase(
      name: 'DNL_0102 1',
      steps: Bist.testcase.DNL_0102(
        id: 'w',
        submit: tap(BistFinder(id: 'ok')),
        error: expect(BistFinder(label: 'Needed')),
      ),
    ),
    BistCase(
      name: 'DVL_0202 1',
      steps: Bist.testcase.DVL_0202(
        id: 'w',
        invalid: 'x@',
        submit: tap(BistFinder(id: 'ok')),
        error: expect(BistFinder(label: 'Wrong')),
      ),
    ),
    BistCase(
      name: 'DVL_0303 1',
      steps: Bist.testcase.DVL_0303(
        id: 'w',
        invalid: 'x@',
        valid: 'x@y.z',
        submit: tap(BistFinder(id: 'ok')),
        error: expect(BistFinder(label: 'Wrong')),
      ),
    ),
    BistCase(
      name: 'DVL_0305 1',
      steps: Bist.testcase.DVL_0305(
        id: 'w',
        invalid: 'x@',
        submit: tap(BistFinder(id: 'ok')),
        error: expect(BistFinder(label: 'Wrong')),
      ),
    ),
    BistCase(
      name: 'IIP_0605 1',
      steps: Bist.testcase.IIP_0605(
        id: 'w',
        atMin: expect(BistFinder(label: '0')),
        atMax: expect(BistFinder(label: '9')),
      ),
    ),
    BistCase(
      name: 'IIP_0605 2',
      steps: Bist.testcase.IIP_0605(
        id: 'w',
        atMin: expect(BistFinder(label: '0')),
        atMax: expect(BistFinder(label: '9')),
        dx: 300,
      ),
    ),
    BistCase(
      name: 'UIC_0202 1',
      steps: Bist.testcase.UIC_0202(
        id: 'w',
        open: [tap(BistFinder(id: 'o'))],
      ),
    ),
    BistCase(
      name: 'ISC_0102 1',
      steps: Bist.testcase.ISC_0102(id: 'w'),
    ),
    BistCase(
      name: 'ISC_0401 1',
      steps: Bist.testcase.ISC_0401(
        id: 'w',
        shows: expect(BistFinder(id: 'page')),
      ),
    ),
    BistCase(
      name: 'ISC_0501 1',
      steps: Bist.testcase.ISC_0501(
        id: 'w',
        refreshing: expect(BistFinder(id: 'r')),
        refreshed: expect(BistFinder(label: 'New')),
      ),
    ),
    BistCase(
      name: 'DDU_0202 1',
      steps: Bist.testcase.DDU_0202(
        id: 'w',
        refreshing: expect(BistFinder(id: 'r')),
        timeout: 9000,
      ),
    ),
    BistCase(
      name: 'IKB_0101 1',
      steps: Bist.testcase.IKB_0101(id: 'w'),
    ),
    BistCase(
      name: 'IKB_0102 1',
      steps: Bist.testcase.IKB_0102(id: 'w'),
    ),
    BistCase(
      name: 'IKB_0110 1',
      steps: Bist.testcase.IKB_0110(id: 'w'),
    ),
    BistCase(
      name: 'IKB_0303 1',
      steps: Bist.testcase.IKB_0303(
        id: 'w',
        value: 'abc',
        leave: [tap(BistFinder(id: 'n'))],
      ),
    ),
    BistCase(
      name: 'IKB_0401 1',
      steps: Bist.testcase.IKB_0401(id: 'w'),
    ),
    BistCase(
      name: 'UDG_0101 1',
      steps: Bist.testcase.UDG_0101(
        id: 'w',
        open: [tap(BistFinder(id: 'o'))],
      ),
    ),
    BistCase(
      name: 'UDG_0201 1',
      steps: Bist.testcase.UDG_0201(
        id: 'w',
        open: [tap(BistFinder(id: 'o'))],
        close: tap(BistFinder(id: 'c')),
      ),
    ),
    BistCase(
      name: 'UDG_0203 1',
      steps: Bist.testcase.UDG_0203(
        id: 'w',
        open: [tap(BistFinder(id: 'o'))],
      ),
    ),
    BistCase(
      name: 'UDG_0205 1',
      steps: Bist.testcase.UDG_0205(
        id: 'w',
        open: [tap(BistFinder(id: 'o'))],
      ),
    ),
    BistCase(
      name: 'ULD_0101 1',
      steps: Bist.testcase.ULD_0101(
        id: 'w',
        start: [tap(BistFinder(id: 'o'))],
      ),
    ),
    BistCase(
      name: 'ULD_0501 1',
      steps: Bist.testcase.ULD_0501(
        id: 'w',
        start: [tap(BistFinder(id: 'o'))],
      ),
    ),
    BistCase(
      name: 'ULD_0501 2',
      steps: Bist.testcase.ULD_0501(
        id: 'w',
        start: [tap(BistFinder(id: 'o'))],
        timeout: 3000,
      ),
    ),
    BistCase(name: 'ITA_0102 1', steps: Bist.testcase.ITA_0102()),
    BistCase(name: 'ITA_0102 2', steps: Bist.testcase.ITA_0102(seconds: 5)),
    BistCase(
      name: 'ITA_0102 3',
      steps: Bist.testcase.ITA_0102(steps: [tap(BistFinder(id: 'x'))]),
    ),
  ],
);

void main() {
  t.test('Bist.testcase and Bist.components make test/fixtures/testcases.json', () {
    final file = File('test/fixtures/testcases.json'), json = _script.toRootJson();
    if (Platform.environment['BIST_WRITE'] == '1') file.writeAsStringSync('${const JsonEncoder.withIndent(' ').convert(json)}\n');
    t.expect(BistScript.validate(json), t.isEmpty);
    t.expect(jsonDecode(jsonEncode(json)), jsonDecode(file.readAsStringSync()));
  });
}
