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

    def parse_statement(source)

        scanner = Scanner.new(source)
        tokens = scanner.scan
        parser = Parser.new(tokens)
        parser.parse
    end

    # ----- EXPRESSIONS  ----------------------------------------------------------------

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

    def test_addition

        expression = parse_expression('1 + 2')

        assert_instance_of BinaryExpression, expression
        assert_equal TokenType::PLUS, expression.operator.type
    end

    def test_multiplication

        expression = parse_expression('3 * 4')

        assert_instance_of BinaryExpression, expression
        assert_equal TokenType::STAR, expression.operator.type
    end

    def test_precedence

        expression = parse_expression('1 + 2 * 3')

        assert_instance_of BinaryExpression, expression

        assert_equal TokenType::PLUS, expression.operator.type
        assert_instance_of BinaryExpression, expression.right
        assert_equal TokenType::STAR, expression.right.operator.type
    end

    def test_grouping

        expression = parse_expression('(1 + 2)')

        assert_instance_of GroupingExpression, expression
    end

    def test_grouping_with_precedence

        expression = parse_expression('(1 + 2) * 3')

        assert_instance_of BinaryExpression, expression
        assert_equal TokenType::STAR, expression.operator.type
        assert_instance_of GroupingExpression, expression.left
    end

    def test_unary

        expression = parse_expression('-5')

        assert_instance_of UnaryExpression, expression
        assert_equal TokenType::MINUS, expression.operator.type
    end

    def test_comparison

        expression = parse_expression('4 > 2')

        assert_instance_of BinaryExpression, expression
        assert_equal TokenType::GREATER, expression.operator.type
    end

    def test_ternary

        expression = parse_expression('true ? 1 : 0')

        assert_instance_of TernaryExpression, expression
    end

    # ----- STATEMENTS  ----------------------------------------------------------------

    def test_print_statement

        statements = parse_statement('print "Hello world!";')
        assert_equal 1, statements.length
        assert_instance_of PrintStatement, statements.first
    end

    def test_var_declaration

        statements = parse_statement("var x = 5;")
        assert_instance_of VariableDeclarationStatement, statements.first
    end

    def test_var_declaration_without_initializer

        statements = parse_statement("var y;")
        assert_instance_of VariableDeclarationStatement, statements.first
    end

    def test_if_statement

        statements = parse_statement("if (x > 0) { print x; }")
        assert_instance_of IfStatement, statements.first
    end

    def test_if_else_statement

        statements = parse_statement("if (x > 0) { print x; } else { print -x; }")
        assert_instance_of IfStatement, statements.first
    end

    def test_while_statement

        statements = parse_statement("while (x > 0) { print x; x = x - 1; }")
        assert_instance_of WhileStatement, statements.first
    end

    def test_block_statement

        statements = parse_statement("{ print 1; print 2; }")
        assert_instance_of BlockStatement, statements.first
        assert_equal 2, statements.first.statements.length
    end

    # ----- ERRORS  ----------------------------------------------------------------

    def test_missing_semicolon_raises

        assert_raises(SyntaxError) { parse_statement("print 1") }
    end

    def test_unclosed_parenthesis_raises

        assert_raises(SyntaxError) { parse_statement("if (x > 0 { print x; }") }
    end

    def test_invalid_assignment_raises

        assert_raises(SyntaxError) { parse_statement("1 = 2;") }
    end
end
