from std.testing import TestSuite, assert_equal

from moji import (
    ByteOffset,
    GraphemeBoundaryIndex,
    GraphemeIndex,
    UNICODE_DATA_VERSION,
    text_width,
)


def test_vendored_moji_unicode_version() raises:
    assert_equal(UNICODE_DATA_VERSION, "17.0.0")


def test_vendored_moji_grapheme_width() raises:
    assert_equal(text_width("a界🙂"), 5)


def test_vendored_moji_grapheme_index() raises:
    var text = String("aé🇯🇵z")
    var index = GraphemeBoundaryIndex(text^)
    assert_equal(index.byte_offset(GraphemeIndex(2)).value(), 4)
    assert_equal(index.grapheme_index(ByteOffset(12)).value(), 3)
    assert_equal(index.slice(GraphemeIndex(1), GraphemeIndex(3)), "é🇯🇵")


def main() raises:
    TestSuite.discover_tests[__functions_in_module()]().run()
