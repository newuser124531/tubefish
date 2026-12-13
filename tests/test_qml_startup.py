"""Targeted syntax regression for the 0.4.0 blank-screen failure.

This portable check complements (not replaces) Qt's QML compiler/runtime tests.
JavaScript statement blocks may have a trailing semicolon; QML grouped
property blocks, such as anchors, must not.
"""
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]
BAD_ANCHORS = re.compile(r"\banchors\s*\{[^{}]*\}\s*;", re.DOTALL)


def invalid_anchors(text):
    return [text.count("\n", 0, m.start()) + 1
            for m in BAD_ANCHORS.finditer(text)]


class QmlStartupSyntax(unittest.TestCase):
    def test_reproduces_original_failure(self):
        self.assertEqual(invalid_anchors(
            "Rectangle { anchors { top: parent.top; left: parent.left }; height: 1 }"), [1])
        self.assertEqual(invalid_anchors(
            "Rectangle {\n anchors { top: parent.top; left: parent.left }\n height: 1\n}"), [])

    def test_javascript_block_is_not_a_grouped_property(self):
        self.assertEqual(invalid_anchors(
            "onClicked: { if (enabled) { doSomething() }; finish() }"), [])

    def test_no_invalid_anchors_in_shipped_qml(self):
        paths = sorted((ROOT / "qml").rglob("*.qml"))
        self.assertTrue(paths)
        violations = [f"{p.relative_to(ROOT)}:{line}" for p in paths
                      for line in invalid_anchors(p.read_text(encoding="utf-8"))]
        self.assertFalse(violations, "Invalid grouped-property terminator: " + ", ".join(violations))


if __name__ == "__main__":
    unittest.main()
