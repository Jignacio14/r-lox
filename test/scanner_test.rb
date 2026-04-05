# frozen_string_literal: true

require 'minitest/autorun'
require_relative '../r-lox/scanner'

class ScannerTest < Minitest::Test
  def types(source)
    Scanner.new(source).scan.map(&:type).reject { |t| t == TokenType::EOF }
  end

  # ── Single-character tokens ────────────────────────────────────────────────

  def test_left_paren
    assert_equal [:LEFT_PAREN], types('(')
  end

  def test_right_paren
    assert_equal [:RIGHT_PAREN], types(')')
  end

  def test_left_brace
    assert_equal [:LEFT_BRACE], types('{')
  end

  def test_right_brace
    assert_equal [:RIGHT_BRACE], types('}')
  end

  def test_comma
    assert_equal [:COMMA], types(',')
  end

  def test_minus
    assert_equal [:MINUS], types('-')
  end

  def test_semicolon
    assert_equal [:SEMICOLON], types(';')
  end

  def test_question
    assert_equal [:QUESTION], types('?')
  end

  def test_colon
    assert_equal [:COLON], types(':')
  end

  def test_percent
    assert_equal [:PERCENT], types('%')
  end

  def test_star
    assert_equal [:STAR], types('*')
  end

  def test_slash
    assert_equal [:SLASH], types('/')
  end

  # ── Two-character tokens ───────────────────────────────────────────────────

  def test_plus
    assert_equal [:PLUS], types('+')
  end

  def test_plus_plus
    assert_equal [:PLUS_PLUS], types('++')
  end

  def test_equal
    assert_equal [:EQUAL], types('=')
  end

  def test_equal_equal
    assert_equal [:EQUAL_EQUAL], types('==')
  end

  def test_bang
    assert_equal [:BANG], types('!')
  end

  def test_bang_equal
    assert_equal [:BANG_EQUAL], types('!=')
  end

  def test_greater
    assert_equal [:GREATER], types('>')
  end

  def test_greater_equal
    assert_equal [:GREATER_EQUAL], types('>=')
  end

  def test_less
    assert_equal [:LESS], types('<')
  end

  def test_less_equal
    assert_equal [:LESS_EQUAL], types('<=')
  end

  # ── Numbers ───────────────────────────────────────────────────────────────

  def test_integer
    assert_equal [:NUMBER], types('42')
  end

  def test_decimal
    assert_equal [:NUMBER], types('3.14')
  end

  def test_single_digit
    assert_equal [:NUMBER], types('0')
  end

  def test_number_followed_by_operator
    assert_equal %i[NUMBER PLUS], types('1+')
  end

  def test_multiple_numbers
    assert_equal %i[NUMBER NUMBER], types('1 2')
  end

  def test_number_trailing_dot_raises
    assert_raises(RuntimeError) { types('1.') }
  end

  def test_number_multiple_dots_raises
    assert_raises(RuntimeError) { types('1.2.3') }
  end

  # ── Whitespace & newlines ─────────────────────────────────────────────────

  def test_spaces_are_ignored
    assert_equal [], types('   ')
  end

  def test_tab_is_ignored
    assert_equal [], types("\t")
  end

  def test_carriage_return_is_ignored
    assert_equal [], types("\r")
  end

  def test_newline_is_ignored
    assert_equal [], types("\n")
  end

  # ── Comments ───────────────────────────────────────────────────────────────

  def test_line_comment_is_ignored
    assert_equal [], types('// this is a comment')
  end

  def test_line_comment_followed_by_code
    assert_equal [:NUMBER], types("// comment\n1")
  end

  def test_block_comment_is_ignored
    assert_equal %i[NUMBER NUMBER], types('1/* comment */2')
  end

  def test_nested_block_comments_are_ignored
    assert_equal [:NUMBER], types('/* outer /* inner */ outer */1')
  end

  def test_unterminated_block_comment_raises
    assert_raises(RuntimeError) { types('/* never closes') }
  end

  # ── EOF ───────────────────────────────────────────────────────────────────

  def test_empty_source_produces_only_eof
    tokens = Scanner.new('').scan

    assert_equal 1, tokens.length
    assert_equal TokenType::EOF, tokens.last.type
  end

  # ── Combinations ─────────────────────────────────────────────────────────

  def test_expression_with_mixed_tokens
    assert_equal %i[LEFT_PAREN NUMBER PLUS NUMBER RIGHT_PAREN],
                 types('(1 + 2)')
  end

  def test_multiline_source
    assert_equal %i[NUMBER PLUS NUMBER],
                 types("1\n+\n2")
  end

  def test_comparison_expression
    assert_equal %i[NUMBER LESS_EQUAL NUMBER],
                 types('10 <= 20')
  end

  # ── Errors ────────────────────────────────────────────────────────────────

  def test_unexpected_character_raises
    assert_raises(RuntimeError) { types('@') }
  end
end
