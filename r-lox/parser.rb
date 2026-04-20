require_relative 'token_type'
require_relative 'expression'
require_relative 'statement'

class Parser
  def initialize(tokens)
    @tokens = tokens
    @current = 0
  end

  def parse
    statements = []
    until at_end? statements.append(statement)
    end
    statements
  end

  def statement
    return variable_declaration if match?([TokenType::VAR])
    return if_statement if match?([TokenType::IF])
    return while_statement if match?([TokenType::WHILE])
    return for_statement if match?([TokenType::FOR])
    return block_statement if match?([TokenType::LEFT_BRACE])
    return print_statement if match?([TokenType::PRINT])
    expression_statement
  end

  def expression_statement

    expression = expression()
    consume(TokenType::SEMICOLON, "Expected ';' after expression.")
    ExpressionStatement.new(expression)
  end

  def print_statement

    value = expression()
    consume(TokenType::SEMICOLON, "Expected ';' after value.")
    PrintStatement.new(value)
  end

  def variable_declaration

    name = consume(TokenType::IDENTIFIER, "Expected variable name.")
    initializer = match?([TokenType::EQUAL]) ? expression() : nil
    consume(TokenType::SEMICOLON, "Expected ';' after variable declaration.")
    VariableDeclaration.new(name, initializer)
  end

    def block_statement

    BlockStatement.new(block)
  end

  def block
  
    statements = []
    until peek.type == TokenType::RIGHT_BRACE || at_end?
      statements.append(statement)
    end
    consume(TokenType::RIGHT_BRACE, "Expected '}' after block.")
    statements
  end

  def if_statement

    consume(TokenType::LEFT_PAREN, "Expected '(' after 'if'.")
    condition = expression()
    consume(TokenType::RIGHT_PAREN, "Expected ')' after if condition.")
    then_branch = statement
    else_branch = match?([TokenType::ELSE]) ? statement : nil
    IfStatement.new(condition, then_branch, else_branch)
  end

  def while_statement

    consume(TokenType::LEFT_PAREN, "Expected '(' after 'while'.")
    condition = expression()
    consume(TokenType::RIGHT_PAREN, "Expected ')' after condition.")
    body = statement
    WhileStatement.new(condition, body)
  end

  def for_statement

    consume(TokenType::LEFT_PAREN, "Expected '(' after 'for'.")
    initializer = if match?([TokenType::SEMICOLON])
                    nil
                  elsif match?([TokenType::VAR])
                    variable_declaration
                  else
                    expression_statement
                  end
    condition = peek.type != TokenType::SEMICOLON ? expression() : nil
    consume(TokenType::SEMICOLON, "Expected ';' after for condition.")
    increment = peek.type != TokenType::RIGHT_PAREN ? expression() : nil
    consume(TokenType::RIGHT_PAREN, "Expected ')' after for clauses.")
    body = statement
    body = BlockStmt.new([body, ExpressionStmt.new(increment)]) if increment
    condition ||= LiteralExpr.new(true)
    body = WhileStatement.new(condition, body)
    body = BlockStatement.new([initializer, body]) if initializer
    body
  end

  def at_end?
    peek == TokenType::EOF
  end

  def match?(token_types)
    token_types.each do |token_type|
      if peek.type == token_type
        advance
        return true
      end
    end
    false
  end

  def advance
    token = peek
    @current += 1 unless at_end?
    token
  end

  def peek
    @tokens[@current]
  end
end
