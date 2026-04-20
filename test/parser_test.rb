require 'minitest/autorun'
require_relative '../r-lox/parser'
require_relative '../r-lox/scanner'

class ParserTest < Minitest::Test

    def parse_expression(source)

        scanner = Scanner.new(source)
        tokens = scanner.scan
        parser = Parser.new(tokens)
        parser.expression
    end

    def test_number_literal

        expression = parse_expression('42')
        assert_instance_of LiteralExpression, expression
        assert_equal 42.0, expression.value
    end

    def test_string_literal

        expression = parse_expression('"hello"')
        assert_instance_of LiteralExpression, expression
        assert_equal 'hello', expression.value
    end

    def test_true_literal

        expression = parse_expression('true')
        assert_instance_of LiteralExpression, expression
        assert_equal true, expression.value
    end

    def test_false_literal

        expression = parse_expression('false')
        assert_instance_of LiteralExpression, expression
        assert_equal false, expression.value
    end

    def test_nil_literal

        expression = parse_expression('nil')
        assert_instance_of LiteralExpression, expression
        assert_nil expression.value
    end
end